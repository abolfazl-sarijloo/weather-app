import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/settings.dart';
import '../models/weather.dart';
import '../utils/format.dart';

/// فهرست پیش‌بینی روزانه (۷ روز آینده).
class DailyForecastList extends StatelessWidget {
  const DailyForecastList({super.key, required this.days, required this.unit});

  final List<DailyWeather> days;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();

    // برای کشیدن نوار دما باید بازه‌ی کل هفته را بدانیم.
    final weekMin = days.map((day) => day.minTemperature).reduce(math.min);
    final weekMax = days.map((day) => day.maxTemperature).reduce(math.max);

    return Column(
      children: [
        for (var index = 0; index < days.length; index++)
          DailyForecastTile(
            day: days[index],
            label: _dayLabel(days[index], index),
            weekMin: weekMin,
            weekMax: weekMax,
            unit: unit,
          ),
      ],
    );
  }
}

/// نام روز: «امروز»، «فردا» یا نام روز هفته.
String _dayLabel(DailyWeather day, int index) {
  if (index == 0) return 'امروز';
  if (index == 1) return 'فردا';
  return _weekdayNames[day.date.weekday - 1];
}

// DateTime.weekday: دوشنبه = 1 ... یکشنبه = 7
const List<String> _weekdayNames = [
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
  'شنبه',
  'یکشنبه',
];

/// یک سطر از فهرست روزانه.
class DailyForecastTile extends StatelessWidget {
  const DailyForecastTile({
    super.key,
    required this.day,
    required this.label,
    required this.weekMin,
    required this.weekMax,
    required this.unit,
  });

  final DailyWeather day;

  /// «امروز»، «فردا» یا نام روز هفته.
  final String label;

  /// کمترین دمای کل هفته.
  final double weekMin;

  /// بیشترین دمای کل هفته.
  final double weekMax;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.bodyLarge;
    // بازه‌ی دمایی کل هفته (حداقل ۱ درجه تا تقسیم بر صفر رخ ندهد).
    final weekRange = math.max(weekMax - weekMin, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 88, child: Text(label, style: textStyle)),
          Icon(day.condition.icon, size: 28, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text(formatTemperature(day.minTemperature, unit), style: textStyle),
          const SizedBox(width: 8),
          Expanded(
            child: _TemperatureRangeBar(
              start: (day.minTemperature - weekMin) / weekRange,
              width: (day.maxTemperature - day.minTemperature) / weekRange,
            ),
          ),
          const SizedBox(width: 8),
          Text(formatTemperature(day.maxTemperature, unit), style: textStyle),
        ],
      ),
    );
  }
}

/// نوار کوچکی که نشان می‌دهد دمای این روز کجای بازه‌ی هفته قرار می‌گیرد.
class _TemperatureRangeBar extends StatelessWidget {
  const _TemperatureRangeBar({required this.start, required this.width});

  /// نقطه‌ی شروع نوار به‌صورت کسری از کل عرض (بین 0 و 1).
  final double start;

  /// پهنای نوار به‌صورت کسری از کل عرض (بین 0 و 1).
  final double width;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(3);

    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = constraints.maxWidth;
        return Stack(
          children: [
            // خط پایه (کل بازه‌ی هفته)
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: radius,
              ),
            ),
            // بخشی از خط که به این روز تعلق دارد
            Positioned.directional(
              textDirection: Directionality.of(context),
              start: start * trackWidth,
              width: width * trackWidth,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: radius,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
