import 'package:flutter/material.dart';
import '../models/air_quality.dart';
import '../theme/app_theme.dart';

enum _PollutantFilter { all, elevated, dominant }

class _PollutantSpec {
  final String codeKey; // Untuk pencocokan dengan dominantPollutant
  final String title;
  final String desc;
  final double? value;
  final double safeThreshold; // Ambang referensi moderat (µg/m³ atau IAQI)
  final IconData icon;
  final String explanation;

  const _PollutantSpec({
    required this.codeKey,
    required this.title,
    required this.desc,
    required this.value,
    required this.safeThreshold,
    required this.icon,
    required this.explanation,
  });

  double get ratio => value != null ? (value! / safeThreshold) : 0.0;

  bool get isElevated => value != null && ratio > 0.5;
}

class PollutantGrid extends StatefulWidget {
  final AirQuality airQuality;

  const PollutantGrid({super.key, required this.airQuality});

  @override
  State<PollutantGrid> createState() => _PollutantGridState();
}

class _PollutantGridState extends State<PollutantGrid> {
  _PollutantFilter _activeFilter = _PollutantFilter.all;

  List<_PollutantSpec> _buildSpecs() {
    final aq = widget.airQuality;
    final isConc = aq.isConcentrationUnit;
    return [
      _PollutantSpec(
        codeKey: 'PM2.5',
        title: 'PM₂.₅',
        desc: 'Partikel Sangat Halus',
        value: aq.pm25,
        safeThreshold: isConc ? 35.4 : 100.0,
        icon: Icons.grain_rounded,
        explanation:
            'Partikel mikroskopis berdiameter ≤ 2,5 mikrometer dari asap kendaraan, pembakaran, dan industri. Dapat menembus jauh ke paru-paru dan aliran darah.',
      ),
      _PollutantSpec(
        codeKey: 'PM10',
        title: 'PM₁₀',
        desc: 'Partikel Debu Kasar',
        value: aq.pm10,
        safeThreshold: isConc ? 154.0 : 100.0,
        icon: Icons.blur_on_rounded,
        explanation:
            'Partikel debu berdiameter ≤ 10 mikrometer dari jalan raya, konstruksi, dan debu alami. Dapat mengiritasi mata, hidung, serta saluran pernapasan atas.',
      ),
      _PollutantSpec(
        codeKey: 'O₃',
        title: 'O₃ (Ozon)',
        desc: 'Ozon Permukaan',
        value: aq.o3,
        safeThreshold: isConc ? 140.0 : 100.0,
        icon: Icons.wb_sunny_rounded,
        explanation:
            'Terbentuk saat polutan kendaraan dan industri bereaksi di bawah sinar matahari. Memicu batuk, nyeri dada, dan memperburuk gejala asma.',
      ),
      _PollutantSpec(
        codeKey: 'NO₂',
        title: 'NO₂',
        desc: 'Nitrogen Dioksida',
        value: aq.no2,
        safeThreshold: isConc ? 100.0 : 100.0,
        icon: Icons.bolt_rounded,
        explanation:
            'Gas hasil pembakaran bahan bakar fosil dari kendaraan bermotor dan pembangkit listrik. Paparan tinggi menurunkan daya tahan saluran napas.',
      ),
      _PollutantSpec(
        codeKey: 'SO₂',
        title: 'SO₂',
        desc: 'Belerang Dioksida',
        value: aq.so2,
        safeThreshold: isConc ? 196.0 : 100.0,
        icon: Icons.factory_rounded,
        explanation:
            'Berasal dari pembakaran batu bara, minyak bumi di kawasan industri, atau aktivitas vulkanik. Dapat menyebabkan penyempitan saluran pernapasan.',
      ),
      _PollutantSpec(
        codeKey: 'CO',
        title: 'CO',
        desc: 'Karbon Monoksida',
        value: aq.co,
        safeThreshold: isConc ? 10000.0 : 100.0,
        icon: Icons.directions_car_rounded,
        explanation:
            'Gas tak berwarna dan tak berbau dari pembakaran tidak sempurna mesin kendaraan. Mengurangi kemampuan darah membawa oksigen ke seluruh tubuh.',
      ),
    ];
  }

  bool _isDominant(_PollutantSpec spec) {
    return widget.airQuality.dominantPollutant.toUpperCase() ==
        spec.codeKey.toUpperCase();
  }

