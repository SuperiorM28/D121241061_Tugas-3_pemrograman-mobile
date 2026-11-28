import 'dart:async';

import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../models/city_suggestion.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/aqi_card.dart';
import '../widgets/city_suggestion_list.dart';
import '../widgets/error_state.dart';
import '../widgets/health_advice_card.dart';
import '../widgets/hourly_forecast_card.dart';
import '../widgets/loading_state.dart';
import '../widgets/pollutant_grid.dart';
import '../widgets/search_history_dropdown.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  Future<AirQuality>? _airQualityFuture;
  String _currentCity = 'Makassar';
  CitySuggestion? _selectedLocation;
  List<String> _history = [];
  List<String> _favorites = [];
  bool _isInit = false;

  // State untuk saran kota (autocomplete) & riwayat pencarian
  Timer? _debounceTimer;
  List<CitySuggestion> _suggestions = [];
  bool _isSearchingSuggestions = false;
  bool _noSuggestions = false;
  String _searchQuery = '';
  bool _showSearchDropdown = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_handleFocusChange);
    _loadInitialCityAndData();
  }

  void _handleFocusChange() {
    if (_searchFocusNode.hasFocus && mounted) {
      setState(() {
        _showSearchDropdown = true;
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchFocusNode.removeListener(_handleFocusChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _setAirQualityFuture(Future<AirQuality> future) {
    // Mencegah unhandled zone error jika Future selesai sebelum frame FutureBuilder dibangun
    future.ignore();
    _airQualityFuture = future;
  }

  // 1. Memuat kota terakhir, koordinat, favorit, dan riwayat dari SharedPreferences
  Future<void> _loadInitialCityAndData() async {
    final results = await Future.wait<dynamic>([
      StorageService.getLastCity(),
      StorageService.getLastLocation(),
      StorageService.getSearchHistory(),
      StorageService.getFavoriteCities(),
    ]);

    if (!mounted) return;

    final lastCity = results[0] as String;
    final lastLoc = results[1] as CitySuggestion?;
    final historyList = results[2] as List<String>;
    final favList = results[3] as List<String>;

    final useSavedCoords =
        lastLoc != null &&
        (lastLoc.displayName.toLowerCase() == lastCity.toLowerCase() ||
            lastLoc.name.toLowerCase() == lastCity.toLowerCase());

    setState(() {
      _currentCity = lastCity;
      _selectedLocation = useSavedCoords ? lastLoc : null;
      _history = historyList;
      _favorites = favList;
      _setAirQualityFuture(
        useSavedCoords
            ? ApiService.fetchAirQualityByLocation(lastLoc)
            : ApiService.fetchAirQuality(_currentCity),
      );
      _isInit = true;
    });
  }

  // Handler saat user mengetik di search bar (dengan debounce 280ms)
  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    final q = value.trim();
    setState(() {
      _searchQuery = q;
      _showSearchDropdown = true;
    });

    if (q.length < 2) {
      setState(() {
        _suggestions = [];
        _isSearchingSuggestions = false;
        _noSuggestions = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 280), () async {
      if (!mounted) return;
      setState(() {
        _isSearchingSuggestions = true;
        _noSuggestions = false;
      });

      try {
        final results = await ApiService.searchCities(q);
        if (!mounted) return;
        // Pastikan input belum berubah saat response tiba
        if (_searchController.text.trim() != q) return;
        setState(() {
          _suggestions = results;
          _isSearchingSuggestions = false;
          _noSuggestions = results.isEmpty;
        });
      } catch (_) {
        if (mounted && _searchController.text.trim() == q) {
          setState(() {
            _isSearchingSuggestions = false;
            _noSuggestions = true;
          });
        }
      }
    });
  }

  // Handler saat user memilih salah satu saran kota dari daftar autocomplete
  void _selectSuggestion(CitySuggestion suggestion) {
    _debounceTimer?.cancel();
    _searchFocusNode.unfocus();
    _searchController.clear();

    setState(() {
      _showSearchDropdown = false;
      _suggestions = [];
      _searchQuery = '';
      _isSearchingSuggestions = false;
      _noSuggestions = false;
      _currentCity = suggestion.displayName;
      _selectedLocation = suggestion;
      _setAirQualityFuture(ApiService.fetchAirQualityByLocation(suggestion));
    });

    StorageService.saveLastLocation(suggestion).then((_) {
      _loadHistoryOnly();
    });
  }

  // 2. Fungsi pencarian kota baru secara manual (Enter / tombol panah / chip)
  void _searchCity(String city) {
    final trimmed = city.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ketikkan nama kota terlebih dahulu'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    _debounceTimer?.cancel();
    _searchFocusNode.unfocus();
    _searchController.clear();

    setState(() {
      _showSearchDropdown = false;
      _suggestions = [];
      _searchQuery = '';
      _isSearchingSuggestions = false;
      _noSuggestions = false;
      _currentCity = trimmed;
      _selectedLocation = null;
      _setAirQualityFuture(ApiService.fetchAirQuality(trimmed));
    });

    StorageService.saveLastCity(trimmed).then((_) {
      _loadHistoryOnly();
    });
  }

  Future<void> _loadHistoryOnly() async {
    final historyList = await StorageService.getSearchHistory();
    if (!mounted) return;
    setState(() {
      _history = historyList;
    });
  }

  Future<void> _toggleFavorite(String cityName) async {
    final isNowFav = await StorageService.toggleFavoriteCity(cityName);
    final updatedFavs = await StorageService.getFavoriteCities();
    if (!mounted) return;
    setState(() {
      _favorites = updatedFavs;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNowFav
              ? '"$cityName" ditambahkan ke Kota Favorit'
              : '"$cityName" dihapus dari Kota Favorit',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _deleteHistoryItem(String city) async {
    setState(() {
      _history.removeWhere((item) => item.toLowerCase() == city.toLowerCase());
      if (_history.isEmpty) {
        _showSearchDropdown = false;
      }
    });
    await StorageService.removeFromSearchHistory(city);
  }

  Future<void> _clearAllHistory() async {
    setState(() {
      _history.clear();
      _showSearchDropdown = false;
    });
    await StorageService.clearSearchHistory();
  }

  // 3. Refresh data kota saat ini (mengembalikan Future agar RefreshIndicator menunggu selesai)
  Future<void> _refresh() async {
    final loc = _selectedLocation;
    final nextFuture = loc != null
        ? ApiService.fetchAirQualityByLocation(loc)
        : ApiService.fetchAirQuality(_currentCity);

    setState(() {
      _setAirQualityFuture(nextFuture);
    });

    try {
      await nextFuture;
    } catch (_) {
      // Error ditangani langsung oleh FutureBuilder
    }
  }

  // 4. Dialog Pengaturan Token API WAQI
  Future<void> _showTokenSettingsDialog() async {
    final currentToken = await StorageService.getCustomToken() ?? '';
    if (!mounted) return;

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _TokenSettingsDialog(initialToken: currentToken),
    );

    if (saved == true && mounted) {
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan token API berhasil disimpan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.air_rounded, color: c.accent, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Air Quality App',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  Text(
                    'Cek Kualitas Udara',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () => themeController.toggle(),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey(isDark),
                color: isDark ? Colors.amber.shade300 : c.textSecondary,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Pengaturan API Key',
            icon: Icon(Icons.settings_outlined, color: c.textSecondary),
            onPressed: _showTokenSettingsDialog,
          ),
          IconButton(
            tooltip: 'Muat Ulang',
            icon: Icon(Icons.refresh_rounded, color: c.textSecondary),
            onPressed: _refresh,
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          _searchFocusNode.unfocus();
          if (_showSearchDropdown) {
            setState(() {
              _showSearchDropdown = false;
            });
          }
        },
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          child: Column(
            children: [
              // Bagian Atas: Kolom Pencarian, Dropdown, & Chips Kota Favorit
              Container(
                width: double.infinity,
                color: c.surface,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Input Pencarian Kota
                          Container(
                            decoration: BoxDecoration(
                              color: c.surfaceAlt,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _showSearchDropdown
                                    ? c.accent.withValues(alpha: 0.45)
                                    : Colors.transparent,
                              ),
                            ),
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              onTap: () {
                                setState(() {
                                  _showSearchDropdown = true;
                                });
                              },
                              textInputAction: TextInputAction.search,
                              onChanged: _onSearchChanged,
                              onSubmitted: _searchCity,
                              style: TextStyle(color: c.textPrimary),
                              cursorColor: c.accent,
                              decoration: InputDecoration(
                                hintText: 'Cari nama kota...',
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: c.textMuted,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: c.textMuted,
                                ),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_searchQuery.isNotEmpty)
                                      IconButton(
                                        tooltip: 'Bersihkan teks',
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: c.textMuted,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          _onSearchChanged('');
                                          setState(() {
                                            _showSearchDropdown = true;
                                          });
                                        },
                                      ),
                                    IconButton(
                                      tooltip: 'Cari',
                                      icon: Icon(
                                        Icons.arrow_forward_rounded,
                                        color: c.accent,
                                      ),
                                      onPressed: () =>
                                          _searchCity(_searchController.text),
                                    ),
                                  ],
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),

                          // Baris Chips Kota Favorit (tampil saat dropdown tidak aktif)
                          if (!_showSearchDropdown &&
                              _favorites.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 34,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: _favorites.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final favCity = _favorites[index];
                                  final isSelected =
                                      StorageService.isCityInList([
                                        _currentCity,
                                      ], favCity);
                                  final label = favCity.split(',').first.trim();

                                  return Material(
                                    color: isSelected
                                        ? c.accent.withValues(
                                            alpha: isDark ? 0.22 : 0.12,
                                          )
                                        : c.surfaceAlt,
                                    borderRadius: BorderRadius.circular(999),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(999),
                                      onTap: () => _searchCity(favCity),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? c.accent.withValues(
                                                    alpha: 0.5,
                                                  )
                                                : c.border,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.star_rounded,
                                              size: 14,
                                              color: isSelected
                                                  ? c.accent
                                                  : Colors.amber.shade600,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              label,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.w500,
                                                color: isSelected
                                                    ? c.accent
                                                    : c.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],

                          // 1. Dropdown Riwayat Pencarian
                          if (_showSearchDropdown &&
                              _searchQuery.isEmpty &&
                              _history.isNotEmpty)
                            SearchHistoryDropdown(
                              history: _history,
                              onSelect: _searchCity,
                              onDeleteItem: _deleteHistoryItem,
                              onClearAll: _clearAllHistory,
                            ),

                          // 2. Daftar Saran Kota (Autocomplete)
                          if (_showSearchDropdown && _searchQuery.isNotEmpty)
                            CitySuggestionList(
                              query: _searchQuery,
                              suggestions: _suggestions,
                              isLoading: _isSearchingSuggestions,
                              noResult: _noSuggestions,
                              onSelected: _selectSuggestion,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Divider(height: 1, color: c.border),

              // Konten Utama: FutureBuilder Menangani State Loading, Error, dan Success
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: !_isInit || _airQualityFuture == null
                        ? LoadingStateWidget(cityName: _currentCity)
                        : FutureBuilder<AirQuality>(
                            future: _airQualityFuture,
                            builder: (context, snapshot) {
                              // 1. STATE LOADING
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return LoadingStateWidget(
                                  cityName: _currentCity,
                                );
                              }

                              // 2. STATE ERROR
                              if (snapshot.hasError) {
                                final errorMsg = snapshot.error
                                    .toString()
                                    .replaceFirst('Exception: ', '');
                                return RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    child: ErrorStateWidget(
                                      errorMessage: errorMsg,
                                      onRetry: _refresh,
                                      onSelectSuggestedCity: _searchCity,
                                    ),
                                  ),
                                );
                              }

                              // 3. STATE SUCCESS
                              if (snapshot.hasData && snapshot.data != null) {
                                final airQuality = snapshot.data!;
                                final isFav = StorageService.isCityInList(
                                  _favorites,
                                  airQuality.cityName,
                                );

                                return RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Kartu AQI Utama + Cuaca + Spektrum + Tombol Favorit
                                        AqiCard(
                                          airQuality: airQuality,
                                          isFavorite: isFav,
                                          onToggleFavorite: () =>
                                              _toggleFavorite(
                                                airQuality.cityName,
                                              ),
                                        ),
                                        const SizedBox(height: 16),

                                        // Prakiraan AQI 24 Jam ke Depan (bila tersedia)
                                        if (airQuality
                                            .hourlyForecast
                                            .isNotEmpty) ...[
                                          HourlyForecastCard(
                                            forecast: airQuality.hourlyForecast,
                                          ),
                                          const SizedBox(height: 16),
                                        ],

                                        // Rekomendasi Kesehatan & Panduan Skala AQI
                                        HealthAdviceCard(
                                          airQuality: airQuality,
                                        ),
                                        const SizedBox(height: 20),

                                        // Grid Parameter Polutan Interaktif
                                        PollutantGrid(airQuality: airQuality),
                                        const SizedBox(height: 24),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return const Center(
                                child: Text('Tidak ada data kualitas udara.'),
                              );
                            },
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TokenSettingsDialog extends StatefulWidget {
  final String initialToken;

  const _TokenSettingsDialog({required this.initialToken});

  @override
  State<_TokenSettingsDialog> createState() => _TokenSettingsDialogState();
}

class _TokenSettingsDialogState extends State<_TokenSettingsDialog> {
  late final TextEditingController _controller;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialToken);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await StorageService.saveCustomToken(_controller.text);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.vpn_key_rounded, color: c.accent),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Pengaturan API WAQI',
              style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Secara bawaan aplikasi menggunakan Open-Meteo REST API tanpa memerlukan kunci. '
            'Jika Anda memiliki token pribadi dari aqicn.org, masukkan di bawah ini.',
            style: TextStyle(fontSize: 13, height: 1.4, color: c.textSecondary),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            obscureText: _obscure && _controller.text.isNotEmpty,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Kosongkan untuk mode publik otomatis',
              labelText: 'WAQI API Token (Opsional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: _obscure ? 'Tampilkan' : 'Sembunyikan',
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                        IconButton(
                          tooltip: 'Kosongkan',
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () => setState(() => _controller.clear()),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: c.accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
