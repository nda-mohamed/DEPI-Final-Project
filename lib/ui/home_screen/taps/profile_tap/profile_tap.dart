import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/app_color/app_color.dart';
import '../../../../data/models/chat_message.dart';
import '../../../../data/progress/progress_store.dart';
import '../../../../data/saved_words.dart';
import 'edit_profile_screen.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_progress_card.dart';
import 'widgets/profile_stat_card.dart';

class ProfileTap extends StatelessWidget {
  const ProfileTap({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: SingleChildScrollView(
          // Extra bottom space: the bottom bar is drawn over the page.
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'profileTitle'.tr(),
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primarytext,
                    ),
                  ),
                  IconButton(
                    tooltip: 'profileEditProfile'.tr(),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.settings_outlined),
                    style: IconButton.styleFrom(
                      foregroundColor: AppColor.primarytext,
                      side: const BorderSide(color: AppColor.secondary2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const ProfileHeader(),
              const SizedBox(height: 18),
              // Everything below is computed from the practice history and
              // the saved words, and updates as soon as either changes.
              ValueListenableBuilder<List<PracticeSession>>(
                valueListenable: ProgressStore.sessions,
                builder: (context, sessions, _) =>
                    ValueListenableBuilder<List<WordDefinition>>(
                  valueListenable: SavedWords.words,
                  builder: (context, words, _) => _ProgressSection(
                    sessions: sessions,
                    savedWords: words.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stats row, this week's chart and achievements.
class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.sessions, required this.savedWords});

  final List<PracticeSession> sessions;
  final int savedWords;

  /// 3420 -> "3,420".
  static String _thousands(int n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

  @override
  Widget build(BuildContext context) {
    final streak = ProgressStore.currentStreak(sessions);
    final achievements = Achievement.all(
      sessions: sessions,
      savedWords: savedWords,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ProfileStatCard(
                icon: Icons.local_fire_department_outlined,
                iconColor: AppColor.primary,
                value: 'profileDaysShort'.tr(namedArgs: {'n': '$streak'}),
                label: 'profileStreak'.tr(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ProfileStatCard(
                icon: Icons.bolt_outlined,
                iconColor: AppColor.yellow,
                value: _thousands(ProgressStore.totalXp(sessions)),
                label: 'profileXp'.tr(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ProfileStatCard(
                icon: Icons.bookmark_outline_rounded,
                iconColor: AppColor.green2,
                value: '$savedWords',
                label: 'profileSavedWords'.tr(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ProfileProgressCard(
          minutesPerDay: ProgressStore.minutesThisWeek(sessions),
        ),
        const SizedBox(height: 20),
        Text(
          'profileAchievements'.tr(),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColor.primarytext,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final a in achievements)
              AchievementBadge(
                icon: a.icon,
                label: a.title.tr(),
                color: a.color,
                earned: a.earned,
                onTap: () => _showAchievement(context, a),
              ),
          ],
        ),
      ],
    );
  }

  /// What the achievement is, how to earn it, and how far the user is.
  void _showAchievement(BuildContext context, Achievement a) {
    // Same look as the app's other dialogs (e.g. Edit profile).
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColor.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: AppColor.secondary2, width: 1),
        ),
        // The badge itself: its colour when earned, gray while locked.
        icon: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: a.earned ? a.color : AppColor.secondary2,
            shape: BoxShape.circle,
          ),
          child: Icon(
            a.earned ? a.icon : Icons.lock_rounded,
            size: 30,
            color: a.earned ? AppColor.green3 : AppColor.gray1,
          ),
        ),
        title: Text(
          a.title.tr(),
          textAlign: TextAlign.center,
          style: GoogleFonts.bricolageGrotesque(
            color: AppColor.primarytext,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              a.description.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                color: AppColor.gray1,
              ),
            ),
            const SizedBox(height: 18),
            LinearProgressIndicator(
              value: a.progress / a.goal,
              color: AppColor.primary,
              backgroundColor: AppColor.secondary1,
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: 8),
            Text(
              a.earned
                  ? 'achievementEarned'.tr()
                  : '${a.progress} / ${a.goal}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: a.earned ? AppColor.green3 : AppColor.primary,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: AppColor.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('commonClose'.tr()),
          ),
        ],
      ),
    );
  }
}

/// An achievement, earned when [progress] reaches [goal].
class Achievement {
  const Achievement({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.progress,
    required this.goal,
  });

  final IconData icon;
  final Color color;

  /// Translation keys.
  final String title;
  final String description;

  final int progress;
  final int goal;

  bool get earned => progress >= goal;

  static List<Achievement> all({
    required List<PracticeSession> sessions,
    required int savedWords,
  }) {
    int capped(int value, int goal) => value > goal ? goal : value;
    return [
      Achievement(
        icon: Icons.chat_bubble_outline_rounded,
        color: const Color(0xFFFFE6DE),
        title: 'achievementFirstChat',
        description: 'achievementFirstChatDesc',
        progress: capped(sessions.length, 1),
        goal: 1,
      ),
      Achievement(
        icon: Icons.local_fire_department_outlined,
        color: const Color(0xFFFFEDC4),
        title: 'achievementStreak',
        description: 'achievementStreakDesc',
        progress: capped(ProgressStore.longestStreak(sessions), 7),
        goal: 7,
      ),
      Achievement(
        icon: Icons.bookmark_outline_rounded,
        color: AppColor.green1,
        title: 'achievementWords',
        description: 'achievementWordsDesc',
        progress: capped(savedWords, 10),
        goal: 10,
      ),
      Achievement(
        icon: Icons.workspace_premium_outlined,
        color: AppColor.secondary1,
        title: 'achievementAllScenarios',
        description: 'achievementAllScenariosDesc',
        progress: capped(
          ProgressStore.scenariosCompleted(sessions),
          ProgressStore.scenarioCount,
        ),
        goal: ProgressStore.scenarioCount,
      ),
    ];
  }
}
