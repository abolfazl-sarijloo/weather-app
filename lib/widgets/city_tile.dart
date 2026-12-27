import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/settings.dart';
import '../models/weather.dart';
import '../utils/format.dart';

/// یک سطر از «شهرهای من»: نام شهر، آب‌وهوای فعلی و دکمه‌ی حذف.
class CityTile extends StatelessWidget {
  const CityTile({
    super.key,
    required this.city,
    required this.weather,
    required this.unit,
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
  });

  final City city;
  final CurrentWeather weather;

  /// واحد نمایش دما (سلسیوس یا فارنهایت).
  final TemperatureUnit unit;

  /// این شهر الان در تب «آب و هوا» باز است یا نه.
  final bool isSelected;

  /// با لمس سطر صدا زده می‌شود.
  final VoidCallback onTap;

  /// با زدن دکمه‌ی حذف صدا زده می‌شود.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      selected: isSelected,
      // شهرِ در حال نمایش با رنگ پس‌زمینه‌ی متفاوت مشخص می‌شود.
      selectedTileColor: theme.colorScheme.secondaryContainer,
      leading: Icon(weather.condition.icon, color: theme.colorScheme.primary),
      title: Text(city.name),
      subtitle: Text('${city.country} · ${weather.condition.description}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatTemperature(weather.temperature, unit),
            style: theme.textTheme.titleMedium,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'حذف',
            onPressed: onDelete,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
