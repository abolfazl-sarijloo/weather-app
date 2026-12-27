import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/city.dart';
import 'models/settings.dart';
import 'screens/home_screen.dart';
import 'services/geocoding_service.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';
import 'widgets/loading_view.dart';

void main() => runApp(const WeatherApp());

/// ریشه‌ی برنامه: تم، زبان، و وضعیت مشترک صفحه‌ها (شهرها و تنظیمات).
///
/// چون شهرها و تنظیمات در هر سه تب استفاده می‌شوند، همین‌جا نگه‌داری می‌شوند و از
/// طریق پارامترها به [HomeScreen] داده می‌شوند.
class WeatherApp extends StatefulWidget {
  const WeatherApp({
    super.key,
    this.service = const WeatherService(),
    this.geocodingService = const GeocodingService(),
    this.storage = const StorageService(),
  });

  /// سرویس‌های برنامه؛ در تست‌ها می‌توان نسخه‌ی فیک آن‌ها را داد.
  final WeatherService service;
  final GeocodingService geocodingService;
  final StorageService storage;

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  /// شهرهایی که کاربر اضافه کرده است.
  List<City> _cities = City.defaults;

  /// شهری که در تب «آب و هوا» نمایش داده می‌شود.
  City _activeCity = City.defaults.first;

  Settings _settings = const Settings();

  /// تا خواندن شهرها و تنظیمات ذخیره‌شده از حافظه تمام شود.
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  /// شهرها و تنظیمات ذخیره‌شده در اجرای قبلی را می‌خواند.
  Future<void> _loadSavedData() async {
    var cities = City.defaults;
    var settings = const Settings();
    try {
      cities = await widget.storage.loadCities();
      settings = await widget.storage.loadSettings();
    } catch (_) {
      // اگر خواندن اطلاعات ذخیره‌شده ممکن نشد، با مقادیر پیش‌فرض ادامه می‌دهیم.
    }

    if (!mounted) return;
    setState(() {
      _cities = cities;
      _activeCity = cities.first;
      _settings = settings;
      _isLoading = false;
    });
  }

  /// انتخاب شهر برای نمایش در تب «آب و هوا».
  void _selectCity(City city) {
    setState(() => _activeCity = city);
  }

  void _addCity(City city) {
    setState(() {
      _cities = [..._cities, city];
    });
    widget.storage.saveCities(_cities);
  }

  /// حذف یک شهر. صفحه‌ی «شهرها» اجازه نمی‌دهد آخرین شهر حذف شود.
  void _removeCity(City city) {
    setState(() {
      _cities = [
        for (final current in _cities)
          if (current != city) current,
      ];
      if (city == _activeCity) _activeCity = _cities.first;
    });
    widget.storage.saveCities(_cities);
  }

  void _updateSettings(Settings settings) {
    setState(() => _settings = settings);
    widget.storage.saveSettings(settings);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'آب و هوا',
      debugShowCheckedModeBanner: false,
      // زبان فارسی باعث می‌شود چیدمان برنامه راست‌به‌چپ (RTL) شود.
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      // شامل هر سه delegate متریال، کورپرتینو و ویجت‌ها
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _settings.themeMode,
      home: _isLoading
          ? const Scaffold(body: LoadingView())
          : HomeScreen(
              cities: _cities,
              activeCity: _activeCity,
              settings: _settings,
              service: widget.service,
              geocodingService: widget.geocodingService,
              onSelectCity: _selectCity,
              onAddCity: _addCity,
              onRemoveCity: _removeCity,
              onSettingsChanged: _updateSettings,
            ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: brightness,
      ),
      fontFamily: 'Vazirmatn',
    );
  }
}
