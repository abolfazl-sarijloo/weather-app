import 'package:flutter/material.dart';

/// وضعیت هوا (مثل «باران» یا «آسمان صاف») همراه با آیکون مناسب آن.
///
/// Open-Meteo به جای متن، فقط یک عدد به نام «کد WMO» برمی‌گرداند و طبق مستندات
/// خودش، تبدیل این کد به توصیف باید در سمت کلاینت انجام شود.
class WeatherCondition {
  const WeatherCondition(this.description, this.icon);

  /// توصیف فارسی وضعیت هوا.
  final String description;

  /// آیکون مناسب برای نمایش در رابط کاربری.
  final IconData icon;

  /// کد WMO را به وضعیت هوا تبدیل می‌کند.
  factory WeatherCondition.fromCode(int code, {bool isDay = true}) {
    final condition =
        _conditions[code] ??
        const WeatherCondition('نامشخص', Icons.help_outline);

    // در شب، برای آسمان صاف یا کم‌ابری به جای خورشید ماه نشان می‌دهیم.
    if (!isDay && code <= 2) {
      return WeatherCondition(condition.description, Icons.nightlight_round);
    }
    return condition;
  }

  /// کدهای WMO و معنی آن‌ها (برگرفته از مستندات Open-Meteo).
  static const Map<int, WeatherCondition> _conditions = {
    0: WeatherCondition('آسمان صاف', Icons.wb_sunny),
    1: WeatherCondition('عمدتاً صاف', Icons.wb_sunny),
    2: WeatherCondition('نیمه‌ابری', Icons.wb_cloudy),
    3: WeatherCondition('ابری', Icons.cloud),
    45: WeatherCondition('مه', Icons.foggy),
    48: WeatherCondition('مه یخ‌زننده', Icons.foggy),
    51: WeatherCondition('نمه‌باران سبک', Icons.grain),
    53: WeatherCondition('نمه‌باران متوسط', Icons.grain),
    55: WeatherCondition('نمه‌باران شدید', Icons.grain),
    56: WeatherCondition('نمه‌باران یخ‌زننده سبک', Icons.grain),
    57: WeatherCondition('نمه‌باران یخ‌زننده شدید', Icons.grain),
    61: WeatherCondition('باران سبک', Icons.water_drop),
    63: WeatherCondition('باران متوسط', Icons.water_drop),
    65: WeatherCondition('باران شدید', Icons.water_drop),
    66: WeatherCondition('باران یخ‌زننده سبک', Icons.water_drop),
    67: WeatherCondition('باران یخ‌زننده شدید', Icons.water_drop),
    71: WeatherCondition('برف سبک', Icons.ac_unit),
    73: WeatherCondition('برف متوسط', Icons.ac_unit),
    75: WeatherCondition('برف سنگین', Icons.ac_unit),
    77: WeatherCondition('دانه‌های برف', Icons.ac_unit),
    80: WeatherCondition('رگبار سبک', Icons.umbrella),
    81: WeatherCondition('رگبار متوسط', Icons.umbrella),
    82: WeatherCondition('رگبار شدید', Icons.umbrella),
    85: WeatherCondition('رگبار برفی سبک', Icons.ac_unit),
    86: WeatherCondition('رگبار برفی شدید', Icons.ac_unit),
    95: WeatherCondition('رعد و برق', Icons.thunderstorm),
    96: WeatherCondition('رعد و برق با تگرگ سبک', Icons.thunderstorm),
    97: WeatherCondition('رعد و برق شدید', Icons.thunderstorm),
    99: WeatherCondition('رعد و برق با تگرگ سنگین', Icons.thunderstorm),
  };
}
