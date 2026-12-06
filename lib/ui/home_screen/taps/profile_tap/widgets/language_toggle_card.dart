import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:depi_final_project/core/app_color/app_color.dart';

class LanguageToggleCard extends StatelessWidget {
  const LanguageToggleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColor.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.translate_rounded,
              color: AppColor.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('commonLanguage'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primarytext,
                  ),
                ),
                const SizedBox(height: 2),
                // Language names are always shown in their own script.
                Text(
                  isArabic ? 'العربية' : 'English',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Text(
            'EN',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColor.textSecondary,
            ),
          ),
          Switch(
            value: isArabic,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColor.primary,
            onChanged: (value) =>
                context.setLocale(Locale(value ? 'ar' : 'en')),
          ),
          const Text(
            'AR',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}