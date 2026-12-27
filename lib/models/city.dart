/// یک شهر که آب‌وهوای آن نمایش داده می‌شود.
class City {
  const City({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  /// شناسه‌ی یکتای شهر در Open-Meteo.
  final int id;

  /// نام شهر.
  final String name;

  /// نام کشور.
  final String country;

  /// عرض جغرافیایی (بین ۹۰- و ۹۰).
  final double latitude;

  /// طول جغرافیایی (بین ۱۸۰- و ۱۸۰).
  final double longitude;

  /// شهرهایی که در اولین اجرا در «شهرهای من» هستند.
  static const List<City> defaults = [
    City(
      id: 112931,
      name: 'تهران',
      country: 'ایران',
      latitude: 35.69439,
      longitude: 51.42151,
    ),
    City(
      id: 124665,
      name: 'مشهد',
      country: 'ایران',
      latitude: 36.29807,
      longitude: 59.60567,
    ),
    City(
      id: 418863,
      name: 'اصفهان',
      country: 'ایران',
      latitude: 32.65246,
      longitude: 51.67462,
    ),
    City(
      id: 115019,
      name: 'شیراز',
      country: 'ایران',
      latitude: 29.61031,
      longitude: 52.53113,
    ),
    City(
      id: 113646,
      name: 'تبریز',
      country: 'ایران',
      latitude: 38.08,
      longitude: 46.2919,
    ),
    City(
      id: 144448,
      name: 'اهواز',
      country: 'ایران',
      latitude: 31.31901,
      longitude: 48.6842,
    ),
  ];

  /// از JSON ساخته می‌شود؛ هم برای نتیجه‌ی جستجو و هم برای خواندن از حافظه‌ی گوشی.
  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      country: (json['country'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  /// برای ذخیره در حافظه‌ی گوشی.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// دو شهر وقتی یکی هستند که شناسه‌ی یکسانی داشته باشند.
  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
