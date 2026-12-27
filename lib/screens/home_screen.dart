import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/settings.dart';
import '../services/geocoding_service.dart';
import '../services/weather_service.dart';
import 'cities_screen.dart';
import 'settings_screen.dart';
import 'weather_screen.dart';

/// صفحه‌ی اصلی برنامه: سه تب با نوار پایین (BottomNavigationBar).
///
/// خودش وضعتی ندارد و همه‌چیز را از ریشه‌ی برنامه می‌گیرد؛ چون شهرها و تنظیمات
/// بین هر سه تب مشترک‌اند، در یک جا (کلاس `WeatherApp`) نگه‌داری می‌شوند.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.cities,
    required this.activeCity,
    required this.settings,
    required this.service,
    required this.geocodingService,
    required this.onSelectCity,
    required this.onAddCity,
    required this.onRemoveCity,
    required this.onSettingsChanged,
  });

  /// همه‌ی شهرهای کاربر.
  final List<City> cities;

  /// شهری که در تب «آب و هوا» نمایش داده می‌شود.
  final City activeCity;

  final Settings settings;
  final WeatherService service;
  final GeocodingService geocodingService;

  /// با انتخاب یک شهر صدا زده می‌شود.
  final ValueChanged<City> onSelectCity;

  /// با افزودن یک شهر در تب «شهرها» صدا زده می‌شود.
  final ValueChanged<City> onAddCity;

  /// با حذف یک شهر در تب «شهرها» صدا زده می‌شود.
  final ValueChanged<City> onRemoveCity;

  /// با تغییر هر تنظیم صدا زده می‌شود.
  final ValueChanged<Settings> onSettingsChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// شماره‌ی تب فعال: 0 = آب و هوا، 1 = شهرها، 2 = تنظیمات.
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    // اگر کیبورد باز باشد (مثلاً بعد از جستجو) بسته شود.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentIndex = index);
  }

  /// با لمس یک شهر در تب «شهرها»: آن شهر انتخاب می‌شود و به تب اول برمی‌گردیم.
  void _openCity(City city) {
    widget.onSelectCity(city);
    setState(() => _currentIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // هر سه صفحه زنده نگه داشته می‌شوند و فقط یکی نمایش داده می‌شود؛ برای همین
      // وقتی به تب «آب و هوا» برمی‌گردیم، درخواست از نو تکرار نمی‌شود.
      body: IndexedStack(
        index: _currentIndex,
        children: [
          WeatherScreen(
            city: widget.activeCity,
            cities: widget.cities,
            unit: widget.settings.temperatureUnit,
            service: widget.service,
            onCitySelected: widget.onSelectCity,
          ),
          CitiesScreen(
            cities: widget.cities,
            activeCity: widget.activeCity,
            unit: widget.settings.temperatureUnit,
            service: widget.service,
            geocodingService: widget.geocodingService,
            onAdd: widget.onAddCity,
            onRemove: widget.onRemoveCity,
            onOpen: _openCity,
          ),
          SettingsScreen(
            settings: widget.settings,
            onChanged: widget.onSettingsChanged,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.wb_sunny),
            label: 'آب و هوا',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_city),
            label: 'شهرها',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'تنظیمات'),
        ],
      ),
    );
  }
}
