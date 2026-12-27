import 'dart:math' as math;

import 'weather_condition.dart';

/// همه‌ی اطلاعات هوایی که از API برای یک شهر گرفته می‌شود.
class Weather {
  const Weather({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  /// وضعیت فعلی هوا.
  final CurrentWeather current;

  /// پیش‌بینی ساعتی.
  final List<HourlyWeather> hourly;

  /// پیش‌بینی روزانه.
  final List<DailyWeather> daily;

  /// از پاسخ JSON سرور ساخته می‌شود.
  ///
  /// بخش‌های `hourly` و `daily` در این API «ستونی» هستند؛ یعنی به جای یک آرایه از
  /// آبجکت‌ها، برای هر ویژگی یک آرایه دارند و عضو indexام همه‌ی آرایه‌ها به یک
  /// ساعت (یا یک روز) تعلق دارد.
  factory Weather.fromJson(Map<String, dynamic> json) {
    final currentJson = json['current'] as Map<String, dynamic>;
    final hourlyJson = json['hourly'] as Map<String, dynamic>;
    final dailyJson = json['daily'] as Map<String, dynamic>;
    final hourlyCount = (hourlyJson['time'] as List).length;
    final dailyCount = (dailyJson['time'] as List).length;

    return Weather(
      current: CurrentWeather.fromJson(currentJson),
      hourly: List.generate(
        hourlyCount,
        (index) => HourlyWeather.fromJson(hourlyJson, index),
        growable: false,
      ),
      daily: List.generate(
        dailyCount,
        (index) => DailyWeather.fromJson(dailyJson, index),
        growable: false,
      ),
    );
  }

  /// 24 ساعت آینده، از ساعت فعلی به بعد.
  ///
  /// زمان‌هایی که API می‌دهد «به وقت محلی همان شهر» است؛ برای همین ساعت فعلی هم از
  /// خود API (`current.time`) گرفته می‌شود تا با ساعت گوشی اشتباه نشود.
  List<HourlyWeather> get upcomingHours {
    final now = DateTime(
      current.time.year,
      current.time.month,
      current.time.day,
      current.time.hour,
    );
    var startIndex = hourly.indexWhere((hour) => !hour.time.isBefore(now));
    if (startIndex < 0) startIndex = 0;

    final endIndex = math.min(startIndex + 24, hourly.length);
    return hourly.sublist(startIndex, endIndex);
  }
}

/// وضعیت فعلی هوا.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.precipitation,
    required this.windSpeed,
    required this.isDay,
    required this.weatherCode,
  });

  /// زمانی که این اطلاعات برایش گزارش شده است (به وقت محلی شهر).
  final DateTime time;

  /// دمای هوا بر حسب درجه سانتی‌گراد.
  final double temperature;

  /// دمای احساس‌شده بر حسب درجه سانتی‌گراد.
  final double feelsLike;

  /// رطوبت نسبی بر حسب درصد.
  final int humidity;

  /// میزان بارش بر حسب میلی‌متر.
  final double precipitation;

  /// سرعت باد بر حسب کیلومتر بر ساعت.
  final double windSpeed;

  /// روز است یا شب.
  final bool isDay;

  /// کد WMO وضعیت هوا.
  final int weatherCode;

  /// وضعیت هوا به همراه آیکون مناسب روز یا شب.
  WeatherCondition get condition =>
      WeatherCondition.fromCode(weatherCode, isDay: isDay);

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature_2m'] as num).toDouble(),
      feelsLike: (json['apparent_temperature'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).toInt(),
      precipitation: (json['precipitation'] as num).toDouble(),
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
      isDay: json['is_day'] == 1,
      weatherCode: (json['weather_code'] as num).toInt(),
    );
  }
}

/// وضعیت هوا در یک ساعت مشخص.
class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.precipitationProbability,
    required this.weatherCode,
    required this.isDay,
  });

  final DateTime time;

  /// دما بر حسب درجه سانتی‌گراد.
  final double temperature;

  /// احتمال بارش بر حسب درصد.
  final int precipitationProbability;

  /// کد WMO وضعیت هوا.
  final int weatherCode;

  /// روز است یا شب.
  final bool isDay;

  WeatherCondition get condition =>
      WeatherCondition.fromCode(weatherCode, isDay: isDay);

  /// [json] کل بخش `hourly` است و [index] شماره‌ی ساعت موردنظر.
  factory HourlyWeather.fromJson(Map<String, dynamic> json, int index) {
    return HourlyWeather(
      time: DateTime.parse((json['time'] as List)[index] as String),
      temperature: _numberAt(json['temperature_2m'], index).toDouble(),
      precipitationProbability: _numberAt(
        json['precipitation_probability'],
        index,
      ).toInt(),
      weatherCode: _numberAt(json['weather_code'], index).toInt(),
      isDay: _numberAt(json['is_day'], index) == 1,
    );
  }
}

/// وضعیت هوا در یک روز مشخص.
class DailyWeather {
  const DailyWeather({
    required this.date,
    required this.weatherCode,
    required this.minTemperature,
    required this.maxTemperature,
    required this.precipitationProbability,
  });

  final DateTime date;

  /// کد WMO وضعیت هوا (شدیدترین وضعیت آن روز).
  final int weatherCode;

  /// کمترین دما بر حسب درجه سانتی‌گراد.
  final double minTemperature;

  /// بیشترین دما بر حسب درجه سانتی‌گراد.
  final double maxTemperature;

  /// بیشترین احتمال بارش در آن روز بر حسب درصد.
  final int precipitationProbability;

  WeatherCondition get condition => WeatherCondition.fromCode(weatherCode);

  /// [json] کل بخش `daily` است و [index] شماره‌ی روز موردنظر.
  factory DailyWeather.fromJson(Map<String, dynamic> json, int index) {
    return DailyWeather(
      date: DateTime.parse((json['time'] as List)[index] as String),
      weatherCode: _numberAt(json['weather_code'], index).toInt(),
      minTemperature: _numberAt(json['temperature_2m_min'], index).toDouble(),
      maxTemperature: _numberAt(json['temperature_2m_max'], index).toDouble(),
      precipitationProbability: _numberAt(
        json['precipitation_probability_max'],
        index,
      ).toInt(),
    );
  }
}

/// عضو [index]ام یک آرایه‌ی عددی را برمی‌گرداند؛ اگر null بود صفر.
///
/// بعضی مقادیر (مثل احتمال بارش) ممکن است در پاسخ سرور null باشند.
num _numberAt(dynamic values, int index) => (values[index] as num?) ?? 0;
