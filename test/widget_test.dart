import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:air_quality_app/main.dart';
import 'package:air_quality_app/models/air_quality.dart';
import 'package:air_quality_app/models/city_suggestion.dart';
import 'package:air_quality_app/services/api_service.dart';
import 'package:air_quality_app/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    ApiService.customHttpClient = null;
  });

  group('AirQuality Model Tests', () {
    test('Klasifikasi status US EPA AQI akurat untuk seluruh rentang', () {
      expect(AirQuality.statusForAqi(35), 'Baik (Good)');
      expect(AirQuality.statusForAqi(80), 'Sedang (Moderate)');
      expect(AirQuality.statusForAqi(120), 'Tidak Sehat bagi Sensitif');
      expect(AirQuality.statusForAqi(180), 'Tidak Sehat (Unhealthy)');
      expect(AirQuality.statusForAqi(250), 'Sangat Tidak Sehat');
      expect(AirQuality.statusForAqi(340), 'Berbahaya (Hazardous)');
    });

    test('tryFromWaqiJson mengembalikan null saat nilai AQI berupa "-"', () {
      final invalidData = {
        'aqi': '-',
        'city': {'name': 'Offline Station'},
      };
      expect(AirQuality.tryFromWaqiJson(invalidData, 'Makassar'), isNull);
    });

    test(
      'tryFromWaqiJson mem-parse JSON WAQI valid beserta koordinat & cuaca',
      () {
        final validData = {
          'aqi': 42,
          'dominentpol': 'pm25',
          'city': {
            'name': 'Makassar',
            'geo': [-5.1477, 119.4327],
          },
          'iaqi': {
            'pm25': {'v': 42},
            'pm10': {'v': 20},
            't': {'v': 29.5},
            'h': {'v': 74},
          },
          'time': {'s': '2026-11-28 20:00:00'},
        };

        final parsed = AirQuality.tryFromWaqiJson(validData, 'Fallback');
        expect(parsed, isNotNull);
        expect(parsed!.cityName, 'Makassar');
        expect(parsed.aqi, 42);
        expect(parsed.dominantPollutant, 'PM2.5');
        expect(parsed.temperature, 29.5);
        expect(parsed.humidity, 74);
        expect(parsed.isConcentrationUnit, isFalse);
        expect(parsed.latitude, closeTo(-5.1477, 0.0001));
      },
    );
  });

  group('CitySuggestion & StorageService Tests', () {
    test('CitySuggestion menghasilkan subtitle, displayName, dan bendera', () {
      const suggestion = CitySuggestion(
        name: 'Makassar',
        admin1: 'Sulawesi Selatan',
        country: 'Indonesia',
        countryCode: 'ID',
        latitude: -5.1477,
        longitude: 119.4327,
      );

      expect(suggestion.subtitle, 'Sulawesi Selatan, Indonesia');
      expect(suggestion.displayName, 'Makassar, Indonesia');
      expect(suggestion.flag, '🇮🇩');
    });

    test(
      'Riwayat pencarian tetap kosong setelah clearSearchHistory dipanggil',
      () async {
        await StorageService.addToSearchHistory('Tokyo');
        var history = await StorageService.getSearchHistory();
        expect(history.first, 'Tokyo');

        await StorageService.clearSearchHistory();
        history = await StorageService.getSearchHistory();
        expect(history, isEmpty);
      },
    );

    test(
      'Toggle kota favorit menambah dan menghapus kota dengan tepat',
      () async {
        final added = await StorageService.toggleFavoriteCity('Tokyo');
        expect(added, isTrue);
        var favs = await StorageService.getFavoriteCities();
        expect(favs.contains('Tokyo'), isTrue);

        final removed = await StorageService.toggleFavoriteCity('Tokyo');
        expect(removed, isFalse);
        favs = await StorageService.getFavoriteCities();
        expect(favs.contains('Tokyo'), isFalse);
      },
    );
  });

  group('HomeScreen Widget Tests', () {
    testWidgets(
      'Menampilkan data AQI, prakiraan 24 jam, dan polutan saat sukses',
      (WidgetTester tester) async {
        ApiService.customHttpClient = MockClient((http.Request req) async {
          final host = req.url.host;
          if (host.contains('geocoding-api.open-meteo.com')) {
            return http.Response(
              jsonEncode({
                'results': [
                  {
                    'name': 'Makassar',
                    'admin1': 'Sulawesi Selatan',
                    'country': 'Indonesia',
                    'country_code': 'ID',
                    'latitude': -5.1477,
                    'longitude': 119.4327,
                  },
                ],
              }),
              200,
            );
          }
          if (host.contains('air-quality-api.open-meteo.com')) {
            return http.Response(
              jsonEncode({
                'current': {
                  'time': '2026-11-28T20:00',
                  'us_aqi': 38,
                  'pm2_5': 9.2,
                  'pm10': 18.5,
                  'ozone': 44.0,
                  'nitrogen_dioxide': 8.1,
                  'sulphur_dioxide': 2.3,
                  'carbon_monoxide': 210.0,
                },
                'hourly': {
                  'time': [
                    '2026-11-28T20:00',
                    '2026-11-28T21:00',
                    '2026-11-28T22:00',
                    '2026-11-28T23:00',
                  ],
                  'us_aqi': [38, 36, 35, 33],
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'current': {
                'temperature_2m': 28.4,
                'relative_humidity_2m': 78,
                'wind_speed_10m': 11.2,
              },
            }),
            200,
          );
        });

        await tester.pumpWidget(const AirQualityApp());
        expect(find.text('Air Quality App'), findsOneWidget);

        await tester.pumpAndSettle();

        expect(find.text('Makassar, Indonesia'), findsOneWidget);
        expect(find.text('38'), findsWidgets);
        expect(find.text('Baik (Good)'), findsOneWidget);
        expect(find.text('Prakiraan AQI 24 Jam'), findsOneWidget);
        expect(find.text('Detail Parameter Polutan'), findsOneWidget);

        // Uji filter interaktif polutan (Polutan Dominan)
        await tester.ensureVisible(find.text('Polutan Dominan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Polutan Dominan'));
        await tester.pumpAndSettle();
        expect(find.text('Dominan'), findsOneWidget);
      },
    );

    testWidgets('Menampilkan ErrorStateWidget saat kota tidak ditemukan', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'last_searched_city': 'KotaFiktifXYZ',
      });

      ApiService.customHttpClient = MockClient((_) async {
        return http.Response(jsonEncode({'results': []}), 200);
      });

      await tester.pumpWidget(const AirQualityApp());
      await tester.pumpAndSettle();

      expect(find.text('Kota Tidak Ditemukan'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
    });
  });
}
