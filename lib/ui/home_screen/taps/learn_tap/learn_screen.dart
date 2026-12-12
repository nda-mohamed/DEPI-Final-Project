import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/core/app_spacing/app_spacing.dart';
import 'package:depi_final_project/core/theme/app_text_styles.dart';
import 'package:depi_final_project/data/models/scenario.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/chat/chat_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/scenario_detail/scenario_detail_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/data/learning/language_repository.dart';
import 'package:depi_final_project/data/learning/learning_language_cubit.dart';
import 'package:flutter/material.dart';
import '../../../../data/learning/learning_language.dart';
import 'widgets/scenario_card.dart';
import 'widgets/search_field.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  String _query = '';
  late final String _lang;
  List<Scenario> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _lang = context.read<LearningLanguageCubit>().state;
    DataRepository(_lang).scenarios().then((list) {
      if (!mounted) return;
      setState(() {
        _all = list;
        _loading = false;
      });
    });
  }

  String _displayName(User? user) {
    final name = user?.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return user?.email?.split('@').first ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final query = _query.trim().toLowerCase();
    final scenarios = _all.where((scenario) {
      if (query.isEmpty) return true;
      return <String>[
        scenario.title,
        scenario.city,
        scenario.category,
        scenario.level.label,
        ...scenario.keyPhrases,
        ...scenario.mission,
      ].any((value) => value.toLowerCase().contains(query));
    }).toList();

    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name of the signed-in user; updates when they edit it in Profile.
                      StreamBuilder<User?>(
                        stream: FirebaseAuth.instance.userChanges(),
                        initialData: FirebaseAuth.instance.currentUser,
                        builder: (context, snapshot) => Text(
                          'learnGreeting'.tr(
                            namedArgs: {'name': _displayName(snapshot.data)},
                          ),
                          style: AppTextStyles.bodyMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('learnPickScenario'.tr(), style: AppTextStyles.h1),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SearchField(
              hint: 'learnSearchHint'.tr(),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (scenarios.isEmpty) ...[
              const SizedBox(height: AppSpacing.xxxl),
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'learnNoScenarios'.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.h2,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'learnNoScenariosHint'.tr(namedArgs: {'tutor': tutorNameFor(_lang)}),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        scenario: Scenario(
                          title: _query.trim().isEmpty
                              ? 'learnFreeConversation'.tr()
                              : _query.trim(),
                          city: 'learnAnyTopic'.tr(),
                          minutes: 5,
                          level: CefrLevel.a1,
                          icon: Icons.forum_outlined,
                          iconBg: AppColor.primarySoft,
                          iconColor: AppColor.primary,
                        ),
                      ),
                    ),
                  ),
                  child: Text('learnCreateWithAi'.tr()),
                ),
              ),
            ],
            for (final s in scenarios) ...[
              ScenarioCard(
                scenario: s,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ScenarioDetailScreen(scenario: s),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}