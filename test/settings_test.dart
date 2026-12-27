import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/settings.dart';
import 'package:weather_app/utils/format.dart';

import 'sample_search_results.dart';

void main() {
  group('City', () {
    test('از JSON جستجو ساخته می‌شود و فقط فیلدهای لازم را می‌خواند', () {
      final city = City.fromJson(sampleSearchJson);

      expect(city.id, 2988507);
      expect(city.name, 'پاریس');
      expect(city.country, 'فرانسه');
      expect(city.latitude, 48.85341);
      expect(city.longitude, 2.3488);
    });

    test('toJson و fromJson رفت و برگشت درستی دارند', () {
      final city = City.defaults[3];

      expect(City.fromJson(city.toJson()), city);
    });

    test('دو شهر با شناسه‌ی یکسان یکی هستند', () {
      const sameTehran = City(
        id: 112931,
        name: 'Tehran',
        country: 'Iran',
        latitude: 0,
        longitude: 0,
      );

      expect(City.defaults.first, sameTehran);
    });
  });

  group('Settings', () {
    test('مقادیر پیش‌فرض: سلسیوس و تم همراه سیستم', () {
      const settings = Settings();

      expect(settings.temperatureUnit, TemperatureUnit.celsius);
      expect(settings.themeMode, ThemeMode.system);
    });

    test('copyWith فقط همان فیلدی را عوض می‌کند که داده شده', () {
      const settings = Settings();

      final changed = settings.copyWith(themeMode: ThemeMode.dark);

      expect(changed.themeMode, ThemeMode.dark);
      expect(changed.temperatureUnit, TemperatureUnit.celsius);
    });

    test('toJson و fromJson رفت و برگشت درستی دارند', () {
      const settings = Settings(
        temperatureUnit: TemperatureUnit.fahrenheit,
        themeMode: ThemeMode.light,
      );

      final restored = Settings.fromJson(settings.toJson());

      expect(restored.temperatureUnit, TemperatureUnit.fahrenheit);
      expect(restored.themeMode, ThemeMode.light);
    });
  });

  group('formatTemperature', () {
    // U+202A و U+202C همان کاراکترهای نامرئی «چپ‌به‌راست» هستند.
    final mark = String.fromCharCode;
    String ltr(String text) => '${mark(0x202A)}$text${mark(0x202C)}';

    test('دما را گرد می‌کند و جهت متن را چپ‌به‌راست می‌کند', () {
      expect(formatTemperature(7.4, TemperatureUnit.celsius), ltr('7°'));
      expect(formatTemperature(-2.7, TemperatureUnit.celsius), ltr('-3°'));
    });

    test('سلسیوس را به فارنهایت تبدیل می‌کند', () {
      expect(formatTemperature(0, TemperatureUnit.fahrenheit), ltr('32°'));
      expect(formatTemperature(25, TemperatureUnit.fahrenheit), ltr('77°'));
      expect(formatTemperature(-10, TemperatureUnit.fahrenheit), ltr('14°'));
    });
  });

  group('formatWindSpeed', () {
    test('سرعت باد را گرد می‌کند و واحد را می‌نویسد', () {
      expect(formatWindSpeed(5.2), '5 km/h');
      expect(formatWindSpeed(12.7), '13 km/h');
    });
  });
}
