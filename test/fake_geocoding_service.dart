import 'package:weather_app/models/city.dart';
import 'package:weather_app/services/geocoding_service.dart';

/// سرویس جستجوی فیک: به جای سرور واقعی، نتیجه‌ی از پیش تعیین‌شده برمی‌گرداند.
class FakeGeocodingService extends GeocodingService {
  FakeGeocodingService({this.results = const []});

  /// شهرهایی که برای هر جستجو برگردانده می‌شوند.
  final List<City> results;

  /// عبارت‌هایی که برایشان جستجو شده است.
  final List<String> queries = [];

  @override
  Future<List<City>> search(String query) {
    queries.add(query);
    return Future.value(results);
  }
}
