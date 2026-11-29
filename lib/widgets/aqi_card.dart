import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../theme/app_theme.dart';

class AqiCard extends StatelessWidget {
  final AirQuality airQuality;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  const AqiCard({
    super.key,
    required this.airQuality,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final gradientColors = airQuality.gradientColors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 260);
    final hasWeather =
        airQuality.temperature != null ||
        airQuality.humidity != null ||
        airQuality.wind != null;

    return Semantics(
      container: true,
      label:
          'Kualitas udara ${airQuality.cityName}, Indeks AQI ${airQuality.aqi}, kategori ${airQuality.status}, polutan dominan ${airQuality.dominantPollutant}',
      child: AnimatedContainer(
        duration: animDuration,
        curve: Curves.easeOutCubic,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withValues(alpha: 0.32),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Aksen geometris halus di sudut kanan atas (tanpa mengganggu keterbacaan teks)
            Positioned(
              right: -36,
              top: -36,
              child: IgnorePointer(
                child: Container(
                  width: 156,
                  height: 156,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Baris Atas: Lokasi, Timestamp & Sumber, serta Tombol Favorit 44x44
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    airQuality.cityName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                                Text(
                                  airQuality.timeString,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.24),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    airQuality.source,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (onToggleFavorite != null)
                        Tooltip(
                          message: isFavorite
                              ? 'Hapus dari Kota Favorit'
                              : 'Simpan ke Kota Favorit',
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.24),
                            shape: const CircleBorder(),
                            child: InkWell(
                              mouseCursor: SystemMouseCursors.click,
                              onTap: onToggleFavorite,
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  isFavorite
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: isFavorite
                                      ? const Color(0xFFFDE047)
                                      : Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Baris Tengah: Skor AQI Hero (Angka Tabular) & Ikon Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'INDEKS AQI (US EPA)',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.86),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '${airQuality.aqi}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 64,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    letterSpacing: -1.5,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.26,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Dominan: ${airQuality.dominantPollutant}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Icon(
                          airQuality.icon,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Badge Kategori Status AQI (Kontras Tinggi)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            airQuality.status,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Bar Spektrum Visual Skala AQI (Akurat Piecewise 0 - 300+)
                  _AqiSpectrumBar(
                    aqi: airQuality.aqi,
                    animDuration: animDuration,
                  ),

                  // Strip Bento Cuaca Pendukung (Suhu, Kelembapan, Angin)
                  if (hasWeather) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: _buildWeatherItems(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildWeatherItems() {
    final metrics = <Widget>[
      if (airQuality.temperature != null)
        _WeatherMetric(
          icon: Icons.thermostat_rounded,
          label: 'Suhu Udara',
          value: '${airQuality.temperature!.toStringAsFixed(1)}°C',
        ),
      if (airQuality.humidity != null)
        _WeatherMetric(
          icon: Icons.water_drop_rounded,
          label: 'Kelembapan',
          value: '${airQuality.humidity!.round()}%',
        ),
      if (airQuality.wind != null)
        _WeatherMetric(
          icon: Icons.air_rounded,
          label: 'Kec. Angin',
          value:
              '${airQuality.wind!.toStringAsFixed(1)} ${airQuality.isConcentrationUnit ? 'km/j' : 'm/dt'}',
        ),
    ];

    final separated = <Widget>[];
    for (int i = 0; i < metrics.length; i++) {
      if (i > 0) {
        separated.add(
          VerticalDivider(
            width: 16,
            thickness: 1,
            color: Colors.white.withValues(alpha: 0.2),
          ),
        );
      }
      separated.add(Expanded(child: Center(child: metrics[i])));
    }
    return separated;
  }
}

class _AqiSpectrumBar extends StatelessWidget {
  final int aqi;
  final Duration animDuration;

  const _AqiSpectrumBar({required this.aqi, required this.animDuration});

  /// Memetakan nilai AQI secara proporsional ke 5 segmen label [0, 50, 100, 150, 200, 300+].
  double _computeNormalizedPosition(int value) {
    final v = value.clamp(0, 350).toDouble();
    if (v <= 50) return (v / 50.0) * 0.20;
    if (v <= 100) return 0.20 + ((v - 50.0) / 50.0) * 0.20;
    if (v <= 150) return 0.40 + ((v - 100.0) / 50.0) * 0.20;
    if (v <= 200) return 0.60 + ((v - 150.0) / 50.0) * 0.20;
    if (v <= 300) return 0.80 + ((v - 200.0) / 100.0) * 0.20;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _computeNormalizedPosition(aqi);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = constraints.maxWidth;
            final markerLeft = (barWidth * normalized - 8).clamp(
              0.0,
              (barWidth - 16).clamp(0.0, double.infinity),
            );

            return SizedBox(
              height: 18,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                      gradient: const LinearGradient(
                        stops: [0.0, 0.20, 0.40, 0.60, 0.80, 1.0],
                        colors: [
                          Color(0xFF34D399), // 0-50
                          Color(0xFFFBBF24), // 51-100
                          Color(0xFFFB923C), // 101-150
                          Color(0xFFF87171), // 151-200
                          Color(0xFFA78BFA), // 201-300
                          Color(0xFFFB7185), // 300+
                        ],
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    left: markerLeft,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.55),
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _scaleText('0'),
            _scaleText('50'),
            _scaleText('100'),
            _scaleText('150'),
            _scaleText('200'),
            _scaleText('300+'),
          ],
        ),
      ],
    );
  }

  Widget _scaleText(String label) {
    return Text(
      label,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.88),
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTheme.tabularFigures,
      ),
    );
  }
}

class _WeatherMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.92), size: 17),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
