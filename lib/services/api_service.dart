import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/air_quality.dart';
import '../models/city_suggestion.dart';
import 'storage_service.dart';

class ApiService {
  // Token default WAQI (bisa diisi token pribadi melalui menu Pengaturan aplikasi)
  static const String defaultWaqiToken = 'demo';

  static const Duration _timeout = Duration(seconds: 10);

  /// HTTP client yang dapat diganti saat pengujian unit / widget test.
  static http.Client? customHttpClient;

  static Future<http.Response> _get(Uri url) {
    final client = customHttpClient;
    if (client != null) {
      return client.get(url).timeout(_timeout);
    }
    return http.get(url).timeout(_timeout);
  }

  /// Mengambil token WAQI pribadi jika ada. Mengembalikan null jika masih 'demo'.
  /// Catatan: token 'demo' dari WAQI selalu mengembalikan data Shanghai untuk kota apa pun,
  /// sehingga WAQI hanya dipakai apabila pengguna memasukkan token pribadi.
  static Future<String?> _getRealToken() async {
    final customToken = await StorageService.getCustomToken();
    if (customToken == null ||
        customToken.isEmpty ||
        customToken == defaultWaqiToken) {
      return null;
    }
    return customToken;
  }

  // ---------------------------------------------------------------------------
  // AUTOCOMPLETE: Saran kota saat user mengetik (mendukung format "Kota, Negara")
  // ---------------------------------------------------------------------------
  static Future<List<CitySuggestion>> searchCities(String query) async {
    final raw = query.trim();
    if (raw.length < 2) return [];

    // Jika input mengandung koma (misal "Makassar, Indonesia"), pisahkan nama kota
    // dan filter wilayah agar Open-Meteo Geocoding tetap menemukan hasil akurat.
    String cityPart = raw;
    String? regionHint;
    if (raw.contains(',')) {
      final parts = raw.split(',');
      cityPart = parts.first.trim();
      regionHint = parts.sublist(1).join(' ').trim().toLowerCase();
      if (cityPart.length < 2) return [];
    }

    final url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=${Uri.encodeComponent(cityPart)}&count=8&language=id&format=json',
    );
    final res = await _get(url);

    if (res.statusCode != 200) return [];

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return [];

    final list = results
        .map((e) => CitySuggestion.fromJson(e as Map<String, dynamic>))
        .toList();

    if (regionHint != null && regionHint.isNotEmpty) {
      list.sort((a, b) {
        final aMatch = _matchesRegion(a, regionHint!) ? 0 : 1;
        final bMatch = _matchesRegion(b, regionHint) ? 0 : 1;
        return aMatch.compareTo(bMatch);
      });
    }

