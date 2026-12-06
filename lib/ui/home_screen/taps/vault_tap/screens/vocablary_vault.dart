import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/cubits/vault_cubit.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/cubits/vault_state.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/filter_tabs.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/vault_embty_state.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/widgets/word_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../learn_tap/learn_screen.dart';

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
    final cubit = context.read<VaultCubit>();
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: BlocBuilder<VaultCubit, VaultState>(
          builder: (context, state) {
            return ListView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Expanded(
                  child: Text(
                    'vaultTitle'.tr(),
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primarytext,
                    ),
                  ),
                ),
                if (state.words.isEmpty)
                  VaultEmbtyState(
                    onStartConversation: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => LearnScreen(),
                        ),
                      );
                    },
                  )
                else ...[
                  FilterTabs(
                    selected: state.filiter,
                    onChanged: cubit.changeFilter,
                  ),
                ],
                SizedBox(height: 16),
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
                          Divider(height: 1, color: AppColor.divider),
                        WordTile(
                          word: state.visible[i],
                          strength: 0,
                          onSpeak: () => cubit.speak(state.visible[i].word),
                          onTap: () {
                            /////
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
