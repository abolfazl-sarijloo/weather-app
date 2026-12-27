import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../models/settings.dart';
import 'current_weather_card.dart';
import 'daily_forecast_list.dart';
import 'hourly_forecast_list.dart';

/// محتوای صفحه بعد از دریافت اطلاعات هوا: کارت وضعیت فعلی، پیش‌بینی
/// ساعتی و پیش‌بینی روزانه.
class WeatherDetails extends StatelessWidget {
  const WeatherDetails({
    super.key,
    required this.cityName,
    required this.weather,
    required this.unit,
  });

  final String cityName;
  final Weather weather;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        CurrentWeatherCard(
          cityName: cityName,
          current: weather.current,
          unit: unit,
        ),
        const SizedBox(height: 24),
        const _SectionTitle('ساعات آینده'),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: HourlyForecastList(hours: weather.upcomingHours, unit: unit),
        ),
        const SizedBox(height: 24),
        const _SectionTitle('7 روز آینده'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: DailyForecastList(days: weather.daily, unit: unit),
          ),
        ),
      ],
    );
  }
}

/// عنوان یکی از بخش‌های صفحه.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }
}
