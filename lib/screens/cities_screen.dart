import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/settings.dart';
import '../models/weather.dart';
import '../services/geocoding_service.dart';
import '../services/weather_service.dart';
import '../widgets/city_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';

/// تب «شهرها»: جستجو و افزودن شهر، و فهرست «شهرهای من» با آب‌وهوای فعلی هر شهر.
class CitiesScreen extends StatefulWidget {
  const CitiesScreen({
    super.key,
    required this.cities,
    required this.activeCity,
    required this.unit,
    required this.service,
    required this.geocodingService,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
  });

  /// همه‌ی شهرهای کاربر.
  final List<City> cities;

  /// شهری که الان در تب «آب و هوا» نمایش داده می‌شود.
  final City activeCity;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  /// سرویس‌های دریافت آب‌وهوا و جستجوی شهر (در تست‌ها با سرویس فیک جایگزین می‌شوند).
  final WeatherService service;
  final GeocodingService geocodingService;

  /// با زدن دکمه‌ی «افزودن» کنار نتیجه‌ی جستجو صدا زده می‌شود.
  final ValueChanged<City> onAdd;

  /// با زدن دکمه‌ی حذف کنار هر شهر صدا زده می‌شود.
  final ValueChanged<City> onRemove;

  /// با لمس هر شهر صدا زده می‌شود تا آب‌وهوایش در تب اول باز شود.
  final ValueChanged<City> onOpen;

  @override
  State<CitiesScreen> createState() => _CitiesScreenState();
}

class _CitiesScreenState extends State<CitiesScreen> {
  /// برای اعتبارسنجی فرم جستجو.
  final _formKey = GlobalKey<FormState>();

  /// متن داخل کادر جستجو را نگه می‌دارد.
  final _searchController = TextEditingController();

  /// نتیجه‌ی آخرین جستجو؛ null یعنی هنوز جستجویی انجام نشده است.
  List<City>? _results;
  bool _isSearching = false;

  /// آب‌وهوای فعلی هر شهر، به همان ترتیب فهرست شهرها.
  late Future<List<CurrentWeather>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  @override
  void didUpdateWidget(covariant CitiesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // وقتی شهری اضافه یا حذف می‌شود، فهرست دوباره از سرور گرفته می‌شود.
    if (!identical(widget.cities, oldWidget.cities)) _loadWeather();
  }

  @override
  void dispose() {
    // کنترلر متن باید آزاد شود تا حافظه اشغال نماند.
    _searchController.dispose();
    super.dispose();
  }

  /// برای هر شهر یک درخواست «وضعیت فعلی» می‌فرستد و منتظر همه می‌ماند.
  void _loadWeather() {
    _weatherFuture = Future.wait([
      for (final city in widget.cities)
        widget.service.fetchCurrentWeather(city),
    ]);
  }

  /// متن کادر جستجو را به سرور می‌فرستد و نتیجه را نشان می‌دهد.
  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) return;

    // کیبورد بسته شود تا نتایج دیده شود.
    FocusScope.of(context).unfocus();

    setState(() {
      _isSearching = true;
      _results = null;
    });

    try {
      final results = await widget.geocodingService.search(
        _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _results = results;
        _isSearching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSearching = false);
      _showMessage('جستجو ممکن نشد؛ اینترنت خود را بررسی کنید.');
    }
  }

  void _add(City city) {
    if (widget.cities.contains(city)) {
      _showMessage('${city.name} قبلاً در فهرست هست.');
      return;
    }
    widget.onAdd(city);
    _showMessage('${city.name} به شهرهای شما اضافه شد.');

    // کادر جستجو و نتایج پاک می‌شوند؛ شهر جدید در «شهرهای من» دیده می‌شود.
    _searchController.clear();
    setState(() {
      _results = null;
    });
  }

  void _remove(City city) {
    if (widget.cities.length <= 1) {
      _showMessage('دست‌کم یک شهر باید در فهرست بماند.');
      return;
    }
    widget.onRemove(city);
    _showMessage('${city.name} حذف شد.');
  }

  /// پیام کوتاه در پایین صفحه (SnackBar).
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('شهرها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'به‌روزرسانی',
            onPressed: () => setState(_loadWeather),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) => _search(),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'نام یک شهر را بنویسید.';
                }
                return null;
              },
              decoration: InputDecoration(
                labelText: 'افزودن شهر',
                helperText: 'نام شهر را وارد کنید',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'جستجو',
                  onPressed: _search,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._buildSearchSection(theme),
          Text('شهرهای من', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _buildSavedCities(),
        ],
      ),
    );
  }

  /// قسمت نتایج جستجو: هیچ، در حال جستجو، پیدا نشد، یا فهرست نتایج.
  List<Widget> _buildSearchSection(ThemeData theme) {
    final results = _results;
    if (_isSearching) {
      return const [LinearProgressIndicator(), SizedBox(height: 24)];
    }
    if (results == null) return const [];

    if (results.isEmpty) {
      return const [Text('شهری با این نام پیدا نشد.'), SizedBox(height: 16)];
    }

    return [
      Text('نتایج جستجو', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [for (final city in results) _resultTile(city)],
        ),
      ),
      const SizedBox(height: 16),
    ];
  }

  /// یکی از شهرهای پیدا شده در جستجو.
  Widget _resultTile(City city) {
    final theme = Theme.of(context);
    final isAdded = widget.cities.contains(city);

    return ListTile(
      leading: const Icon(Icons.location_on_outlined),
      title: Text(city.name),
      subtitle: Text(city.country),
      trailing: isAdded
          ? Icon(Icons.check, color: theme.colorScheme.primary)
          : IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'افزودن به شهرهای من',
              onPressed: () => _add(city),
            ),
      onTap: isAdded ? null : () => _add(city),
    );
  }

  /// فهرست «شهرهای من» همراه با آب‌وهوای فعلی هر شهر.
  Widget _buildSavedCities() {
    return FutureBuilder<List<CurrentWeather>>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: LoadingView(),
          );
        }
        if (snapshot.hasError) {
          return ErrorView(onRetry: () => setState(_loadWeather));
        }

        final weatherList = snapshot.data!;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var index = 0; index < widget.cities.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                CityTile(
                  city: widget.cities[index],
                  weather: weatherList[index],
                  unit: widget.unit,
                  isSelected: widget.cities[index] == widget.activeCity,
                  onTap: () => widget.onOpen(widget.cities[index]),
                  onDelete: () => _remove(widget.cities[index]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
