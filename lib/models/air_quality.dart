import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Titik data prakiraan AQI per jam.
class HourlyAqiPoint {
  final String hourLabel;
  final int aqi;
  final bool isNow;

  const HourlyAqiPoint({
    required this.hourLabel,
    required this.aqi,
    this.isNow = false,
  });
}

/// Model utama data kualitas udara (US EPA AQI), polutan, cuaca, dan prakiraan.
class AirQuality {
  final String cityName;
  final int aqi;
  final String dominantPollutant;
  final double? pm25;
  final double? pm10;
  final double? o3;
  final double? no2;
  final double? so2;
  final double? co;
  final double? temperature;
  final double? humidity;
  final double? wind;
  final String timeString;
  final String source;
  final bool isConcentrationUnit;
  final double? latitude;
  final double? longitude;
  final List<HourlyAqiPoint> hourlyForecast;

  const AirQuality({
    required this.cityName,
    required this.aqi,
    required this.dominantPollutant,
    this.pm25,
    this.pm10,
    this.o3,
    this.no2,
    this.so2,
    this.co,
    this.temperature,
    this.humidity,
    this.wind,
    required this.timeString,
    this.source = 'Open-Meteo',
    this.isConcentrationUnit = true,
    this.latitude,
    this.longitude,
    this.hourlyForecast = const [],
  });

  /// Mengembalikan null jika stasiun WAQI tidak memiliki nilai AQI valid (misal "-").
  static AirQuality? tryFromWaqiJson(
    Map<String, dynamic> data,
    String fallbackCity,
  ) {
    final rawAqi = data['aqi'];
    final int? parsedAqi =
        (rawAqi is int) ? rawAqi : int.tryParse(rawAqi?.toString() ?? '');
    if (parsedAqi == null || parsedAqi < 0) {
      return null;
    }
    return AirQuality.fromWaqiJson(data, fallbackCity);
  }

  factory AirQuality.fromWaqiJson(
    Map<String, dynamic> data,
    String fallbackCity,
  ) {
    final cityData = data['city'] as Map<String, dynamic>?;
    final rawCityName = cityData?['name']?.toString().trim();
    final String city =
        (rawCityName != null && rawCityName.isNotEmpty) ? rawCityName : fallbackCity;

    double? lat;
    double? lon;
    final geo = cityData?['geo'];
    if (geo is List && geo.length >= 2) {
      lat = (geo[0] is num)
          ? (geo[0] as num).toDouble()
          : double.tryParse(geo[0].toString());
      lon = (geo[1] is num)
          ? (geo[1] as num).toDouble()
          : double.tryParse(geo[1].toString());
    }

    final int aqiVal = (data['aqi'] is int)
        ? data['aqi'] as int
        : int.tryParse(data['aqi']?.toString() ?? '0') ?? 0;

    final iaqi = data['iaqi'] as Map<String, dynamic>? ?? {};

    double? parseVal(dynamic field) {
      if (field == null) return null;
      if (field is Map && field['v'] != null) {
        return (field['v'] is num)
            ? (field['v'] as num).toDouble()
            : double.tryParse(field['v'].toString());
      }
      if (field is num) return field.toDouble();
      return double.tryParse(field.toString());
    }

    final timeData = data['time'] as Map<String, dynamic>?;
    final rawTime = timeData?['s']?.toString();
    final timeStr = formatTimestamp(rawTime);

    final pm25 = parseVal(iaqi['pm25']);
    final pm10 = parseVal(iaqi['pm10']);
    final o3 = parseVal(iaqi['o3']);
    final no2 = parseVal(iaqi['no2']);
    final so2 = parseVal(iaqi['so2']);
    final co = parseVal(iaqi['co']);

    final rawDom = data['dominentpol']?.toString();
    final dominant = (rawDom != null && rawDom.trim().isNotEmpty)
        ? formatPollutantName(rawDom)
        : computeDominantPollutant(
            pm25: pm25,
            pm10: pm10,
            o3: o3,
            no2: no2,
            so2: so2,
            co: co,
            isSubIndex: true,
          );

    return AirQuality(
      cityName: city,
      aqi: aqiVal,
      dominantPollutant: dominant,
      pm25: pm25,
      pm10: pm10,
      o3: o3,
      no2: no2,
      so2: so2,
      co: co,
      temperature: parseVal(iaqi['t']),
      humidity: parseVal(iaqi['h']),
      wind: parseVal(iaqi['w']),
      timeString: timeStr,
      source: 'WAQI',
      isConcentrationUnit: false,
      latitude: lat,
      longitude: lon,
    );
  }

