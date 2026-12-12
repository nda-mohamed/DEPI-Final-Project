import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../../core/app_color/app_color.dart';

/// "This week": minutes practised each day (Monday first) and the total.
class ProfileProgressCard extends StatelessWidget {
  const ProfileProgressCard({super.key, required this.minutesPerDay});

  /// 7 values, Monday to Sunday.
  final List<int> minutesPerDay;

  @override
  Widget build(BuildContext context) {
    final total = minutesPerDay.fold(0, (sum, m) => sum + m);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.secondary2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'profileThisWeek'.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColor.primarytext,
                ),
              ),
              Text(
                'profileSpeakingTime'.tr(namedArgs: {
                  'hours': '${total ~/ 60}',
                  'minutes': '${total % 60}',
                }),
                style: const TextStyle(fontSize: 11, color: AppColor.gray1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _WeekBars(minutesPerDay: minutesPerDay),
        ],
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.minutesPerDay});

  final List<int> minutesPerDay;

  static const _maxHeight = 60.0;
  static const _minHeight = 8.0; // so a day without practice still shows

  @override
  Widget build(BuildContext context) {
    // Day initials from the translation file, e.g. "M,T,W,T,F,S,S".
    final days = 'profileWeekDays'.tr().split(',');
    final todayIndex = DateTime.now().weekday - 1; // Monday = 0
    final most = minutesPerDay.fold(0, (a, b) => b > a ? b : a);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final minutes = minutesPerDay[index];
        final height = most == 0
            ? _minHeight
            : _minHeight + (_maxHeight - _minHeight) * minutes / most;
        return Tooltip(
          message: '$minutes min',
          child: Column(
            children: [
              Container(
                width: 25,
                height: height,
                decoration: BoxDecoration(
                  color: index == todayIndex
                      ? AppColor.primary
                      : minutes > 0
                          ? AppColor.primary.withValues(alpha: 0.35)
                          : AppColor.secondary1,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                index < days.length ? days[index] : '',
                style: TextStyle(
                  fontSize: 10,
                  color: index == todayIndex ? AppColor.primary : AppColor.gray1,
                  fontWeight:
                      index == todayIndex ? FontWeight.w800 : FontWeight.w400,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
