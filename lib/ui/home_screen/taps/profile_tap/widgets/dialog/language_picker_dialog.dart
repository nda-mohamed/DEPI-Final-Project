import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../../core/app_color/app_color.dart';

Future<String?> showLanguagePickerDialog({
  required BuildContext context,
  required String title,
  required String currentValue,
  required List<String> languages,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _LanguagePickerDialog(
      title: title,
      currentValue: currentValue,
      languages: languages,
    ),
  );
}

class _LanguagePickerDialog extends StatelessWidget {
  const _LanguagePickerDialog({
    required this.title,
    required this.currentValue,
    required this.languages,
  });

  final String title;
  final String currentValue;
  final List<String> languages;

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);

    return Theme(
      data: baseTheme.copyWith(
        colorScheme: baseTheme.colorScheme.copyWith(
          primary: AppColor.primary,
          onPrimary: AppColor.white,
          secondary: AppColor.primary,
          surface: AppColor.background,
          onSurface: AppColor.primarytext,
        ),
      ),
      child: AlertDialog(
        backgroundColor: AppColor.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: AppColor.secondary2, width: 1),
        ),
        title: Text(
          title,
          style: GoogleFonts.bricolageGrotesque(
            color: AppColor.primarytext,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: languages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final language = languages[index];
              final isSelected = language == currentValue;

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).pop(language),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.primary.withValues(alpha: 0.12)
                        : AppColor.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected ? AppColor.primary : AppColor.secondary2,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        language,
                        style: TextStyle(
                          color: AppColor.primarytext,
                          fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColor.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'commonCancel'.tr(),
              style: TextStyle(
                color: AppColor.gray1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}