import 'package:depi_final_project/core/app_color/app_color.dart';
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
    return BlocProvider(create: (_) => VaultCubit(), child: const _VaultView());
  }
}

class _VaultView extends StatelessWidget {
  const _VaultView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VaultCubit>()
      // Pronounce words in the language being learned.
      ..languageCode = context.watch<LearningLanguageCubit>().state;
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
                        builder: (_) => ReviewScreen(
                          words: queue,
                          onSpeak: cubit.speak,
                        ),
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
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                          WordTile(
                            word: state.visible[i],
                            strength:
                                state.progressOf(state.visible[i]).strength,
                            onSpeak: () => cubit.speak(state.visible[i].word),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WordDetailsScreen(
                                  word: state.visible[i],
                                  progress:
                                      state.progressOf(state.visible[i]),
                                  onSpeak: () =>
                                      cubit.speak(state.visible[i].word),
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
