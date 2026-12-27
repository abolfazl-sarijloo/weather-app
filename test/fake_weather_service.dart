import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/weather_service.dart';

/// سرویس فیک: به جای سرور واقعی، داده‌ی از پیش تعیین‌شده برمی‌گرداند.
///
/// چون از [WeatherService] ارث برده و فقط متدهای دریافت داده را جایگزین می‌کند،
/// صفحه‌ها متوجه تفاوت آن با سرویس واقعی نمی‌شوند.
class FakeWeatherService extends WeatherService {
  FakeWeatherService({this.weather, this.error});

  /// داده‌ای که برگردانده می‌شود.
  Weather? weather;

  /// اگر پر باشد، به جای داده، همین خطا برگردانده می‌شود.
  Object? error;

  /// اگر پر باشد، همین Future (که هنوز تمام نشده) به جای پیش‌بینی کامل برگردانده می‌شود.
  Future<Weather>? pending;

  /// شهرهایی که پیش‌بینی کامل برایشان خواسته شده است.
  final List<City> requestedCities = [];

  @override
  Future<Weather> fetchWeather(City city) {
    requestedCities.add(city);
    if (pending != null) return pending!;
    if (error != null) return Future.error(error!);
    if (weather != null) return Future.value(weather);
    throw StateError('FakeWeatherService به weather یا error نیاز دارد');
  }

  @override
  Future<CurrentWeather> fetchCurrentWeather(City city) {
    if (error != null) return Future.error(error!);
    if (weather != null) return Future.value(weather!.current);
    throw StateError('FakeWeatherService به weather یا error نیاز دارد');
  }
}
