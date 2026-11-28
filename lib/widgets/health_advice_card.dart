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
                  color: Colors.teal.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.health_and_safety_rounded,
                  color: isDark ? Colors.teal.shade300 : Colors.teal.shade700,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Saran Kesehatan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAqiLegendModal(context),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: Icon(Icons.info_outline_rounded, size: 16, color: c.accent),
                label: Text(
                  'Skala AQI',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            airQuality.recommendation,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.48,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: c.border),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildTipItem(
                  isDark: isDark,
                  icon: Icons.masks_rounded,
                  label: airQuality.aqi > 100
                      ? 'Wajib Masker'
                      : 'Masker Opsional',
                  isWarning: airQuality.aqi > 100,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildTipItem(
                  isDark: isDark,
                  icon: Icons.window_rounded,
                  label: airQuality.aqi > 100
                      ? 'Tutup Jendela'
                      : 'Buka Ventilasi',
                  isWarning: airQuality.aqi > 100,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildTipItem(
                  isDark: isDark,
                  icon: Icons.directions_run_rounded,
                  label: airQuality.aqi > 150
                      ? 'Batasi Olahraga'
                      : 'Aman Olahraga',
                  isWarning: airQuality.aqi > 150,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem({
    required bool isDark,
    required IconData icon,
    required String label,
    required bool isWarning,
  }) {
    final color = isWarning
        ? (isDark ? Colors.orange.shade300 : Colors.orange.shade800)
        : (isDark ? Colors.teal.shade300 : Colors.teal.shade700);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  void _showAqiLegendModal(BuildContext context) {
    final c = AppColors.of(context);
    const levels = [
      (
        range: '0 – 50',
        title: 'Baik (Good)',
        desc: 'Kualitas udara memuaskan dan tidak menimbulkan risiko.',
        sampleAqi: 25,
      ),
      (
        range: '51 – 100',
        title: 'Sedang (Moderate)',
        desc: 'Dapat diterima; sedikit risiko bagi individu sangat sensitif.',
        sampleAqi: 75,
      ),
      (
        range: '101 – 150',
        title: 'Tidak Sehat bagi Sensitif',
        desc: 'Anak-anak, lansia, dan penderita asma perlu membatasi aktivitas luar.',
        sampleAqi: 125,
      ),
      (
        range: '151 – 200',
        title: 'Tidak Sehat (Unhealthy)',
        desc: 'Masyarakat umum mulai merasakan dampak kesehatan.',
        sampleAqi: 175,
      ),
      (
        range: '201 – 300',
        title: 'Sangat Tidak Sehat',
        desc: 'Peringatan kesehatan serius bagi seluruh populasi.',
        sampleAqi: 250,
      ),
      (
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Semakin tinggi nilai AQI, semakin tinggi tingkat polusi udara.',
                  style: TextStyle(fontSize: 12.5, color: c.textMuted),
                ),
                const SizedBox(height: 14),
                for (final item in levels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 68,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AirQuality.colorForAqi(item.sampleAqi),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.range,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                item.desc,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
