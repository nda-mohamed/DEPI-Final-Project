import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/data/word_progress.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:depi_final_project/data/saved_words.dart';
import 'package:depi_final_project/data/learning/learning_language_cubit.dart';
import 'package:depi_final_project/ui/home_screen/home_navigator.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/cubits/vault_cubit.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/cubits/vault_state.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/screens/review_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/screens/word_details_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/filter_tabs.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/vault_embty_state.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/vault_state_card.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/word_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class VocablaryVault extends StatelessWidget {
  const VocablaryVault({super.key});

  @override
  Widget build(BuildContext context) {
    // Home rebuilds this tab when the learning language changes.
    return BlocProvider(
      create: (_) => VaultCubit(context.read<LearningLanguageCubit>().state),
      child: const _VaultView(),
    );
  }
}

class _VaultView extends StatelessWidget {
  const _VaultView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VaultCubit>();
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: BlocBuilder<VaultCubit, VaultState>(
          builder: (context, state) {
            return ListView(
              // Extra bottom space: the bottom bar is drawn over the page.
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              children: [
                Text(
                  'vaultTitle'.tr(),
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primarytext,
                  ),
                ),
                const SizedBox(height: 16),
                VaultStateCard(
                  total: state.total,
                  mastered: state.mastered,
                  due: state.due,
                  onStartReview: () {
                    final queue = state.dueWords;
                    if (queue.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('vaultNothingToReview'.tr())),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ReviewScreen(words: queue, onSpeak: cubit.speak),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                if (state.words.isEmpty)
                  // Switch to the Learn tab instead of opening a second copy.
                  VaultEmbtyState(
                    onStartConversation: () => HomeNavigator.tabIndex.value = 0,
                  )
                else ...[
                  FilterTabs(
                    selected: state.filiter,
                    onChanged: cubit.changeFilter,
                    counts: {
                      VaultFilter.all: state.total,
                      VaultFilter.learning: state.total - state.mastered,
                      VaultFilter.mastered: state.mastered,
                    },
                  ),
                  const SizedBox(height: 10),
                  // What the selected tab shows and how a word moves to Mastered.
                  _FilterHint(filter: state.filiter),
                  const SizedBox(height: 16),
                  if (state.visible.isEmpty)
                    _EmptyFilter(filter: state.filiter)
                  else
                    Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColor.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColor.border),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.visible.length; i++) ...[
                            if (i > 0)
                              const Divider(height: 1, color: AppColor.divider),
                            // Swipe a word away to remove it from the Vault.
                            Dismissible(
                              key: ValueKey(
                                WordProgressStore.keyOf(state.visible[i]),
                              ),
                              direction: DismissDirection.endToStart,
                              background: const _RemoveBackground(),
                              onDismissed: (_) =>
                                  _removeWord(context, state.visible[i]),
                              child: WordTile(
                              word: state.visible[i],
                              strength: state
                                  .progressOf(state.visible[i])
                                  .strength,
                              onSpeak: () => cubit.speak(state.visible[i].word),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WordDetailsScreen(
                                    word: state.visible[i],
                                    progress: state.progressOf(
                                      state.visible[i],
                                    ),
                                    onSpeak: () =>
                                        cubit.speak(state.visible[i].word),
                                  ),
                                ),
                              ),
                            ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One line under the tabs explaining what the selected tab contains.
class _FilterHint extends StatelessWidget {
  const _FilterHint({required this.filter});

  final VaultFilter filter;

  @override
  Widget build(BuildContext context) {
    final text = switch (filter) {
      VaultFilter.all => 'vaultHintAll'.tr(),
      VaultFilter.learning => 'vaultHintLearning'.tr(),
      VaultFilter.mastered => 'vaultHintMastered'.tr(),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline_rounded, size: 16, color: AppColor.gray1),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppColor.gray1,
            ),
          ),
        ),
      ],
    );
  }
}

/// Shown when the selected tab has no words yet.
class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.filter});

  final VaultFilter filter;

  @override
  Widget build(BuildContext context) {
    final mastered = filter == VaultFilter.mastered;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.border),
      ),
      child: Column(
        children: [
          Icon(
            mastered
                ? Icons.workspace_premium_outlined
                : Icons.celebration_outlined,
            size: 36,
            color: AppColor.primary,
          ),
          const SizedBox(height: 10),
          Text(
            mastered ? 'vaultNoMastered'.tr() : 'vaultNoLearning'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColor.gray1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Removes a word (and its review progress), with Undo for a few seconds.
void _removeWord(BuildContext context, WordDefinition word) {
  final index = SavedWords.words.value.indexOf(word);
  final progress = WordProgressStore.progress.value[
      WordProgressStore.keyOf(word)];
  SavedWords.remove(word);
  WordProgressStore.remove(word);

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text('vaultWordRemoved'.tr(namedArgs: {'word': word.word})),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColor.dark,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: 'commonUndo'.tr(),
        textColor: AppColor.primary,
        onPressed: () {
          SavedWords.restore(word, index < 0 ? 0 : index);
          WordProgressStore.restore(word, progress);
        },
      ),
    ),
  );
}

/// Red strip shown behind a word while it is swiped away.
class _RemoveBackground extends StatelessWidget {
  const _RemoveBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.roseDark,
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsetsDirectional.only(end: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'vaultRemove'.tr(),
            style: const TextStyle(
              color: AppColor.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.delete_outline, color: AppColor.white),
        ],
      ),
    );
  }
}
