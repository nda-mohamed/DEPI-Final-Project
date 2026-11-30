import 'package:flutter/material.dart';

import '../../../../../core/app_color/app_color.dart';

class ProfileField extends StatelessWidget {
  const ProfileField({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.hasArrow = false,
    this.selected = false,
    this.compact = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool hasArrow;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      height: compact ? 56 : 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: selected ? AppColor.primary : AppColor.secondary2,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColor.gray1, size: 18),
          const SizedBox(width: 14),
          Expanded(
            child: label.isEmpty
                ? Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColor.primarytext,
              ),
            )
                : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColor.gray1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColor.primarytext,
                  ),
                ),
              ],
            ),
          ),
          if (hasArrow)
            const Icon(Icons.chevron_right_rounded, color: AppColor.gray1),
        ],
      ),
    );

    if (onTap == null) return content;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: content,
    );
  }
}