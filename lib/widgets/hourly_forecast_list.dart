import 'package:flutter/material.dart';

import '../models/settings.dart';
import '../models/weather.dart';
import '../utils/format.dart';

/// نوار افقی پیش‌بینی ساعتی؛ هر آیتم یک ساعت از امروز یا فرداست.
class HourlyForecastList extends StatelessWidget {
  const HourlyForecastList({
    super.key,
    required this.hours,
    required this.unit,
  });

  final List<HourlyWeather> hours;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;

    return SizedBox(
      height: 132,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        itemBuilder: (context, index) {
          final hour = hours[index];
          return SizedBox(
            width: 76,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  index == 0 ? 'اکنون' : _formatTime(hour.time),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Icon(hour.condition.icon, size: 28, color: accentColor),
                const SizedBox(height: 8),
                Text(
                  formatTemperature(hour.temperature, unit),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${hour.precipitationProbability}٪',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accentColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// ساعت را به شکل «14:00» می‌نویسد.
String _formatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:00';
