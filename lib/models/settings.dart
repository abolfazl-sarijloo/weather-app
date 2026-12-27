import 'package:flutter/material.dart' show ThemeMode;

/// واحدی که دما با آن نمایش داده می‌شود.
enum TemperatureUnit { celsius, fahrenheit }

/// تنظیمات برنامه که کاربر در تب «تنظیمات» تغییر می‌دهد.
class Settings {
  const Settings({
    this.temperatureUnit = TemperatureUnit.celsius,
    this.themeMode = ThemeMode.system,
  });

  final TemperatureUnit temperatureUnit;

  /// تم برنامه: همراه سیستم، همیشه روشن یا همیشه تاریک.
  final ThemeMode themeMode;

  /// نسخه‌ی جدیدی از تنظیمات با فقط چند تغییر.
  Settings copyWith({TemperatureUnit? temperatureUnit, ThemeMode? themeMode}) {
    return Settings(
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  /// برای ذخیره در حافظه‌ی گوشی.
  Map<String, dynamic> toJson() {
    return {
      'temperatureUnit': temperatureUnit.name,
      'themeMode': themeMode.name,
    };
  }

  /// از حافظه‌ی گوشی خوانده می‌شود.
  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      temperatureUnit: TemperatureUnit.values.byName(
        json['temperatureUnit'] as String,
      ),
      themeMode: ThemeMode.values.byName(json['themeMode'] as String),
    );
  }
}
