import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/settings.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/services/storage_service.dart';
import 'package:weather_app/utils/format.dart';
import 'package:weather_app/widgets/city_tile.dart';
import 'package:weather_app/widgets/current_weather_card.dart';

import 'fake_geocoding_service.dart';
import 'fake_weather_service.dart';
import 'sample_search_results.dart';
import 'sample_weather_data.dart';

void main() {
  // حافظه‌ی گوشی در تست با یک نسخه‌ی موقت و خالی جایگزین می‌شود.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // صفحه را به اندازه‌ی یک گوشی موبایل می‌چینیم تا چیدمان در عرض واقعی آزموده شود.
  void setUpPhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  /// برنامه را با سرویس‌های فیک بالا می‌آورد و منتظر می‌ماند تا داده برسد.
  Future<FakeWeatherService> pumpApp(
    WidgetTester tester, {
    FakeGeocodingService? geocoding,
  }) async {
    final service = FakeWeatherService()..weather = sampleWeather();
    await tester.pumpWidget(
      WeatherApp(
        service: service,
        geocodingService: geocoding ?? FakeGeocodingService(),
      ),
    );
    await tester.pumpAndSettle();
    return service;
  }

  /// یکی از دکمه‌های نوار پایین را می‌زند.
  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('تا رسیدن پاسخ سرور، نشانگر بارگذاری دیده می‌شود', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    final response = Completer<Weather>();
    final service = FakeWeatherService()
      ..weather = sampleWeather()
      ..pending = response.future;

    await tester.pumpWidget(WeatherApp(service: service));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(sampleWeather());
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(CurrentWeatherCard), findsOneWidget);
  });

  testWidgets('بعد از دریافت پاسخ، وضعیت هوا و پیش‌بینی‌ها نمایش داده می‌شود', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    await pumpApp(tester);

    // کارت وضعیت فعلی
    expect(
      find.text('احساس‌شده ${formatTemperature(4.3, TemperatureUnit.celsius)}'),
      findsOneWidget,
    );
    expect(find.text('نیمه‌ابری'), findsOneWidget);
    expect(find.text('53٪'), findsOneWidget);

    // پیش‌بینی ساعتی از ساعت فعلی شروع می‌شود
    expect(find.text('اکنون'), findsOneWidget);

    // پیش‌بینی روزانه
    expect(find.text('امروز'), findsOneWidget);
    expect(find.text('فردا'), findsOneWidget);
  });

  testWidgets('با انتخاب شهر از منوی بالا، آب‌وهوای همان شهر گرفته می‌شود', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    final service = await pumpApp(tester);

    // باز کردن فهرست شهرها و انتخاب شیراز
    await tester.tap(find.byIcon(Icons.arrow_drop_down));
    await tester.pumpAndSettle();
    await tester.tap(find.text('شیراز'));
    await tester.pumpAndSettle();

    expect(service.requestedCities.map((city) => city.name), [
      'تهران',
      'شیراز',
    ]);
    // یک بار در نوار بالا و یک بار در کارت وضعیت فعلی
    expect(find.text('شیراز'), findsNWidgets(2));
  });

  testWidgets('وقتی دریافت هوا شکست بخورد، دکمه «تلاش دوباره» می‌آید', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    final service = FakeWeatherService()..error = Exception('اینترنت نیست');

    await tester.pumpWidget(WeatherApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('دریافت اطلاعات هوا ممکن نشد'), findsOneWidget);
    expect(find.text('تلاش دوباره'), findsOneWidget);

    // این بار سرور جواب می‌دهد؛ کاربر دکمه را می‌زند
    service
      ..error = null
      ..weather = sampleWeather();
    await tester.tap(find.text('تلاش دوباره'));
    await tester.pumpAndSettle();

    expect(find.text('تلاش دوباره'), findsNothing);
    expect(find.byType(CurrentWeatherCard), findsOneWidget);
    expect(service.requestedCities.length, 2);
  });

  testWidgets(
    'با سرویس واقعی و بدون اینترنت، به‌جای خطا حالت تلاش دوباره می‌آید',
    (tester) async {
      setUpPhoneScreen(tester);

      // در تست، درخواست‌های شبکه به‌جای اینترنت واقعی پاسخ خطا می‌گیرند.
      await tester.pumpWidget(const WeatherApp());
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('تلاش دوباره'), findsOneWidget);
    },
  );

  testWidgets('نوار پایین بین سه صفحه جابه‌جا می‌شود', (tester) async {
    setUpPhoneScreen(tester);
    await pumpApp(tester);

    // در ابتدا تب «آب و هوا» باز است
    expect(find.byType(CurrentWeatherCard), findsOneWidget);

    await openTab(tester, 'شهرها');
    expect(find.text('افزودن شهر'), findsOneWidget);
    expect(find.byType(CurrentWeatherCard), findsNothing);

    await openTab(tester, 'تنظیمات');
    expect(find.text('واحد دما'), findsOneWidget);
    expect(find.text('افزودن شهر'), findsNothing);

    // برگشتن به تب اول: داده از حافظه هست و صفحه دوباره لود نمی‌شود
    await openTab(tester, 'آب و هوا');
    expect(find.byType(CurrentWeatherCard), findsOneWidget);
  });

  testWidgets('در تب شهرها می‌توان شهر جدیدی را جستجو و اضافه کرد', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    final geocoding = FakeGeocodingService(results: sampleSearchResults);
    await pumpApp(tester, geocoding: geocoding);
    await openTab(tester, 'شهرها');

    await tester.enterText(find.byType(TextFormField), ' paris ');
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    // نتیجه‌های جستجو نشان داده می‌شوند
    expect(geocoding.queries, ['paris']);
    expect(find.text('نتایج جستجو'), findsOneWidget);
    expect(find.text('پاریس'), findsOneWidget);
    expect(find.text('توکیو'), findsOneWidget);

    // زدن دکمه‌ی «افزودن» کنار پاریس
    await tester.tap(
      find.widgetWithIcon(IconButton, Icons.add_circle_outline).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('پاریس به شهرهای شما اضافه شد.'), findsOneWidget);
    // کادر جستجو و نتایج پاک شده‌اند و پاریس فقط در «شهرهای من» است
    expect(find.text('نتایج جستجو'), findsNothing);
    expect(find.text('پاریس'), findsOneWidget);
    expect(find.byType(CityTile), findsNWidgets(7));
  });

  testWidgets('فرم جستجو با کادر خالی ارسال نمی‌شود', (tester) async {
    setUpPhoneScreen(tester);
    final geocoding = FakeGeocodingService(results: sampleSearchResults);
    await pumpApp(tester, geocoding: geocoding);
    await openTab(tester, 'شهرها');

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(geocoding.queries, isEmpty);
    expect(find.text('نام یک شهر را بنویسید.'), findsOneWidget);
  });

  testWidgets('با لمس یک شهر در تب شهرها، آب‌وهوایش در تب اول باز می‌شود', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    final service = await pumpApp(tester);
    await openTab(tester, 'شهرها');

    await tester.tap(find.text('شیراز'));
    await tester.pumpAndSettle();

    expect(find.byType(CurrentWeatherCard), findsOneWidget);
    expect(service.requestedCities.map((city) => city.name), [
      'تهران',
      'شیراز',
    ]);
    // یک بار در نوار بالا و یک بار در کارت وضعیت فعلی
    expect(find.text('شیراز'), findsNWidgets(2));
  });

  testWidgets('با زدن دکمه‌ی حذف، شهر از فهرست حذف می‌شود', (tester) async {
    setUpPhoneScreen(tester);
    await pumpApp(tester);
    await openTab(tester, 'شهرها');
    expect(find.byType(CityTile), findsNWidgets(6));

    final mashhadTile = find.ancestor(
      of: find.text('مشهد'),
      matching: find.byType(CityTile),
    );
    await tester.tap(
      find.descendant(
        of: mashhadTile,
        matching: find.byIcon(Icons.delete_outline),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CityTile), findsNWidgets(5));
    expect(find.text('مشهد'), findsNothing);
    expect(find.text('مشهد حذف شد.'), findsOneWidget);
  });

  testWidgets('آخرین شهر باقی‌مانده را نمی‌توان حذف کرد', (tester) async {
    setUpPhoneScreen(tester);
    // در حافظه‌ی گوشی فقط یک شهر ذخیره شده است
    SharedPreferences.setMockInitialValues({
      StorageService.citiesKey: jsonEncode([City.defaults.first.toJson()]),
    });
    await pumpApp(tester);
    await openTab(tester, 'شهرها');

    expect(find.byType(CityTile), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('دست‌کم یک شهر باید در فهرست بماند.'), findsOneWidget);
    expect(find.byType(CityTile), findsOneWidget);
  });

  testWidgets('با تغییر واحد دما، دماها به فارنهایت نمایش داده می‌شوند', (
    tester,
  ) async {
    setUpPhoneScreen(tester);
    await pumpApp(tester);

    final celsius = formatTemperature(4.3, TemperatureUnit.celsius);
    expect(find.text('احساس‌شده $celsius'), findsOneWidget);

    await openTab(tester, 'تنظیمات');
    await tester.tap(find.text('فارنهایت'));
    await tester.pumpAndSettle();

    await openTab(tester, 'آب و هوا');
    final fahrenheit = formatTemperature(4.3, TemperatureUnit.fahrenheit);
    expect(find.text('احساس‌شده $fahrenheit'), findsOneWidget);
    expect(find.text('احساس‌شده $celsius'), findsNothing);
  });
}