    return list.take(6).toList();
  }

  static bool _matchesRegion(CitySuggestion s, String hint) {
    final country = s.country?.toLowerCase() ?? '';
    final admin = s.admin1?.toLowerCase() ?? '';
    return country.contains(hint) || admin.contains(hint);
  }

  // ---------------------------------------------------------------------------
  // AQI berdasarkan NAMA KOTA (dipakai saat user menekan Enter / chip kota)
  // ---------------------------------------------------------------------------
  static Future<AirQuality> fetchAirQuality(String city) async {
    final cleanCity = city.trim();
    if (cleanCity.isEmpty) {
      throw Exception('Nama kota tidak boleh kosong.');
    }

    final baseCityName = cleanCity.split(',').first.trim();

    try {
      // 1. Coba WAQI REST API (jika user memasang token pribadi)
      final token = await _getRealToken();
      if (token != null) {
        final waqiResult = await _tryWaqi(
          'https://api.waqi.info/feed/${Uri.encodeComponent(baseCityName)}/?token=$token',
          cleanCity,
        );
        if (waqiResult != null) {
          return await _enrichWaqiWithForecastIfPossible(waqiResult);
        }
      }

      // 2. Open-Meteo: cari koordinat kota lalu ambil data AQI + cuaca + prakiraan
      final suggestions = await searchCities(cleanCity);
      if (suggestions.isEmpty) {
        throw _AppApiException(
          'Kota "$cleanCity" tidak ditemukan. Periksa kembali ejaan nama kota.',
        );
      }
      final loc = suggestions.first;
      return await _fetchOpenMeteoByCoords(
        loc.latitude,
        loc.longitude,
        loc.displayName,
      );
    } on _AppApiException {
      rethrow;
    } on TimeoutException {
      throw Exception(
        'Waktu koneksi ke server habis (timeout). Periksa koneksi internet Anda lalu coba lagi.',
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke internet. Pastikan Wi-Fi atau data seluler aktif.',
      );
    } on http.ClientException {
      throw Exception(
        'Gagal menghubungi server kualitas udara. Periksa koneksi jaringan Anda.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // AQI berdasarkan KOORDINAT (dipakai saat user memilih saran autocomplete)
  // ---------------------------------------------------------------------------
  static Future<AirQuality> fetchAirQualityByLocation(
    CitySuggestion loc,
  ) async {
    try {
      final token = await _getRealToken();
      if (token != null) {
        final waqiResult = await _tryWaqi(
          'https://api.waqi.info/feed/geo:${loc.latitude};${loc.longitude}/?token=$token',
          loc.displayName,
        );
        if (waqiResult != null) {
          return await _enrichWaqiWithForecastIfPossible(
            waqiResult,
            fallbackLat: loc.latitude,
            fallbackLon: loc.longitude,
          );
        }
      }
      return await _fetchOpenMeteoByCoords(
        loc.latitude,
        loc.longitude,
        loc.displayName,
      );
    } on _AppApiException {
      rethrow;
    } on TimeoutException {
      throw Exception(
        'Waktu koneksi ke server habis (timeout). Periksa koneksi internet Anda lalu coba lagi.',
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke internet. Pastikan Wi-Fi atau data seluler aktif.',
      );
    } on http.ClientException {
      throw Exception(
        'Gagal menghubungi server kualitas udara. Periksa koneksi jaringan Anda.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Helper WAQI & Open-Meteo
  // ---------------------------------------------------------------------------
  static Future<AirQuality?> _tryWaqi(String url, String fallbackName) async {
    try {
      final response = await _get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> json =
            jsonDecode(response.body) as Map<String, dynamic>;
        if (json['status'] == 'ok' && json['data'] is Map<String, dynamic>) {
          return AirQuality.tryFromWaqiJson(
            json['data'] as Map<String, dynamic>,
            fallbackName,
          );
        }
      }
    } catch (_) {
      // Jika WAQI timeout / gagal, otomatis lanjut ke Open-Meteo
    }
    return null;
  }

  /// Melengkapi hasil WAQI dengan prakiraan per jam dari Open-Meteo bila koordinat tersedia.
  static Future<AirQuality> _enrichWaqiWithForecastIfPossible(
    AirQuality base, {
    double? fallbackLat,
    double? fallbackLon,
  }) async {
    final lat = base.latitude ?? fallbackLat;
    final lon = base.longitude ?? fallbackLon;
    if (lat == null || lon == null) return base;

    try {
      final forecastUrl = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=$lat&longitude=$lon&hourly=us_aqi&timezone=auto&forecast_days=2',
      );
      final res = await _get(forecastUrl);
      if (res.statusCode != 200) return base;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final hourly = _parseHourlyForecast(
        json['hourly'] as Map<String, dynamic>?,
        null,
      );
      if (hourly.isEmpty) return base;

      return AirQuality(
        cityName: base.cityName,
        aqi: base.aqi,
        dominantPollutant: base.dominantPollutant,
        pm25: base.pm25,
        pm10: base.pm10,
        o3: base.o3,
        no2: base.no2,
        so2: base.so2,
        co: base.co,
        temperature: base.temperature,
        humidity: base.humidity,
        wind: base.wind,
        timeString: base.timeString,
        source: base.source,
        isConcentrationUnit: base.isConcentrationUnit,
        latitude: lat,
        longitude: lon,
        hourlyForecast: hourly,
      );
    } catch (_) {
      return base;
    }
  }

  static Future<AirQuality> _fetchOpenMeteoByCoords(
    double lat,
    double lon,
    String cityName,
  ) async {
    final aqiUrl = Uri.parse(
      'https://air-quality-api.open-meteo.com/v1/air-quality'
      '?latitude=$lat&longitude=$lon'
      '&current=us_aqi,pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide,ozone'
      '&hourly=us_aqi&timezone=auto&forecast_days=2',
    );

    final weatherUrl = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,wind_speed_10m'
      '&timezone=auto',
    );

    // Jalankan request AQI dan Cuaca secara paralel; kegagalan cuaca tidak menggagalkan AQI
    final results = await Future.wait<http.Response?>([
      _get(aqiUrl),
      _get(weatherUrl).then<http.Response?>((r) => r).catchError((_) => null),
    ]);

    final aqiRes = results[0]!;
    final weatherRes = results[1];

    if (aqiRes.statusCode != 200) {
      throw _AppApiException(
        'Gagal mengambil data kualitas udara (HTTP ${aqiRes.statusCode}).',
      );
    }

    final aqiJson = jsonDecode(aqiRes.body) as Map<String, dynamic>;
    final current = aqiJson['current'] as Map<String, dynamic>?;

    if (current == null) {
      throw const _AppApiException(
        'Data kualitas udara tidak tersedia untuk wilayah ini saat ini.',
      );
    }

    double? toDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString());
    }

    final pm25 = toDouble(current['pm2_5']);
    final pm10 = toDouble(current['pm10']);
    final co = toDouble(current['carbon_monoxide']);
    final no2 = toDouble(current['nitrogen_dioxide']);
    final so2 = toDouble(current['sulphur_dioxide']);
    final o3 = toDouble(current['ozone']);

    final int usAqi = (current['us_aqi'] is num)
        ? (current['us_aqi'] as num).round()
        : _estimateUsAqiFromPm25(pm25);

    // Ekstrak data cuaca pendukung bila tersedia
    double? temp;
    double? humidity;
    double? wind;
    if (weatherRes != null && weatherRes.statusCode == 200) {
      try {
        final wJson = jsonDecode(weatherRes.body) as Map<String, dynamic>;
        final wCurrent = wJson['current'] as Map<String, dynamic>?;
        if (wCurrent != null) {
          temp = toDouble(wCurrent['temperature_2m']);
          humidity = toDouble(wCurrent['relative_humidity_2m']);
          wind = toDouble(wCurrent['wind_speed_10m']);
        }
      } catch (_) {
        // Abaikan jika gagal mem-parse cuaca tambahan
      }
    }

    final rawTime = current['time']?.toString();
    final hourly = _parseHourlyForecast(
      aqiJson['hourly'] as Map<String, dynamic>?,
      rawTime,
    );

    return AirQuality(
      cityName: cityName,
      aqi: usAqi,
      dominantPollutant: AirQuality.computeDominantPollutant(
        pm25: pm25,
        pm10: pm10,
        o3: o3,
        no2: no2,
        so2: so2,
        co: co,
      ),
      pm25: pm25,
      pm10: pm10,
      co: co,
      no2: no2,
      so2: so2,
      o3: o3,
      temperature: temp,
      humidity: humidity,
      wind: wind,
      timeString: AirQuality.formatTimestamp(rawTime),
      source: 'Open-Meteo',
      isConcentrationUnit: true,
      latitude: lat,
      longitude: lon,
      hourlyForecast: hourly,
    );
  }

  /// Mengambil hingga 9 titik prakiraan (per 3 jam untuk 24 jam ke depan) mulai dari jam saat ini.
  static List<HourlyAqiPoint> _parseHourlyForecast(
    Map<String, dynamic>? hourly,
    String? currentTimeIso,
  ) {
    if (hourly == null) return const [];
    final times = hourly['time'] as List<dynamic>?;
    final values = hourly['us_aqi'] as List<dynamic>?;
    if (times == null || values == null || times.isEmpty || values.isEmpty) {
      return const [];
    }

    final len = times.length < values.length ? times.length : values.length;
    int startIdx = 0;

    if (currentTimeIso != null && currentTimeIso.length >= 13) {
      final hourPrefix = currentTimeIso.substring(0, 13); // "YYYY-MM-DDTHH"
      for (int i = 0; i < len; i++) {
        final t = times[i]?.toString() ?? '';
        if (t.startsWith(hourPrefix)) {
          startIdx = i;
          break;
        }
      }
    } else {
      final nowHour = DateTime.now().hour.toString().padLeft(2, '0');
      for (int i = 0; i < len; i++) {
        final t = times[i]?.toString() ?? '';
        if (t.contains('T$nowHour:')) {
          startIdx = i;
          break;
        }
      }
    }

    final List<HourlyAqiPoint> points = [];
    for (int i = startIdx; i < len && points.length < 9; i += 3) {
      final rawAqi = values[i];
      if (rawAqi is! num) continue;
      final rawTime = times[i]?.toString() ?? '';
      final hhmm = rawTime.contains('T')
          ? rawTime.split('T').last.substring(0, 5)
          : rawTime;
      points.add(
        HourlyAqiPoint(
          hourLabel: i == startIdx ? 'Sekarang' : hhmm,
          aqi: rawAqi.round(),
          isNow: i == startIdx,
        ),
      );
    }

    return points;
  }

  static int _estimateUsAqiFromPm25(double? pm25) {
    if (pm25 == null || pm25 < 0) return 50;
    if (pm25 <= 12.0) return ((50 / 12.0) * pm25).round();
    if (pm25 <= 35.4) {
      return (((100 - 51) / (35.4 - 12.1)) * (pm25 - 12.1) + 51).round();
    }
    if (pm25 <= 55.4) {
      return (((150 - 101) / (55.4 - 35.5)) * (pm25 - 35.5) + 101).round();
    }
    if (pm25 <= 150.4) {
      return (((200 - 151) / (150.4 - 55.5)) * (pm25 - 55.5) + 151).round();
    }
    return 201;
  }
}

class _AppApiException implements Exception {
  final String message;
  const _AppApiException(this.message);

  @override
  String toString() => message;
}
