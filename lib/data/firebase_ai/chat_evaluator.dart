import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import 'package:depi_final_project/data/firebase_ai/ai_tutor_service.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/models/scenario.dart';

class Mistake {
  const Mistake({required this.said, required this.better, required this.why});

  final String said;
  final String better;
  final String why;
}

class Evaluation {
  const Evaluation({
    required this.score,
    required this.vocabulary,
    required this.grammar,
    required this.fluency,
    required this.strengths,
    required this.mistakes,
    required this.tip,
  });

  final int score; // all scores are 0..100
  final int vocabulary;
  final int grammar;
  final int fluency;
  final List<String> strengths;
  final List<Mistake> mistakes;
  final String tip;
}

/// Asks Gemini to grade what the learner actually said (one request).
Future<Evaluation> evaluateChat({
  required List<ChatMessage> messages,
  required Scenario scenario,
  required String languageName,
  required String uiLanguageName,
}) async {
  final transcript = [
    for (final m in messages)
      if (m.type == MessageType.user)
        'LEARNER: ${m.text}'
      else if (m.type == MessageType.tutor)
        'TUTOR: ${m.text}',
  ].join('\n');

  final model = FirebaseAI.googleAI().generativeModel(
    model: AiTutorService.modelName,
    systemInstruction: Content.system('''
You grade a $languageName learner (level ${scenario.level.name.toUpperCase()}) after the role-play "${scenario.title}".
Judge ONLY the LEARNER lines written in $languageName, fairly for that level. Ignore learner lines in other languages (questions or requests for help), they are not mistakes. A very short conversation cannot get a very high score.
Do not judge pronunciation or punctuation: the text may come from speech recognition.
Write "strengths", "why" and "tip" in $uiLanguageName. Write "said" and "better" in $languageName.
Give at most 3 strengths and at most 5 mistakes. Use an empty list when there are none.
Return ONLY valid JSON:
{"score":0,"vocabulary":0,"grammar":0,"fluency":0,"strengths":["..."],"mistakes":[{"said":"...","better":"...","why":"..."}],"tip":"..."}
'''),
    generationConfig: GenerationConfig(
      temperature: 0.2,
      maxOutputTokens: 2048,
      responseMimeType: 'application/json',
    ),
  );

  final response = await model
      .generateContent([Content.text(transcript)])
      .timeout(const Duration(seconds: 60));
  final raw = (response.text ?? '')
      .trim()
      .replaceAll(RegExp(r'^```(?:json)?|```$'), '')
      .trim();
  final j = jsonDecode(raw) as Map<String, dynamic>;

  int score(String key) => (j[key] as num).round().clamp(0, 100);

  return Evaluation(
    score: score('score'),
    vocabulary: score('vocabulary'),
    grammar: score('grammar'),
    fluency: score('fluency'),
    strengths: [for (final s in j['strengths'] as List? ?? []) '$s'],
    mistakes: [
      for (final m in j['mistakes'] as List? ?? [])
        Mistake(
          said: '${m['said'] ?? ''}',
          better: '${m['better'] ?? ''}',
          why: '${m['why'] ?? ''}',
        ),
    ],
    tip: '${j['tip'] ?? ''}',
  );
}
