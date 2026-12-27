import '../models/settings.dart';

/// دما را بر حسب [unit] برای نمایش به شکل «7°» یا «-3°» تبدیل می‌کند.
String formatTemperature(double celsius, TemperatureUnit unit) {
  final double value = unit == TemperatureUnit.fahrenheit
      ? celsius * 9 / 5 + 32
      : celsius;

  // دو کاراکتر نامرئی «چپ‌به‌راست» (U+202A و U+202C) دور عدد می‌آیند تا علامت منفی
  // در متن راست‌به‌چپ سمت چپ عدد بماند و «-3°» به شکل «3°-» دیده نشود.
  const ltrStart = 0x202A;
  const ltrEnd = 0x202C;
  return '${String.fromCharCode(ltrStart)}${value.round()}°${String.fromCharCode(ltrEnd)}';
}

/// سرعت باد را به شکل «12 km/h» می‌نویسد.
String formatWindSpeed(double kilometersPerHour) =>
    '${kilometersPerHour.round()} km/h';
