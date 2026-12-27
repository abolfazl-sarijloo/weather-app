import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/settings.dart';
import 'package:weather_app/services/storage_service.dart';

void main() {
  const storage = StorageService();

  // حافظه‌ی گوشی در تست با یک نسخه‌ی موقت و خالی جایگزین می‌شود.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'اگر چیزی ذخیره نشده باشد، شهرها و تنظیمات پیش‌فرض برگردانده می‌شوند',
    () async {
      expect(await storage.loadCities(), City.defaults);

      final settings = await storage.loadSettings();
      expect(settings.temperatureUnit, TemperatureUnit.celsius);
      expect(settings.themeMode, ThemeMode.system);
    },
  );

  test('شهرها و تنظیمات ذخیره می‌شوند و دوباره خوانده می‌شوند', () async {
    const cities = [
      City(
        id: 2988507,
        name: 'پاریس',
        country: 'فرانسه',
        latitude: 10.5,
        longitude: -20.25,
      ),
    ];
    const settings = Settings(
      temperatureUnit: TemperatureUnit.fahrenheit,
      themeMode: ThemeMode.dark,
    );

    await storage.saveCities(cities);
    await storage.saveSettings(settings);

    expect(await storage.loadCities(), cities);
    final loaded = await storage.loadSettings();
    expect(loaded.temperatureUnit, TemperatureUnit.fahrenheit);
    expect(loaded.themeMode, ThemeMode.dark);
  });

  test('اگر داده‌ی ذخیره‌شده خراب باشد، مقادیر پیش‌فرض برمی‌گردند', () async {
    SharedPreferences.setMockInitialValues({
      StorageService.citiesKey: '{این یک JSON نیست',
      StorageService.settingsKey: '{"temperatureUnit": "نامشخص"}',
    });

    expect(await storage.loadCities(), City.defaults);
    final settings = await storage.loadSettings();
    expect(settings.temperatureUnit, TemperatureUnit.celsius);
  });
}
