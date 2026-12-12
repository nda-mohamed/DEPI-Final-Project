import 'dart:convert';

import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/chat_message.dart';
import '../models/scenario.dart';

/// [languageCode] is the language being LEARNED: es / en / fr.
class DataRepository {
  const DataRepository(this.languageCode);

  final String languageCode;

  Future<List<dynamic>> _load(String file) async {
    final raw =
    await rootBundle.loadString('assets/data/$languageCode/$file.json');
    return jsonDecode(raw) as List<dynamic>;
  }

  Future<List<Scenario>> scenarios() async {
    final data = await _load('scenarios');
    return data.map((e) {
      final j = e as Map<String, dynamic>;
      return Scenario(
        id: j['id'] as String?,
        title: j['title'] as String,
        city: j['city'] as String,
        minutes: j['minutes'] as int,
        level: CefrLevel.values.byName(j['level'] as String),
        icon: _icons[j['icon']] ?? Icons.chat_outlined,
        iconBg: _colors[j['iconBg']] ?? AppColor.primarySoft,
        iconColor: _colors[j['iconColor']] ?? AppColor.primary,
        progress: (j['progress'] as num?)?.toDouble(),
        xp: j['xp'] as int? ?? 40,
        category: j['category'] as String? ?? 'Food',
        mission: List<String>.from(j['mission'] ?? const []),
        keyPhrases: List<String>.from(j['keyPhrases'] ?? const []),
      );
    }).toList();
  }

  /// Ready-made opening messages for a scenario. Only the café scenario has
  /// them (chat_cafe.json); every other scenario starts empty and the AI
  /// tutor opens the conversation itself.
  Future<List<ChatMessage>> openingChat(String? scenarioId) async {
    if (scenarioId != 'cafe') return <ChatMessage>[];
    final data = await _load('chat_cafe');
    return data.map((e) {
      final j = e as Map<String, dynamic>;
      return ChatMessage(
        type: MessageType.values.byName(j['type'] as String),
        text: j['text'] as String,
        highlight: j['highlight'] as String?,
      );
    }).toList();
  }

  Future<Map<String, WordDefinition>> dictionary() async {
    final data = await _load('dictionary');
    return {
      for (final e in data)
        (e['word'] as String).toLowerCase(): WordDefinition(
          word: e['word'] as String,
          pronunciation: e['pronunciation'] as String,
          translation: e['translation'] as String,
          translationAr: e['translationAr'] as String? ?? '',
          partOfSpeech: e['partOfSpeech'] as String,
        ),
    };
  }

  static const Map<String, IconData> _icons = {
    'local_cafe': Icons.local_cafe_outlined,
    'bed': Icons.bed_outlined,
    'person_pin_circle': Icons.person_pin_circle_outlined,
    'work': Icons.work_outline_rounded,
    'medication': Icons.medication_outlined,
    'shopping_bag': Icons.shopping_bag_outlined,
  };

  static const Map<String, Color> _colors = {
    'primarySoft': AppColor.primarySoft,
    'primary': AppColor.primary,
    'mint': AppColor.mint,
    'mintDark': AppColor.mintDark,
    'yellowlight': AppColor.yellowlight,
    'yellowDark': AppColor.yellowDark,
    'slate': AppColor.slate,
    'slateDark': AppColor.slateDark,
    'rose': AppColor.rose,
    'roseDark': AppColor.roseDark,
  };
}