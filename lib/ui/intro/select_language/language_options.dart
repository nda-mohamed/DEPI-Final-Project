import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/app_color/app_color.dart';
import 'language_model.dart';

class LanguageOption extends StatelessWidget {
  final Language language;
  final bool selected;
  final VoidCallback onTap;

  const LanguageOption({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // No lessons yet: faded, with a "Coming soon" label.
    final soon = !language.isAvailable;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: soon ? 0.55 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: selected ? const Color(0x26E8542F) : AppColor.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: selected ? AppColor.primary : AppColor.secondary2,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                language.code,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColor.primary : AppColor.primarytext,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'language${language.name}'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? AppColor.primary : AppColor.gray1,
                ),
              ),
              if (soon) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.secondary1,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'commonComingSoon'.tr(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColor.gray1,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
