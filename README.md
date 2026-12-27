# آب و هوا

اپلیکیشن آب‌وهوا با **Flutter** که اطلاعات را از API رایگان [Open-Meteo](https://open-meteo.com)
می‌گیرد. این API نیاز به کلید (API Key) یا حساب کاربری ندارد.

| تب «آب و هوا» | تب «شهرها» | تب «تنظیمات» |
| --- | --- | --- |
| ![آب و هوا](docs/screenshot_home.png) | ![شهرها](docs/screenshot_cities.png) | ![تنظیمات](docs/screenshot_settings.png) |

## امکانات

- **تب «آب و هوا»:** وضعیت فعلی (دما، توصیف هوا، دمای احساس‌شده، رطوبت، باد، بارش)،
  پیش‌بینی ۲۴ ساعت آینده و پیش‌بینی ۷ روز آینده. انتخاب سریع شهر از منوی نوار بالا.
- **تب «شهرها»:** جستجوی هر شهر از سراسر دنیا، افزودن با یک لمس، و فهرست «شهرهای من»
  همراه با آب‌وهوای فعلی هر شهر. با لمس هر شهر، آب‌وهوای کاملش در تب اول باز می‌شود و
  با دکمه‌ی سطل زباله حذف می‌شود.
- **تب «تنظیمات»:** واحد دما (سلسیوس یا فارنهایت) و ظاهر برنامه (همراه سیستم، همیشه
  روشن یا همیشه تاریک).
- **نوار پایین صفحه (BottomNavigationBar)** برای جابه‌جایی بین سه تب.
- **ذخیره‌سازی:** شهرهای افزوده‌شده و تنظیمات بعد از بستن برنامه هم می‌مانند.
- **مدیریت حالت‌ها:** نشانگر بارگذاری تا رسیدن پاسخ سرور، پیام خطا با دکمه‌ی «تلاش
  دوباره»، و پیام‌های کوتاه (SnackBar) بعد از افزودن یا حذف شهر.
- **فارسی و راست‌به‌چپ** با فونت وزیرمتن.

## جریان کار برنامه

1. تابع `main` با `runApp` برنامه را شروع می‌کند. کلاس `WeatherApp` (در `main.dart`)
   ریشه‌ی برنامه است.
2. `WeatherApp` در `initState` شهرها و تنظیمات ذخیره‌شده را با `StorageService` می‌خواند.
   چون این دو در هر سه تب استفاده می‌شوند، همین‌جا نگه‌داری می‌شوند و از طریق پارامترها
   به `HomeScreen` و بقیه‌ی صفحه‌ها داده می‌شوند.
3. `HomeScreen` یک `Scaffold` با `BottomNavigationBar` و یک `IndexedStack` از سه صفحه است.
4. هر صفحه با یک سرویس با سرور کار می‌کند:
   - `WeatherService.fetchWeather` پیش‌بینی کامل یک شهر را می‌گیرد.
   - `WeatherService.fetchCurrentWeather` فقط وضعیت فعلی را می‌گیرد (برای فهرست شهرها).
   - `GeocodingService.search` نام شهر را جستجو می‌کند.
5. هر سرویس با پکیج `http` یک درخواست GET می‌فرستد، `statusCode` را بررسی می‌کند و پاسخ
   JSON را با `jsonDecode` به `Map<String, dynamic>` تبدیل می‌کند. سپس کلاس‌های مدل
   (`City`، `Weather`، ...) با سازنده‌های `fromJson` خودشان از این `Map` ساخته می‌شوند.
6. در صفحه‌ها یک `FutureBuilder` بر اساس وضعیت درخواست یکی از سه حالت را نشان می‌دهد:
   در انتظار (`LoadingView`)، خطا (`ErrorView`) یا نمایش داده.

## ساختار پروژه

```text
lib/
├── main.dart                      ← ریشه‌ی برنامه: تم، زبان و وضعیت مشترک (شهرها و تنظیمات)
├── models/
│   ├── city.dart                  ← کلاس City، شهرهای پیش‌فرض، fromJson و toJson
│   ├── settings.dart              ← کلاس Settings و واحد دما
│   ├── weather.dart               ← کلاس‌های مدل هوا و fromJson آن‌ها
│   └── weather_condition.dart     ← تبدیل کد WMO به توصیف فارسی و آیکون
├── services/
│   ├── weather_service.dart       ← دریافت آب‌وهوا از Open-Meteo
│   ├── geocoding_service.dart     ← جستجوی شهر با API اوپن‌متئو
│   └── storage_service.dart       ← ذخیره و خواندن شهرها و تنظیمات (shared_preferences)
├── screens/
│   ├── home_screen.dart           ← نوار پایین و سه تب
│   ├── weather_screen.dart        ← تب «آب و هوا»
│   ├── cities_screen.dart         ← تب «شهرها»: فرم جستجو و فهرست شهرهای من
│   └── settings_screen.dart       ← تب «تنظیمات»
├── widgets/
│   ├── current_weather_card.dart  ← کارت وضعیت فعلی
│   ├── hourly_forecast_list.dart  ← نوار افقی ساعات آینده
│   ├── daily_forecast_list.dart   ← فهرست ۷ روز آینده
│   ├── weather_details.dart       ← چیدمان محتوای تب «آب و هوا»
│   ├── city_tile.dart             ← یک سطر از «شهرهای من»
│   ├── choice_tile.dart           ← گزینه‌ی انتخابی (مثل دکمه‌ی رادیویی) در تنظیمات
│   ├── loading_view.dart          ← حالت بارگذاری
│   └── error_view.dart            ← حالت خطا
└── utils/
    └── format.dart                ← نوشتن دما و سرعت باد

test/
├── weather_test.dart              ← تست واحد مدل‌های هوا
├── settings_test.dart             ← تست واحد City، Settings و توابع قالب‌بندی
├── storage_test.dart              ← تست واحد ذخیره‌سازی
├── widget_test.dart               ← تست ویجت صفحه‌ها (۱۲ تست)
├── fake_weather_service.dart      ← سرویس فیک آب‌وهوا برای تست‌ها
├── fake_geocoding_service.dart    ← سرویس فیک جستجو برای تست‌ها
├── sample_weather_data.dart       ← پاسخ نمونه‌ی API آب‌وهوا
└── sample_search_results.dart     ← پاسخ نمونه‌ی API جستجوی شهر

assets/fonts/                      ← فونت وزیرمتن (با مجوز OFL)
docs/                              ← اسکرین‌شات‌ها
```

## مفاهیم درس و جای هر کدام در پروژه

| مفهوم | کجا استفاده شده |
| --- | --- |
| `StatefulWidget`، `State`، `setState`، `initState` | `main.dart`، همه‌ی `screens/` |
| `didUpdateWidget` (نوسازی درخواست با تغییر شهر) | `weather_screen.dart`، `cities_screen.dart` |
| `dispose` و آزاد کردن `TextEditingController` | `cities_screen.dart` |
| `Future`، `async`، `await`، `Future.wait` | `services/`، `cities_screen.dart` |
| `FutureBuilder` و `AsyncSnapshot` | `weather_screen.dart`، `cities_screen.dart` |
| درخواست HTTP با پکیج `http` و بررسی `statusCode` | `services/weather_service.dart`، `services/geocoding_service.dart` |
| `jsonDecode`، `jsonEncode` و `Map<String, dynamic>` | `services/` |
| کلاس مدل با سازنده‌ی `factory ... fromJson` و متد `toJson` | `models/` |
| `enum`، `copyWith`، بازنویسی `==` | `models/settings.dart`، `models/city.dart` |
| `Scaffold`، `AppBar`، `bottomNavigationBar` با `BottomNavigationBar` | `screens/` |
| `Form`، `TextFormField`، `validator`، `GlobalKey<FormState>` | `cities_screen.dart` |
| `SnackBar` با `ScaffoldMessenger` | `cities_screen.dart` |
| `ListView`، `ListView.builder`، `ListTile`، `Row`، `Column`، `Expanded` | `screens/`، `widgets/` |
| `Stack`، `Positioned` و `LayoutBuilder` | `widgets/daily_forecast_list.dart` |
| `Card`، `PopupMenuButton`، `IconButton`، `Divider` | `screens/`، `widgets/` |
| `Theme.of`، `ThemeData`، `ColorScheme.fromSeed`، `themeMode` | `main.dart`، `widgets/` |
| ذخیره‌سازی با `shared_preferences` | `services/storage_service.dart` |
| تست واحد با `test` و تست ویجت با `testWidgets` | `test/` |

## اجرا

پیش‌نیاز: نصب Flutter SDK (این پروژه با Flutter 3.50.4 ساخته و آزموده شده است).

```bash
flutter pub get      # دریافت وابستگی‌ها (http، shared_preferences، flutter_localizations)
flutter run          # اجرا روی دستگاه یا شبیه‌ساز اندروید متصل
```

## تست و تحلیل کد

```bash
flutter analyze      # تحلیل استاتیک؛ باید «No issues found!» بدهد
flutter test         # اجرای ۳۱ تست (۱۹ تست واحد و ۱۲ تست ویجت)
```

در تست‌ها به جای سرور واقعی از `FakeWeatherService` و `FakeGeocodingService`
استفاده می‌شود. این کلاس‌ها از سرویس واقعی ارث برده و فقط متد دریافت داده را جایگزین
می‌کنند، برای همین صفحه‌ها بدون هیچ تغییری با آن‌ها کار می‌کنند. حافظه‌ی گوشی هم در تست
با `SharedPreferences.setMockInitialValues` با یک نسخه‌ی موقت جایگزین می‌شود.

## نسخه‌ی وب (برای تست در مرورگر)

```bash
flutter build web --release --no-web-resources-cdn
```

پوشه‌ی `build/web` یک سایت ثابت است و باید با یک وب‌سرور ساده باز شود (با دوبار
کلیک روی `index.html` باز نمی‌شود). مثال با پایتون:

```bash
python -m http.server 8787 --directory build/web
```

سپس در مرورگر آدرس `http://localhost:8787` را باز کنید.

## ساخت خروجی اندروید (APK)

```bash
flutter build apk --release
```

فایل خروجی: `build/app/outputs/flutter-apk/app-release.apk`

این فایل روی گوشی‌های اندروید (نسخه‌ی ۷ / API 24 به بالا) قابل نصب است و حجمش حدود
۴۹ مگابایت است (موتور Flutter و کد برنامه برای هر سه معماری پردازنده داخلش هست).

## نکته‌های مهم

- **مجوز اینترنت:** در `android/app/src/main/AndroidManifest.xml` مجوز
  `android.permission.INTERNET` اعلام شده است. بدون آن، نسخه‌ی release هیچ درخواستی به
  سرور نمی‌فرستد (در حالت debug این مجوز به‌صورت خودکار هست، برای همین گاهی فراموش می‌شود).
- **حافظه‌ی Gradle:** در `android/gradle.properties` حداکثر حافظه‌ی Gradle از مقدار پیش‌فرض
  قالب Flutter (`-Xmx8G`) به ۲ گیگابایت کم شده تا ساخت APK روی کامپیوترهای ۱۶ گیگابایتی
  به کمبود حافظه نخورد. این تنظیم فقط به نحوه‌ی ساخت مربوط است و روی خروجی APK اثری ندارد.
- **ورودی جستجو:** API جستجوی اوپن‌متئو نام شهر را با حروف لاتین می‌فهمد (مثلاً `Paris`)،
  ولی جواب را با نام فارسی برمی‌گرداند («پاریس — فرانسه»).
- **چرا `IndexedStack`:** هر سه تب همیشه ساخته می‌شوند و فقط یکی نمایش داده می‌شود. برای
  همین وقتی به تب «آب و هوا» برمی‌گردیم، صفحه از نو لود نمی‌شود.
- **وضعیت مشترک:** شهرها و تنظیمات در ریشه‌ی برنامه (`WeatherApp`) نگه‌داری می‌شوند و با
  توابع callback (مثل `onAddCity` و `onSettingsChanged`) از تب‌ها تغییر می‌کنند.
- **زمان‌ها به وقت محلی شهر هستند:** API زمان‌ها را به وقت محلی همان شهر برمی‌گرداند.
  برای اینکه شروع پیش‌بینی ساعتی با ساعت گوشی اشتباه نشود، «ساعت فعلی» هم از خود پاسخ
  API خوانده می‌شود (`Weather.upcomingHours`).
- **کد وضعیت هوا:** Open-Meteo به جای متن، عدد (کد WMO) برمی‌گرداند. جدول تبدیل این
  کدها به متن فارسی و آیکون در `models/weather_condition.dart` است.
- **دماهای منفی:** در متن راست‌به‌چپ، عدد منفی به شکل «3°-» نوشته می‌شود. تابع
  `formatTemperature` در `utils/format.dart` جهت عدد را چپ‌به‌راست می‌کند تا همیشه «-3°»
  دیده شود.
- **import مربوط به Material:** در Flutter 3.47 به بعد ویجت‌های Material به پکیج
  `material_ui` منتقل شده‌اند و `package:flutter/material.dart` با پیام «deprecated»
  علامت خورده است؛ ولی همچنان کامل پشتیبانی می‌شود و روی نسخه‌های قدیمی‌تر Flutter هم
  کار می‌کند. در این پروژه همان import کلاسیک استفاده شده و فقط این پیام در
  `analysis_options.yaml` نادیده گرفته شده است.
