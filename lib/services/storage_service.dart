import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/city_suggestion.dart';

class StorageService {
  static const String _keyLastCity = 'last_searched_city';
  static const String _keyLastLocation = 'last_searched_location';
  static const String _keySearchHistory = 'search_history';
  static const String _keyFavoriteCities = 'favorite_cities';
  static const String _keyWaqiToken = 'waqi_token';
  static const String _keyDarkMode = 'dark_mode';

  static const List<String> defaultCities = [
    'Makassar',
    'Jakarta',
    'Surabaya',
    'Bandung',
  ];

  // Mendapatkan kota terakhir yang dicari
  static Future<String> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyLastCity)?.trim();
    return (saved != null && saved.isNotEmpty) ? saved : 'Makassar';
  }

  // Mendapatkan koordinat lokasi terakhir (jika pengguna memilih dari saran kota)
  static Future<CitySuggestion?> getLastLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastLocation);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CitySuggestion.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  // Menyimpan kota terakhir yang dicari secara manual
  static Future<void> saveLastCity(String city) async {
    final cleaned = city.trim();
    if (cleaned.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCity, cleaned);

    // Hapus koordinat tersimpan bila kotanya sudah berbeda
    final prevLoc = await getLastLocation();
    if (prevLoc != null &&
        prevLoc.name.toLowerCase() != cleaned.toLowerCase() &&
        prevLoc.displayName.toLowerCase() != cleaned.toLowerCase()) {
      await prefs.remove(_keyLastLocation);
    }

    await addToSearchHistory(cleaned);
  }

  // Menyimpan objek lokasi lengkap (beserta koordinat) dari hasil autocomplete
  static Future<void> saveLastLocation(CitySuggestion location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCity, location.displayName);
    await prefs.setString(_keyLastLocation, jsonEncode(location.toJson()));
    await addToSearchHistory(location.displayName);
  }

  // Mengambil daftar riwayat pencarian.
  // Hanya memakai defaultCities saat aplikasi pertama kali dijalankan (null),
  // sehingga jika user menghapus semua riwayat ([]), riwayat benar-benar kosong.
  static Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_keySearchHistory);
    if (history == null) {
      return List<String>.from(defaultCities);
    }
    return List<String>.from(history);
  }

  // Menambahkan kota ke riwayat pencarian (maksimal 8 kota terakhir, unik)
  static Future<void> addToSearchHistory(String city) async {
    final cleaned = city.trim();
    if (cleaned.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    List<String> history = List<String>.from(
      prefs.getStringList(_keySearchHistory) ?? defaultCities,
    );

    // Hapus duplikat (termasuk pencocokan nama dasar kota) agar pindah ke paling atas
    history.removeWhere((item) => _isSameCity(item, cleaned));
    history.insert(0, cleaned);

    if (history.length > 8) {
      history = history.sublist(0, 8);
    }

    await prefs.setStringList(_keySearchHistory, history);
  }

  // Menghapus 1 kota dari riwayat
  static Future<void> removeFromSearchHistory(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_keySearchHistory);
    final List<String> history = List<String>.from(current ?? defaultCities);
    history.removeWhere((item) => item.toLowerCase() == city.trim().toLowerCase());
    await prefs.setStringList(_keySearchHistory, history);
  }

  // Menghapus seluruh riwayat pencarian secara permanen (menyimpan list kosong)
  static Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySearchHistory, const <String>[]);
  }

  // Mengambil daftar kota favorit (chips akses cepat)
  static Future<List<String>> getFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_keyFavoriteCities);
    if (favorites == null) {
      return List<String>.from(defaultCities);
    }
    return List<String>.from(favorites);
  }

  // Menambah / menghapus kota dari daftar favorit; mengembalikan status favorit terbaru
  static Future<bool> toggleFavoriteCity(String city) async {
    final cleaned = city.trim();
    if (cleaned.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    final favorites = List<String>.from(
      prefs.getStringList(_keyFavoriteCities) ?? defaultCities,
    );

    final existingIdx = favorites.indexWhere((item) => _isSameCity(item, cleaned));
    bool isNowFavorite;
    if (existingIdx >= 0) {
      favorites.removeAt(existingIdx);
      isNowFavorite = false;
    } else {
      favorites.insert(0, cleaned);
      isNowFavorite = true;
    }

    await prefs.setStringList(_keyFavoriteCities, favorites);
    return isNowFavorite;
  }

  static bool isCityInList(List<String> list, String city) {
    return list.any((item) => _isSameCity(item, city));
  }

  static bool _isSameCity(String a, String b) {
    final normA = a.trim().toLowerCase();
    final normB = b.trim().toLowerCase();
    if (normA == normB) return true;
    final baseA = normA.split(',').first.trim();
    final baseB = normB.split(',').first.trim();
    return baseA.isNotEmpty && baseA == baseB;
  }

  // Menyimpan custom WAQI Token (jika user punya token pribadi)
  static Future<String?> getCustomToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyWaqiToken);
  }

  static Future<void> saveCustomToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      await prefs.remove(_keyWaqiToken);
    } else {
      await prefs.setString(_keyWaqiToken, trimmed);
    }
  }

  // Menyimpan preferensi Dark Mode
  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDark);
  }
}
