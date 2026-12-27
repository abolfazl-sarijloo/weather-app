import 'package:flutter/material.dart';

import '../models/settings.dart';
import '../widgets/choice_tile.dart';

/// تب «تنظیمات»: واحد دما، ظاهر برنامه و اطلاعات برنامه.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final Settings settings;

  /// با تغییر هر تنظیم، نسخه‌ی جدید تنظیمات به این تابع داده می‌شود.
  final ValueChanged<Settings> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('واحد دما', style: titleStyle),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ChoiceTile(
                  title: 'سلسیوس (سانتی‌گراد)',
                  isSelected:
                      settings.temperatureUnit == TemperatureUnit.celsius,
                  onTap: () => onChanged(
                    settings.copyWith(temperatureUnit: TemperatureUnit.celsius),
                  ),
                ),
                const Divider(height: 1),
                ChoiceTile(
                  title: 'فارنهایت',
                  isSelected:
                      settings.temperatureUnit == TemperatureUnit.fahrenheit,
                  onTap: () => onChanged(
                    settings.copyWith(
                      temperatureUnit: TemperatureUnit.fahrenheit,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('ظاهر برنامه', style: titleStyle),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ChoiceTile(
                  title: 'همراه سیستم',
                  isSelected: settings.themeMode == ThemeMode.system,
                  onTap: () =>
                      onChanged(settings.copyWith(themeMode: ThemeMode.system)),
                ),
                const Divider(height: 1),
                ChoiceTile(
                  title: 'همیشه روشن',
                  isSelected: settings.themeMode == ThemeMode.light,
                  onTap: () =>
                      onChanged(settings.copyWith(themeMode: ThemeMode.light)),
                ),
                const Divider(height: 1),
                ChoiceTile(
                  title: 'همیشه تاریک',
                  isSelected: settings.themeMode == ThemeMode.dark,
                  onTap: () =>
                      onChanged(settings.copyWith(themeMode: ThemeMode.dark)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('درباره‌ی برنامه', style: titleStyle),
          const SizedBox(height: 8),
          const Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.public),
                  title: Text('منبع داده‌ی آب‌وهوا'),
                  subtitle: Text('Open-Meteo — open-meteo.com'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('نسخه‌ی برنامه'),
                  subtitle: Text('1.0.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
