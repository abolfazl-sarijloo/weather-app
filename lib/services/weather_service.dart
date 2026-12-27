import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/weather.dart';

/// ارتباط با API اوپن‌متئو (Open-Meteo).
class WeatherService {
  const WeatherService();

  /// اطلاعاتی که برای «وضعیت فعلی» از سرور خواسته می‌شود.
  static const String _currentParams =
      'temperature_2m,relative_humidity_2m,apparent_temperature,'
      'is_day,precipitation,weather_code,wind_speed_10m';

  /// آب‌وهوای کامل [city] را از سرور می‌گیرد: وضعیت فعلی و پیش‌بینی ۷ روز آینده.
  ///
  /// اگر پاسخ سرور موفق نباشد یا اینترنت در دسترس نباشد، خطا (Exception) پرتاب می‌شود.
  Future<Weather> fetchWeather(City city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      ..._locationParams(city),
      'current': _currentParams,
      'hourly': 'temperature_2m,weather_code,precipitation_probability,is_day',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '7',
    });

    return Weather.fromJson(await _getJson(uri));
  }

  /// فقط وضعیت فعلی هوا را می‌گیرد؛ برای فهرست کوتاه شهرها که پیش‌بینی لازم ندارد.
  Future<CurrentWeather> fetchCurrentWeather(City city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      ..._locationParams(city),
      'current': _currentParams,
      'timezone': 'auto',
    });

    final json = await _getJson(uri);
    return CurrentWeather.fromJson(json['current'] as Map<String, dynamic>);
  }

  /// موقعیت شهر به‌صورت پارامترهای URL.
  static Map<String, String> _locationParams(City city) => {
    'latitude': city.latitude.toString(),
    'longitude': city.longitude.toString(),
  };

  /// درخواست را می‌فرستد، کد وضعیت را بررسی می‌کند و پاسخ JSON را برمی‌گرداند.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    // timeout: اگر سرور تا ۱۵ ثانیه جواب نداد، درخواست رها می‌شود.
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('سرور پاسخ نداد (کد وضعیت ${response.statusCode})');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
