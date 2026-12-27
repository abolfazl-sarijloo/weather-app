import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/settings.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/weather_details.dart';

/// تب «آب و هوا»: وضعیت فعلی و پیش‌بینی شهر انتخاب‌شده.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({
    super.key,
    required this.city,
    required this.cities,
    required this.unit,
    required this.service,
    required this.onCitySelected,
  });

  /// شهری که آب‌وهوایش نمایش داده می‌شود.
  final City city;

  /// همه‌ی شهرهای کاربر؛ برای منوی انتخاب سریع در نوار بالا.
  final List<City> cities;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  /// سرویسی که اطلاعات هوا را می‌گیرد (در تست‌ها با یک سرویس فیک جایگزین می‌شود).
  final WeatherService service;

  /// با انتخاب شهری از منوی بالا صدا زده می‌شود.
  final ValueChanged<City> onCitySelected;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  /// درخواست جاری. عمداً بیرون از build ساخته و نگه‌داری می‌شود تا با هر بار
  /// بازسازی صفحه، درخواست تکرار نشود.
  late Future<Weather> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  @override
  void didUpdateWidget(covariant WeatherScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // وقتی از تب «شهرها» شهر دیگری انتخاب می‌شود، آب‌وهوای شهر جدید گرفته می‌شود.
    if (widget.city != oldWidget.city) _loadWeather();
  }

  /// یک درخواست جدید به سرور می‌سازد.
  void _loadWeather() {
    _weatherFuture = widget.service.fetchWeather(widget.city);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('آب و هوا'),
        actions: [
          _CityMenu(
            cities: widget.cities,
            value: widget.city,
            onSelected: widget.onCitySelected,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'به‌روزرسانی',
            onPressed: () => setState(_loadWeather),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<Weather>(
        future: _weatherFuture,
        builder: (context, snapshot) {
          // 1) هنوز پاسخ سرور نرسیده
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          // 2) درخواست با خطا تمام شده است
          if (snapshot.hasError) {
            return ErrorView(onRetry: () => setState(_loadWeather));
          }
          // 3) داده آماده است
          return WeatherDetails(
            cityName: widget.city.name,
            weather: snapshot.data!,
            unit: widget.unit,
          );
        },
      ),
    );
  }
}

/// دکمه‌ی انتخاب شهر در نوار بالای صفحه (AppBar).
class _CityMenu extends StatelessWidget {
  const _CityMenu({
    required this.cities,
    required this.value,
    required this.onSelected,
  });

  /// همه‌ی شهرهایی که می‌توان انتخاب کرد.
  final List<City> cities;

  /// شهر انتخاب‌شده‌ی فعلی.
  final City value;

  /// با انتخاب هر شهر از فهرست صدا زده می‌شود.
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<City>(
      tooltip: 'انتخاب شهر',
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final city in cities)
          PopupMenuItem(
            value: city,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(city.name),
                if (city == value) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.check, size: 18),
                ],
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value.name, style: Theme.of(context).textTheme.titleMedium),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
