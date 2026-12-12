import 'dart:ui' as ui; // TextDirection (easy_localization's intl has one too)

import 'package:depi_final_project/core/widgets/buttons/primary_button.dart';
import 'package:depi_final_project/core/widgets/tag_chip.dart';
import 'package:depi_final_project/data/models/chat_message.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/data/learning/learning_language_cubit.dart';

import 'package:depi_final_project/core/app_color/app_color.dart';
import 'package:depi_final_project/core/app_spacing/app_spacing.dart';
import 'package:depi_final_project/core/theme/app_text_styles.dart';
import 'package:depi_final_project/core/widgets/buttons/circle_icon_button.dart';

import '../../../../../../data/learning/learning_language.dart';
/// Floating card with word translation + "Save to Vault".
class WordPopup extends StatefulWidget {
  const WordPopup({
    super.key,
    required this.definition,
    required this.onClose,
    required this.onSave,
    this.loading = false,
  });

  final WordDefinition definition;

  /// True while the translation is still coming from the AI.
  final bool loading;
  final VoidCallback onClose;
  final VoidCallback onSave;

  @override
  State<WordPopup> createState() => _WordPopupState();
}

class _WordPopupState extends State<WordPopup> {
  final _tts = FlutterTts();

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak() async {
    await _tts.setLanguage(ttsLocale(context.read<LearningLanguageCubit>().state));
    await _tts.speak(widget.definition.word);
  }

  @override
  Widget build(BuildContext context) {
    final definition = widget.definition;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  definition.word,
                  style: AppTextStyles.h1.copyWith(fontSize: 28),
                ),
              ),
              CircleIconButton(
                icon: Icons.volume_up_outlined,
                onTap: _speak,
                size: 40,
                background: AppColor.surfaceMuted,
                bordered: false,
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          if (definition.pronunciation.isNotEmpty)
            Text(definition.pronunciation, style: AppTextStyles.bodyMuted),
          const SizedBox(height: AppSpacing.md),
          if (widget.loading)
            Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('commonLoading'.tr(), style: AppTextStyles.bodyMuted),
              ],
            )
          else
            Row(
              children: [
                Flexible(
                  child: Text(
                    definition.translation,
                    style: AppTextStyles.h2,
                  ),
                ),
                if (definition.partOfSpeech.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.sm),
                  TagChip(
                    label: definition.partOfSpeech,
                    background: AppColor.surfaceMuted,
                    foreground: AppColor.textSecondary,
                  ),
                ],
              ],
            ),
          // Arabic meaning under the English one (Spanish/French words).
          if (!widget.loading && definition.translationAr.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              definition.translationAr,
              textDirection: ui.TextDirection.rtl,
              style: AppTextStyles.h2.copyWith(color: AppColor.primary),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'chatSaveToVault'.tr(),
            icon: Icons.bookmark_add_outlined,
            style: AppButtonStyle.dark,
            height: 54,
            // Can't save a word before its translation has arrived.
            onPressed: widget.loading ? null : widget.onSave,
          ),
        ],
      ),
    );
  }
}