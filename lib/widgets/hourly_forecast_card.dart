import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../theme/app_theme.dart';

/// Menampilkan tren prakiraan AQI 24 jam ke depan secara interaktif.
/// Pengguna dapat mengetuk salah satu jam untuk melihat status detailnya.
class HourlyForecastCard extends StatefulWidget {
  final List<HourlyAqiPoint> forecast;

  const HourlyForecastCard({super.key, required this.forecast});

  @override
  State<HourlyForecastCard> createState() => _HourlyForecastCardState();
}

class _HourlyForecastCardState extends State<HourlyForecastCard> {
  int _selectedIndex = 0;

  @override
  void didUpdateWidget(covariant HourlyForecastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex >= widget.forecast.length) {
      _selectedIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final forecast = widget.forecast;
    if (forecast.isEmpty) return const SizedBox.shrink();

    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    // Cari waktu dengan udara paling bersih & batas atas grafik
    HourlyAqiPoint cleanest = forecast.first;
    int maxAqi = 80;
    for (final pt in forecast) {
      if (pt.aqi < cleanest.aqi) cleanest = pt;
      if (pt.aqi > maxAqi) maxAqi = pt.aqi;
    }

    final safeIdx = _selectedIndex.clamp(0, forecast.length - 1);
    final activePoint = forecast[safeIdx];
    final activeBaseColor = AirQuality.colorForAqi(activePoint.aqi);
    final activeDisplayColor = isDark
        ? Color.lerp(activeBaseColor, Colors.white, 0.25)!
        : activeBaseColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Judul & Waktu Terbaik
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: c.accent.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.timeline_rounded,
                  color: c.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prakiraan AQI 24 Jam',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Waktu terbaik: ${cleanest.hourLabel} (AQI ${cleanest.aqi})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.textMuted,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              // Ringkasan slot jam yang sedang dipilih
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: activeDisplayColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: activeDisplayColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  '${activePoint.hourLabel}: ${AirQuality.shortStatusForAqi(activePoint.aqi)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: activeDisplayColor,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Daftar Kartu Jam Interaktif
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: forecast.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = forecast[index];
                final isSelected = index == safeIdx;
                final isCleanest =
                    item.aqi == cleanest.aqi && item.hourLabel == cleanest.hourLabel;
                final baseColor = AirQuality.colorForAqi(item.aqi);
                final displayColor = isDark
                    ? Color.lerp(baseColor, Colors.white, 0.25)!
                    : baseColor;
                final ratio = (item.aqi / maxAqi).clamp(0.18, 1.0);

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    mouseCursor: SystemMouseCursors.click,
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => setState(() => _selectedIndex = index),
                    child: AnimatedContainer(
                      duration: animDuration,
                      width: 72,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? c.accent.withValues(alpha: isDark ? 0.2 : 0.1)
                            : c.surfaceAlt,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: isSelected
                              ? c.accent
                              : (isCleanest
                                    ? c.cta.withValues(alpha: 0.45)
                                    : c.border),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.hourLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected || item.isNow
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected ? c.accent : c.textSecondary,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Container(
                                    width: 14,
                                    decoration: BoxDecoration(
                                      color: c.border.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    heightFactor: ratio,
                                    child: AnimatedContainer(
                                      duration: animDuration,
                                      width: 14,
                                      decoration: BoxDecoration(
                                        color: displayColor,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            '${item.aqi}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: displayColor,
                              fontFeatures: AppTheme.tabularFigures,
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
      ),
    );
  }
}
