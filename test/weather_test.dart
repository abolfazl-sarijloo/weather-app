import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather_condition.dart';

import 'sample_weather_data.dart';

void main() {
  group('Weather.fromJson', () {
    test('وضعیت فعلی هوا را درست می‌خواند', () {
      final current = sampleWeather().current;

      expect(current.time, DateTime(2026, 12, 22, 14, 30));
      expect(current.temperature, 7.4);
      expect(current.feelsLike, 4.3);
      expect(current.humidity, 53);
      expect(current.precipitation, 0.0);
      expect(current.windSpeed, 5.2);
      expect(current.isDay, isTrue);
      expect(current.weatherCode, 2);
    });

    test('پیش‌بینی ساعتی را درست می‌خواند', () {
      final hourly = sampleWeather().hourly;

      expect(hourly.length, 48);
      expect(hourly.first.time, DateTime(2026, 12, 22));
      expect(hourly.first.temperature, -0.5);
      expect(hourly.first.isDay, isFalse);

      // ساعت 10:00 روز بعد: باران با احتمال ۷۰ درصد
      final rainyHour = hourly[34];
      expect(rainyHour.time, DateTime(2026, 12, 23, 10));
      expect(rainyHour.weatherCode, 61);
      expect(rainyHour.precipitationProbability, 70);
    });

    test('پیش‌بینی روزانه را درست می‌خواند', () {
      final daily = sampleWeather().daily;

      expect(daily.length, 2);
      expect(daily.first.date, DateTime(2026, 12, 22));
      expect(daily.first.minTemperature, -2.7);
      expect(daily.first.maxTemperature, 7.5);
      expect(daily.last.weatherCode, 61);
      expect(daily.last.precipitationProbability, 80);
    });
  });

  group('Weather.upcomingHours', () {
    test('24 ساعت آینده را از ساعت فعلی شروع می‌کند', () {
      final hours = sampleWeather().upcomingHours;

      expect(hours.length, 24);
      expect(hours.first.time, DateTime(2026, 12, 22, 14));
      expect(hours.last.time, DateTime(2026, 12, 23, 13));
    });
  });

  group('WeatherCondition.fromCode', () {
    test('کد WMO را به توصیف فارسی و آیکون تبدیل می‌کند', () {
      final condition = WeatherCondition.fromCode(63);

      expect(condition.description, 'باران متوسط');
      expect(condition.icon, Icons.water_drop);
    });

    test('شب‌ها برای آسمان صاف آیکون ماه می‌گذارد', () {
      expect(WeatherCondition.fromCode(0, isDay: true).icon, Icons.wb_sunny);
      expect(
        WeatherCondition.fromCode(0, isDay: false).icon,
        Icons.nightlight_round,
      );
    });

    test('کد ناشناخته را «نامشخص» نشان می‌دهد', () {
      expect(WeatherCondition.fromCode(12345).description, 'نامشخص');
    });
  });
}
