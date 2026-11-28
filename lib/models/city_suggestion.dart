/// Model saran kota (autocomplete) dari Open-Meteo Geocoding API
/// sekaligus menyimpan koordinat lokasi yang dipilih pengguna.
class CitySuggestion {
  final String name;
  final String? admin1; // Provinsi / negara bagian
  final String? country;
  final String? countryCode;
  final double latitude;
  final double longitude;

  const CitySuggestion({
    required this.name,
    this.admin1,
    this.country,
    this.countryCode,
    required this.latitude,
    required this.longitude,
  });

  factory CitySuggestion.fromJson(Map<String, dynamic> json) {
    return CitySuggestion(
      name: json['name']?.toString() ?? '-',
      admin1: json['admin1']?.toString(),
      country: json['country']?.toString(),
      countryCode: json['country_code']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'admin1': admin1,
      'country': country,
      'country_code': countryCode,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Contoh: "Sulawesi Selatan, Indonesia"
  String get subtitle => [admin1, country]
      .where((e) => e != null && e.isNotEmpty)
      .join(', ');

  /// Contoh: "Makassar, Indonesia"
  String get displayName =>
      (country != null && country!.isNotEmpty) ? '$name, $country' : name;

  /// Emoji bendera dari kode negara ISO-3166 alpha-2 (ID -> 🇮🇩)
  String get flag {
    final code = countryCode?.toUpperCase();
    if (code == null || code.length != 2) return '🌍';
    final units = code.codeUnits;
    if (units.any((c) => c < 65 || c > 90)) return '🌍';
    return String.fromCharCodes(units.map((c) => c + 127397));
  }
}
