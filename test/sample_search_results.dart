import 'package:weather_app/models/city.dart';

/// یک آیتم نمونه از پاسخ API جستجوی شهر برای عبارت «Paris» (کوتاه‌شده).
///
/// ساختارش همان چیزی است که Open-Meteo برمی‌گرداند.
const Map<String, dynamic> sampleSearchJson = {
  'id': 2988507,
  'name': 'پاریس',
  'latitude': 48.85341,
  'longitude': 2.3488,
  'country_code': 'FR',
  'country': 'فرانسه',
  'admin1': 'ایل-دو-فرانس',
  'population': 2110694,
};

/// نتیجه‌های نمونه‌ای که سرویس جستجوی فیک برمی‌گرداند.
const List<City> sampleSearchResults = [
  City(
    id: 2988507,
    name: 'پاریس',
    country: 'فرانسه',
    latitude: 48.85341,
    longitude: 2.3488,
  ),
  City(
    id: 1850147,
    name: 'توکیو',
    country: 'ژاپن',
    latitude: 35.6895,
    longitude: 139.69171,
  ),
];
