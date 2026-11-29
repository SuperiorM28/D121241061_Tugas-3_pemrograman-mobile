import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../theme/app_theme.dart';

class HealthAdviceCard extends StatelessWidget {
  final AirQuality airQuality;

  const HealthAdviceCard({super.key, required this.airQuality});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final aqi = airQuality.aqi;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: c.cta.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.health_and_safety_rounded,
                  color: c.cta,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Saran Kesehatan',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAqiLegendModal(context),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  backgroundColor: c.accent.withValues(alpha: 0.1),
                  minimumSize: const Size(44, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: c.accent,
                ),
                label: Text(
                  'Skala AQI',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            airQuality.recommendation,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // 3 Bento Mini-Card Tindakan Praktis (Ikon + Teks + Badge Status Aksesibel)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ActionBentoTile(
                  icon: Icons.masks_rounded,
                  title: aqi > 100 ? 'Pakai Masker' : 'Tanpa Masker',
                  badge: aqi > 150
                      ? 'Wajib'
                      : (aqi > 100 ? 'Disarankan' : 'Aman'),
                  severity: aqi > 150 ? 2 : (aqi > 100 ? 1 : 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBentoTile(
                  icon: Icons.window_rounded,
                  title: aqi > 100 ? 'Tutup Jendela' : 'Buka Ventilasi',
                  badge: aqi > 100 ? 'Waspada' : 'Segar',
                  severity: aqi > 150 ? 2 : (aqi > 100 ? 1 : 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBentoTile(
                  icon: Icons.directions_run_rounded,
                  title: aqi > 150
                      ? 'Hindari Luar'
                      : (aqi > 100 ? 'Kurangi Durasi' : 'Bebas Aktivitas'),
                  badge: aqi > 150
                      ? 'Batasi'
                      : (aqi > 100 ? 'Sensitif' : 'Ideal'),
                  severity: aqi > 150 ? 2 : (aqi > 100 ? 1 : 0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAqiLegendModal(BuildContext context) {
    final c = AppColors.of(context);
    final currentAqi = airQuality.aqi;
    const levels = [
      (
        min: 0,
        max: 50,
        range: '0 – 50',
        title: 'Baik (Good)',
        desc: 'Kualitas udara memuaskan dan tidak menimbulkan risiko.',
        sampleAqi: 25,
      ),
      (
        min: 51,
        max: 100,
        range: '51 – 100',
        title: 'Sedang (Moderate)',
        desc: 'Dapat diterima; sedikit risiko bagi individu sangat sensitif.',
        sampleAqi: 75,
      ),
      (
        min: 101,
        max: 150,
        range: '101 – 150',
        title: 'Tidak Sehat bagi Sensitif',
        desc:
            'Anak-anak, lansia, dan penderita asma perlu membatasi aktivitas luar.',
        sampleAqi: 125,
      ),
      (
        min: 151,
        max: 200,
        range: '151 – 200',
        title: 'Tidak Sehat (Unhealthy)',
        desc: 'Masyarakat umum mulai merasakan dampak kesehatan.',
        sampleAqi: 175,
      ),
      (
        min: 201,
        max: 300,
        range: '201 – 300',
        title: 'Sangat Tidak Sehat',
        desc: 'Peringatan kesehatan serius bagi seluruh populasi.',
        sampleAqi: 250,
      ),
      (
        min: 301,
        max: 9999,
        range: '300+',
        title: 'Berbahaya (Hazardous)',
        desc: 'Kondisi darurat; hindari seluruh aktivitas di luar ruangan.',
        sampleAqi: 320,
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Panduan Standar Indeks AQI (US EPA)',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Semakin tinggi nilai AQI, semakin tinggi tingkat polusi udara.',
                  style: TextStyle(fontSize: 12.5, color: c.textMuted),
                ),
                const SizedBox(height: 16),
                for (final item in levels)
                  Builder(
                    builder: (_) {
                      final isCurrentLevel =
                          currentAqi >= item.min && currentAqi <= item.max;
                      final badgeColor = AirQuality.colorForAqi(item.sampleAqi);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isCurrentLevel
                              ? badgeColor.withValues(alpha: 0.09)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCurrentLevel
                                ? badgeColor.withValues(alpha: 0.45)
                                : c.border.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 68,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: badgeColor,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                item.range,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: c.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (isCurrentLevel)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeColor,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: const Text(
                                            'Saat Ini',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.desc,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                      height: 1.38,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionBentoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String badge;
  final int severity; // 0 = aman, 1 = sedang/perhatian, 2 = tinggi

  const _ActionBentoTile({
    required this.icon,
    required this.title,
    required this.badge,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color tone = switch (severity) {
      2 => c.danger,
      1 => isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
      _ => isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: tone, size: 19),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: tone,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
