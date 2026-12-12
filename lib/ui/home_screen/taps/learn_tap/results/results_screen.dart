import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/core/app_spacing/app_spacing.dart';
import 'package:depi_final_project/core/theme/app_text_styles.dart';
import 'package:depi_final_project/core/widgets/buttons/circle_icon_button.dart';
import 'package:depi_final_project/core/widgets/buttons/primary_button.dart';
import 'package:depi_final_project/data/firebase_ai/chat_evaluator.dart';
import 'package:depi_final_project/data/learning/learning_language.dart';
import 'package:depi_final_project/data/learning/learning_language_cubit.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/models/scenario.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'widgets/score_row.dart';
import 'widgets/stat_tile.dart';
import 'widgets/tutor_tip_card.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.scenario,
    this.messages = const [],
  });

  final Scenario scenario;
  final List<ChatMessage> messages;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final String _lang;
  Future<Evaluation>? _evaluation;

  int _count(MessageType type) =>
      widget.messages.where((m) => m.type == type).length;

  String _t(String ar, String en) =>
      context.locale.languageCode == 'ar' ? ar : en;

  @override
  void initState() {
    super.initState();
    _lang = context.read<LearningLanguageCubit>().state;
  }

  // context.locale can't be read in initState.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_evaluation == null && _count(MessageType.user) > 0) _evaluate();
  }

  void _evaluate() {
    _evaluation = evaluateChat(
      messages: widget.messages,
      scenario: widget.scenario,
      languageName: languageNameKey(_lang).replaceFirst('language', ''),
      uiLanguageName: _t('Modern Standard Arabic (الفصحى, no dialect)', 'English'),
    );
  }

  void _backToRoot() =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: AppSpacing.screenH,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: CircleIconButton(
                      icon: Icons.close_rounded,
                      onTap: _backToRoot,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: Container(
                      width: 104,
                      height: 104,
                      decoration: const BoxDecoration(
                        color: AppColor.yellowlight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.emoji_events_outlined,
                          size: 52, color: AppColor.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    _t('أحسنت!', 'Well done!'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'resultsCompleted'
                        .tr(namedArgs: {'scenario': widget.scenario.title}),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.bolt_rounded,
                          value: '+${widget.scenario.xp}',
                          label: 'resultsXp'.tr(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          icon: Icons.chat_bubble_outline_rounded,
                          value: '${_count(MessageType.user)}',
                          label: _t('رسائلك', 'Messages'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatTile(
                          icon: Icons.auto_awesome_rounded,
                          value: '${_count(MessageType.correction)}',
                          label: _t('تصحيحات', 'Corrections'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _buildEvaluation(),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
              child: Column(
                children: [
                  PrimaryButton(
                    label: 'commonContinue'.tr(),
                    onPressed: _backToRoot,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: _t('العودة إلى المحادثة', 'Back to the chat'),
                    icon: Icons.chat_outlined,
                    style: AppButtonStyle.outlined,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvaluation() {
    if (_evaluation == null) {
      return _message(_t('لا يوجد كلام لتقييمه بعد.', 'Nothing to grade yet.'));
    }
    return FutureBuilder<Evaluation>(
      future: _evaluation,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          debugPrint('EVALUATION ERROR: ${snapshot.error}');
          return Column(
            children: [
              _message(_t(
                'التقييم غير متاح الآن (ربما انتهى الحد اليومي).',
                'Grading is not available now (the daily limit may be used up).',
              )),
              TextButton(
                onPressed: () => setState(_evaluate),
                child: Text(_t('حاول مرة أخرى', 'Try again')),
              ),
            ],
          );
        }
        return _report(snapshot.data!);
      },
    );
  }

  Widget _message(String text) =>
      Text(text, textAlign: TextAlign.center, style: AppTextStyles.bodyMuted);

  Widget _report(Evaluation e) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${e.score} / 100',
            textAlign: TextAlign.center, style: AppTextStyles.h1),
        const SizedBox(height: AppSpacing.lg),
        ScoreRow(
          label: _t('المفردات', 'Vocabulary'),
          value: e.vocabulary / 100,
          color: AppColor.primary,
        ),
        const SizedBox(height: AppSpacing.lg),
        ScoreRow(
          label: 'resultsGrammar'.tr(),
          value: e.grammar / 100,
          color: AppColor.mintDark,
        ),
        const SizedBox(height: AppSpacing.lg),
        ScoreRow(
          label: 'resultsFluency'.tr(),
          value: e.fluency / 100,
          color: AppColor.yellowDark,
        ),
        if (e.strengths.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(_t('نقاط قوتك', 'Your strengths'), style: AppTextStyles.title),
          for (final s in e.strengths)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text('• $s', style: AppTextStyles.bodyMuted),
            ),
        ],
        if (e.mistakes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(_t('أخطاء للتحسين', 'To improve'), style: AppTextStyles.title),
          for (final m in e.mistakes)
            Card(
              color: AppColor.white,
              child: ListTile(
                title: Text(m.better),
                subtitle: Text('${m.said}\n${m.why}'),
              ),
            ),
        ],
        if (e.tip.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          TutorTipCard(
            tutorName: tutorNameFor(_lang),
            before: e.tip,
            boldA: '',
            middle: '',
            boldB: '',
            after: '',
          ),
        ],
      ],
    );
  }
}
