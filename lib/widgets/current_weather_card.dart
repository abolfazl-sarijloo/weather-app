import 'package:flutter/material.dart';

import '../models/settings.dart';
import '../models/weather.dart';
import '../utils/format.dart';

/// کارت بالای صفحه: وضعیت فعلی هوا در شهر انتخاب‌شده.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.cityName,
    required this.current,
    required this.unit,
  });

  final String cityName;
  final CurrentWeather current;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // رنگ متن و آیکون‌ها باید با پس‌زمینه‌ی کارت هماهنگ باشد.
    final foreground = colorScheme.onPrimaryContainer;

    return Card(
      color: colorScheme.primaryContainer,
      child: IconTheme(
        data: IconThemeData(color: foreground),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foreground),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(cityName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(current.condition.icon, size: 72),
                    const SizedBox(width: 16),
                    Text(
                      formatTemperature(current.temperature, unit),
                      style: theme.textTheme.displayMedium,
                    ),
                  ],
                ),
                Text(
                  current.condition.description,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'احساس‌شده ${formatTemperature(current.feelsLike, unit)}',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _InfoItem(
                      icon: Icons.water_drop,
                      label: 'رطوبت',
                      value: '${current.humidity}٪',
                    ),
                    _InfoItem(
                      icon: Icons.air,
                      label: 'باد',
                      value: formatWindSpeed(current.windSpeed),
                    ),
                    _InfoItem(
                      icon: Icons.umbrella,
                      label: 'بارش',
                      value: '${current.precipitation.toStringAsFixed(1)} mm',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// یکی از سه اطلاعات کوچک پایین کارت (رطوبت، باد، بارش).
class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