  /// Memformat timestamp ISO / string API menjadi mudah dibaca (misal: "28 Nov 2026, 20:00").
  static String formatTimestamp(String? raw) {
    if (raw != null && raw.trim().isNotEmpty) {
      final normalized = raw.trim().replaceFirst(' ', 'T');
      final parsed = DateTime.tryParse(normalized);
      if (parsed != null) {
        return DateFormat('dd MMM yyyy, HH:mm').format(parsed);
      }
      return raw.trim();
    }
    return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now().toLocal());
  }

  static String formatPollutantName(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'pm25':
      case 'pm2_5':
        return 'PM2.5';
      case 'pm10':
        return 'PM10';
      case 'o3':
      case 'ozone':
        return 'O₃';
      case 'no2':
      case 'nitrogen_dioxide':
        return 'NO₂';
      case 'so2':
      case 'sulphur_dioxide':
        return 'SO₂';
      case 'co':
      case 'carbon_monoxide':
        return 'CO';
      default:
        return (raw != null && raw.trim().isNotEmpty)
            ? raw.toUpperCase()
            : 'PM2.5';
    }
  }

  /// Menentukan polutan dominan berdasarkan rasio terhadap ambang moderat EPA/WHO.
  static String computeDominantPollutant({
    double? pm25,
    double? pm10,
    double? o3,
    double? no2,
    double? so2,
    double? co,
    bool isSubIndex = false,
  }) {
    final scores = <String, double>{
      if (pm25 != null) 'PM2.5': isSubIndex ? pm25 : pm25 / 35.4,
      if (pm10 != null) 'PM10': isSubIndex ? pm10 : pm10 / 154.0,
      if (o3 != null) 'O₃': isSubIndex ? o3 : o3 / 140.0,
      if (no2 != null) 'NO₂': isSubIndex ? no2 : no2 / 100.0,
      if (so2 != null) 'SO₂': isSubIndex ? so2 : so2 / 196.0,
      if (co != null) 'CO': isSubIndex ? co : co / 10000.0,
    };

    if (scores.isEmpty) return 'PM2.5';
    String bestKey = 'PM2.5';
    double bestScore = -1;
    scores.forEach((key, val) {
      if (val > bestScore) {
        bestScore = val;
        bestKey = key;
      }
    });
    return bestKey;
  }

  // Klasifikasi berdasarkan standar US EPA AQI
  static String statusForAqi(int aqi) {
    if (aqi <= 50) return 'Baik (Good)';
    if (aqi <= 100) return 'Sedang (Moderate)';
    if (aqi <= 150) return 'Tidak Sehat bagi Sensitif';
    if (aqi <= 200) return 'Tidak Sehat (Unhealthy)';
    if (aqi <= 300) return 'Sangat Tidak Sehat';
    return 'Berbahaya (Hazardous)';
  }

  static String shortStatusForAqi(int aqi) {
    if (aqi <= 50) return 'Baik';
    if (aqi <= 100) return 'Sedang';
    if (aqi <= 150) return 'Sensitif';
    if (aqi <= 200) return 'Tidak Sehat';
    if (aqi <= 300) return 'Sgt. Buruk';
    return 'Berbahaya';
  }

  /// Warna utama yang memiliki kontras tinggi & selaras dengan 6 level US AQI.
  static Color colorForAqi(int aqi) {
    if (aqi <= 50) return const Color(0xFF059669); // Hijau Zamrud
    if (aqi <= 100) return const Color(0xFFB45309); // Amber Tua (kontras WCAG AA)
    if (aqi <= 150) return const Color(0xFFC2410C); // Oranye Tua
    if (aqi <= 200) return const Color(0xFFDC2626); // Merah
    if (aqi <= 300) return const Color(0xFF7C3AED); // Ungu
    return const Color(0xFF881337); // Marun Gelap
  }

  /// Pasangan warna gradasi untuk kartu utama AQI agar teks putih selalu tajam terbaca (kontras >= 4.5:1).
  static List<Color> gradientForAqi(int aqi) {
    if (aqi <= 50) {
      return const [Color(0xFF065F46), Color(0xFF0D9488)];
    } else if (aqi <= 100) {
      return const [Color(0xFF92400E), Color(0xFFB45309)];
    } else if (aqi <= 150) {
      return const [Color(0xFF9A3412), Color(0xFFEA580C)];
    } else if (aqi <= 200) {
      return const [Color(0xFF991B1B), Color(0xFFDC2626)];
    } else if (aqi <= 300) {
      return const [Color(0xFF4C1D95), Color(0xFF7C3AED)];
    } else {
      return const [Color(0xFF4C0519), Color(0xFF881337)];
    }
  }

  String get status => statusForAqi(aqi);

  Color get color => colorForAqi(aqi);

  List<Color> get gradientColors => gradientForAqi(aqi);

  Color get textColor => Colors.white;

  String get unitLabel => isConcentrationUnit ? 'µg/m³' : 'IAQI';

  String get recommendation {
    if (aqi <= 50) {
      return 'Kualitas udara sangat bersih dan segar. Waktu yang ideal untuk berolahraga, jalan santai, serta membuka ventilasi rumah.';
    } else if (aqi <= 100) {
      return 'Kualitas udara secara umum dapat diterima. Individu yang sangat sensitif terhadap polusi disarankan membatasi aktivitas fisik berat yang berkepanjangan di luar ruangan.';
    } else if (aqi <= 150) {
      return 'Kelompok rentan (penderita asma, anak-anak, dan lansia) berisiko mengalami iritasi pernapasan. Gunakan masker saat di luar dan kurangi durasi aktivitas berat.';
    } else if (aqi <= 200) {
      return 'Setiap orang dapat mulai mengalami dampak kesehatan. Gunakan masker respirator (KN95/N95) di luar ruangan, tutup jendela, dan nyalakan pembersih udara bila ada.';
    } else if (aqi <= 300) {
      return 'Peringatan kesehatan serius! Hindari seluruh aktivitas fisik di luar ruangan dan pastikan udara dalam ruangan tetap tersaring dengan baik.';
    } else {
      return 'Kondisi darurat berbahaya! Tetap berada di dalam ruangan, tutup rapat seluruh pintu dan jendela, serta hindari paparan udara luar.';
    }
  }

  IconData get icon {
    if (aqi <= 50) return Icons.sentiment_very_satisfied_rounded;
    if (aqi <= 100) return Icons.sentiment_satisfied_rounded;
    if (aqi <= 150) return Icons.sentiment_neutral_rounded;
    if (aqi <= 200) return Icons.sentiment_dissatisfied_rounded;
    if (aqi <= 300) return Icons.sentiment_very_dissatisfied_rounded;
    return Icons.warning_amber_rounded;
  }
}
