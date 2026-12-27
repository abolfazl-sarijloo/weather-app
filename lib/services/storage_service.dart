import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/settings.dart';

/// ذخیره‌ی شهرها و تنظیمات روی گوشی تا بعد از بستن برنامه هم بمانند.
///
/// هر مقدار به‌صورت یک رشته‌ی JSON ذخیره می‌شود.
class StorageService {
  const StorageService();

  /// نام کلیدهایی که در حافظه استفاده می‌شوند.
  static const String citiesKey = 'cities';
  static const String settingsKey = 'settings';

  /// شهرهای ذخیره‌شده را می‌خواند؛ اگر چیزی نبود شهرهای پیش‌فرض را برمی‌گرداند.
  Future<List<City>> loadCities() async {
    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(citiesKey);
    if (saved == null) return City.defaults;

    try {
      final List items = jsonDecode(saved) as List;
      final cities = [
        for (final item in items) City.fromJson(item as Map<String, dynamic>),
      ];
      return cities.isEmpty ? City.defaults : cities;
    } catch (_) {
      // اگر داده‌ی ذخیره‌شده خراب باشد، با شهرهای پیش‌فرض ادامه می‌دهیم.
      return City.defaults;
    }
  }

  Future<void> saveCities(List<City> cities) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode([
      for (final city in cities) city.toJson(),
    ]);
    await prefs.setString(citiesKey, encoded);
  }

  /// تنظیمات ذخیره‌شده را می‌خواند؛ اگر چیزی نبود تنظیمات پیش‌فرض را برمی‌گرداند.
  Future<Settings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(settingsKey);
    if (saved == null) return const Settings();

    try {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      return Settings.fromJson(json);
    } catch (_) {
      // اگر داده‌ی ذخیره‌شده خراب باشد، با تنظیمات پیش‌فرض ادامه می‌دهیم.
      return const Settings();
    }
  }

  Future<void> saveSettings(Settings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }
}
