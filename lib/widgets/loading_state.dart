import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LoadingStateWidget extends StatelessWidget {
  final String? cityName;

  const LoadingStateWidget({super.key, this.cityName});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final label = (cityName != null && cityName!.trim().isNotEmpty)
        ? 'Memuat kualitas udara ${cityName!.trim()}...'
        : 'Mengambil Data Kualitas Udara...';

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.5,
                      valueColor: AlwaysStoppedAnimation<Color>(c.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Menghubungkan ke layanan REST API kualitas udara',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Skeleton pratinjau agar transisi layout terasa mulus
          _SkeletonBox(height: 110, colors: c),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _SkeletonBox(height: 108, colors: c)),
              const SizedBox(width: 12),
              Expanded(child: _SkeletonBox(height: 108, colors: c)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double height;
  final AppColors colors;

  const _SkeletonBox({required this.height, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border.withValues(alpha: 0.7)),
      ),
    );
  }
}