  /// Warna & teks status semantik berdasarkan rasio terhadap ambang moderat EPA/WHO.
  ({Color color, String label}) _statusFor(_PollutantSpec item, bool isDark) {
    if (item.value == null) {
      return (
        color: isDark ? const Color(0xFF94AEB9) : const Color(0xFF64748B),
        label: 'N/A',
      );
    }
    if (item.ratio <= 0.5) {
      return (
        color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
        label: 'Aman',
      );
    }
    if (item.ratio <= 1.0) {
      return (
        color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
        label: 'Sedang',
      );
    }
    return (
      color: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
      label: 'Tinggi',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    final allItems = _buildSpecs();
    final filteredItems = switch (_activeFilter) {
      _PollutantFilter.all => allItems,
      _PollutantFilter.elevated =>
        allItems.where((item) => item.isElevated).toList(),
      _PollutantFilter.dominant => allItems.where(_isDominant).toList(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Bagian Polutan
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Detail Parameter Polutan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.touch_app_rounded, size: 14, color: c.textMuted),
                const SizedBox(width: 4),
                Text(
                  'Ketuk untuk detail',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Filter Cepat Kategori Polutan (sesuai rekomendasi Data-Dense Dashboard)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterPill(
                label: 'Semua (${allItems.length})',
                selected: _activeFilter == _PollutantFilter.all,
                animDuration: animDuration,
                onTap: () => setState(() => _activeFilter = _PollutantFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label:
                    'Perlu Perhatian (${allItems.where((e) => e.isElevated).length})',
                selected: _activeFilter == _PollutantFilter.elevated,
                animDuration: animDuration,
                onTap: () =>
                    setState(() => _activeFilter = _PollutantFilter.elevated),
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: 'Polutan Dominan',
                selected: _activeFilter == _PollutantFilter.dominant,
                animDuration: animDuration,
                onTap: () =>
                    setState(() => _activeFilter = _PollutantFilter.dominant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (filteredItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.cta.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: c.cta,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Seluruh parameter polutan berada pada batas aman saat ini.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 520 ? 3 : 2;

              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: filteredItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 142,
                ),
                itemBuilder: (context, index) {
                  final item = filteredItems[index];
                  final status = _statusFor(item, isDark);
                  final isDom = _isDominant(item);
                  final val = item.value;
                  final barRatio = val != null
                      ? item.ratio.clamp(0.06, 1.0)
                      : 0.0;

                  return Material(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      mouseCursor: SystemMouseCursors.click,
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _showPollutantInfo(
                        context,
                        item,
                        status.color,
                        status.label,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDom
                                ? c.accent.withValues(alpha: 0.65)
                                : c.border,
                            width: isDom ? 1.4 : 1.0,
                          ),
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
                            // Baris Atas: Nama Polutan + Badge Dominan / Ikon
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: c.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (isDom) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: c.accent.withValues(
                                              alpha: 0.14,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            'Dominan',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w800,
                                              color: c.accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: status.color.withValues(alpha: 0.13),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 16,
                                    color: status.color,
                                  ),
                                ),
                              ],
                            ),

                            // Baris Tengah: Nilai Angka Tabular + Satuan + Status
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Expanded(
                                  child: val != null
                                      ? RichText(
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: val.toStringAsFixed(1),
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  color: c.textPrimary,
                                                  fontFeatures:
                                                      AppTheme.tabularFigures,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    ' ${widget.airQuality.unitLabel}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: c.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : Text(
                                          'Tidak tersedia',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: c.textMuted,
                                          ),
                                        ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: status.color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    status.label,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: status.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Baris Bawah: Indikator Rasio & Deskripsi Singkat
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: barRatio,
                                    minHeight: 5,
                                    backgroundColor: c.surfaceAlt,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      status.color,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.desc,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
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
    Color statusColor,
    String statusLabel,
  ) {
    final c = AppColors.of(context);
    final val = item.value;
    final unit = widget.airQuality.unitLabel;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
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
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(item.icon, color: statusColor, size: 24),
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
                              fontWeight: FontWeight.w800,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            val != null
                                ? 'Terukur: ${val.toStringAsFixed(1)} $unit • Status: $statusLabel'
                                : 'Data sensor belum tersedia untuk parameter ini',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (val != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Perbandingan Ambang Moderat',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.textSecondary,
                              ),
                            ),
                            Text(
                              'Batas: ${item.safeThreshold.toStringAsFixed(1)} $unit',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: item.ratio.clamp(0.05, 1.0),
                            minHeight: 7,
                            backgroundColor: c.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Duration animDuration;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.animDuration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: animDuration,
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? c.accent.withValues(alpha: isDark ? 0.22 : 0.12)
                : c.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? c.accent : c.border,
              width: selected ? 1.3 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? c.accent : c.textSecondary,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ),
    );
  }
}
