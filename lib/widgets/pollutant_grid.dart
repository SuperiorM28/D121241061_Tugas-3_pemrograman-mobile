import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../theme/app_theme.dart';

class _PollutantSpec {
  final String title;
  final String desc;
  final double? value;
  final double safeThreshold; // Ambang referensi moderat (µg/m³ atau IAQI)
  final IconData icon;
  final Color color;
  final String explanation;

  const _PollutantSpec({
    required this.title,
    required this.desc,
    required this.value,
    required this.safeThreshold,
    required this.icon,
    required this.color,
    required this.explanation,
  });
}

class PollutantGrid extends StatelessWidget {
  final AirQuality airQuality;

  const PollutantGrid({super.key, required this.airQuality});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isConc = airQuality.isConcentrationUnit;

    final List<_PollutantSpec> items = [
      _PollutantSpec(
        title: 'PM₂.₅',
        desc: 'Partikel Sangat Halus',
        value: airQuality.pm25,
        safeThreshold: isConc ? 35.4 : 100.0,
        icon: Icons.grain_rounded,
        color: Colors.indigo,
        explanation:
            'Partikel mikroskopis berdiameter ≤ 2,5 mikrometer dari asap kendaraan, pembakaran, dan industri. Dapat menembus jauh ke paru-paru dan aliran darah.',
      ),
      _PollutantSpec(
        title: 'PM₁₀',
        desc: 'Partikel Debu Kasar',
        value: airQuality.pm10,
        safeThreshold: isConc ? 154.0 : 100.0,
        icon: Icons.blur_on_rounded,
        color: Colors.teal,
        explanation:
            'Partikel debu berdiameter ≤ 10 mikrometer dari jalan raya, konstruksi, dan debu alami. Dapat mengiritasi mata, hidung, serta saluran pernapasan atas.',
      ),
      _PollutantSpec(
        title: 'O₃ (Ozon)',
        desc: 'Ozon Permukaan',
        value: airQuality.o3,
        safeThreshold: isConc ? 140.0 : 100.0,
        icon: Icons.wb_sunny_rounded,
        color: Colors.amber.shade800,
        explanation:
            'Terbentuk saat polutan kendaraan dan industri bereaksi di bawah sinar matahari. Memicu batuk, nyeri dada, dan memperburuk gejala asma.',
      ),
      _PollutantSpec(
        title: 'NO₂',
        desc: 'Nitrogen Dioksida',
        value: airQuality.no2,
        safeThreshold: isConc ? 100.0 : 100.0,
        icon: Icons.electric_bolt_rounded,
        color: Colors.deepOrange,
        explanation:
            'Gas hasil pembakaran bahan bakar fosil dari kendaraan bermotor dan pembangkit listrik. Paparan tinggi menurunkan daya tahan saluran napas.',
      ),
      _PollutantSpec(
        title: 'SO₂',
        desc: 'Belerang Dioksida',
        value: airQuality.so2,
        safeThreshold: isConc ? 196.0 : 100.0,
        icon: Icons.local_fire_department_rounded,
        color: Colors.purple,
        explanation:
            'Berasal dari pembakaran batu bara, minyak bumi di kawasan industri, atau aktivitas vulkanik. Dapat menyebabkan penyempitan saluran pernapasan.',
      ),
      _PollutantSpec(
        title: 'CO',
        desc: 'Karbon Monoksida',
        value: airQuality.co,
        safeThreshold: isConc ? 10000.0 : 100.0,
        icon: Icons.directions_car_rounded,
        color: Colors.blueGrey,
        explanation:
            'Gas tak berwarna dan tak berbau dari pembakaran tidak sempurna mesin kendaraan. Mengurangi kemampuan darah membawa oksigen ke seluruh tubuh.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Detail Parameter Polutan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: c.textPrimary,
              ),
            ),
            Text(
              'Ketuk kartu untuk info',
              style: TextStyle(
                fontSize: 11.5,
                color: c.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 520 ? 3 : 2;

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 128,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                final Color itemColor = isDark
                    ? Color.lerp(item.color, Colors.white, 0.35)!
                    : item.color;

                final val = item.value;
                final formattedVal = val != null
                    ? '${val.toStringAsFixed(1)} ${airQuality.unitLabel}'
                    : 'Tidak tersedia';

                final ratio = val != null
                    ? (val / item.safeThreshold).clamp(0.06, 1.0)
                    : 0.0;

                return Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _showPollutantInfo(context, item, itemColor),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: c.border),
                        boxShadow: [
                          BoxShadow(
                            color: c.shadow,
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: c.textSecondary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: itemColor.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 16,
                                  color: itemColor,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            formattedVal,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: val != null ? 15.5 : 13,
                              fontWeight: FontWeight.w800,
                              color: val != null ? itemColor : c.textMuted,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 4,
                                  backgroundColor: c.surfaceAlt,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(itemColor),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.desc,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _showPollutantInfo(
    BuildContext context,
    _PollutantSpec item,
    Color itemColor,
  ) {
    final c = AppColors.of(context);
    final val = item.value;
    final statusText = val == null
        ? 'Data sensor belum tersedia'
        : (val <= item.safeThreshold * 0.5
            ? 'Rendah / Aman'
            : (val <= item.safeThreshold ? 'Sedang / Terkendali' : 'Tinggi / Waspada'));

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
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
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: itemColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(item.icon, color: itemColor, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.title} — ${item.desc}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            val != null
                                ? 'Konsentrasi: ${val.toStringAsFixed(1)} ${airQuality.unitLabel} ($statusText)'
                                : statusText,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: itemColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  item.explanation,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: c.textSecondary,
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
