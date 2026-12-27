import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';

/// جستجوی شهر با نام، با API جستجوی اوپن‌متئو (Open-Meteo Geocoding).
class GeocodingService {
  const GeocodingService();

  /// شهرهایی را برمی‌گرداند که نامشان شبیه [query] باشد (حداکثر ۸ شهر).
  ///
  /// نام ورودی باید با حروف لاتین باشد (مثلاً «Paris»)، ولی نام شهر و کشور در
  /// جواب به فارسی است.
  Future<List<City>> search(String query) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '8',
      'language': 'fa',
      'format': 'json',
    });

    // timeout: اگر سرور تا ۱۵ ثانیه جواب نداد، درخواست رها می‌شود.
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('سرور پاسخ نداد (کد وضعیت ${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    // وقتی چیزی پیدا نشود، کلید results در پاسخ وجود ندارد.
    final results = (json['results'] as List?) ?? const [];
    return [
      for (final result in results)
        City.fromJson(result as Map<String, dynamic>),
    ];
  }
}
