import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../theme/app_theme.dart';

/// Menampilkan tren prakiraan AQI untuk 24 jam ke depan (interval 3 jam).
class HourlyForecastCard extends StatelessWidget {
  final List<HourlyAqiPoint> forecast;

  const HourlyForecastCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) return const SizedBox.shrink();

    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Cari waktu dengan udara paling bersih untuk tips singkat
    HourlyAqiPoint cleanest = forecast.first;
    int maxAqi = 100;
    for (final pt in forecast) {
      if (pt.aqi < cleanest.aqi) cleanest = pt;
      if (pt.aqi > maxAqi) maxAqi = pt.aqi;
    }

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
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.accent.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.schedule_rounded,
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
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      'Udara terbersih: ${cleanest.hourLabel} (AQI ${cleanest.aqi})',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: forecast.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = forecast[index];
                final baseColor = AirQuality.colorForAqi(item.aqi);
                final displayColor = isDark
                    ? Color.lerp(baseColor, Colors.white, 0.22)!
                    : baseColor;
                final ratio = (item.aqi / maxAqi).clamp(0.18, 1.0);

                return Container(
                  width: 68,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: item.isNow
                        ? c.accent.withValues(alpha: isDark ? 0.16 : 0.08)
                        : c.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: item.isNow
                          ? c.accent.withValues(alpha: 0.5)
                          : c.border,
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
                          fontSize: 10.5,
                          fontWeight:
                              item.isNow ? FontWeight.bold : FontWeight.w500,
                          color: item.isNow ? c.accent : c.textMuted,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: ratio,
                              child: Container(
                                width: 12,
                                decoration: BoxDecoration(
                                  color: displayColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${item.aqi}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: displayColor,
                        ),
                      ),
                    ],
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
