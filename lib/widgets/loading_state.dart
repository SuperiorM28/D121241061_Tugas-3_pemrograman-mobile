import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tampilan pemuatan bergaya Bento Skeleton Shimmer yang menghormati
/// preferensi aksesibilitas prefers-reduced-motion serta membersihkan controller.
class LoadingStateWidget extends StatefulWidget {
  final String? cityName;

  const LoadingStateWidget({super.key, this.cityName});

  @override
  State<LoadingStateWidget> createState() => _LoadingStateWidgetState();
}

class _LoadingStateWidgetState extends State<LoadingStateWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final label =
        (widget.cityName != null && widget.cityName!.trim().isNotEmpty)
        ? 'Memuat kualitas udara ${widget.cityName!.trim()}...'
        : 'Mengambil Data Kualitas Udara...';

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, _) {
          final pulse = reduceMotion
              ? 0.55
              : (0.40 + (_pulseController.value * 0.45));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kartu Skeleton Hero AQI + Status Memuat
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(24),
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
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            valueColor: AlwaysStoppedAnimation<Color>(c.accent),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Menyinkronkan indeks AQI, cuaca, dan prakiraan 24 jam',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ShimmerBar(
                          width: 110,
                          height: 52,
                          radius: 14,
                          opacity: pulse,
                          colors: c,
                        ),
                        _ShimmerBar(
                          width: 60,
                          height: 60,
                          radius: 999,
                          opacity: pulse,
                          colors: c,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _ShimmerBar(
                      width: double.infinity,
                      height: 10,
                      radius: 999,
                      opacity: pulse,
                      colors: c,
                    ),
                    const SizedBox(height: 16),
                    _ShimmerBar(
                      width: double.infinity,
                      height: 42,
                      radius: 12,
                      opacity: pulse,
                      colors: c,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Skeleton Prakiraan 24 Jam
              _SkeletonCard(height: 148, opacity: pulse, colors: c),
              const SizedBox(height: 16),

              // Skeleton Grid Bento Polutan
              Row(
                children: [
                  Expanded(
                    child: _SkeletonCard(
                      height: 126,
                      opacity: pulse,
                      colors: c,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SkeletonCard(
                      height: 126,
                      opacity: pulse,
                      colors: c,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ShimmerBar extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final double opacity;
  final AppColors colors;

  const _ShimmerBar({
    required this.width,
    required this.height,
    required this.radius,
    required this.opacity,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.surfaceAlt,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double height;
  final double opacity;
  final AppColors colors;

  const _SkeletonCard({
    required this.height,
    required this.opacity,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ShimmerBar(
            width: 130,
            height: 14,
            radius: 6,
            opacity: opacity,
            colors: colors,
          ),
          _ShimmerBar(
            width: double.infinity,
            height: height * 0.42,
            radius: 12,
            opacity: opacity,
            colors: colors,
          ),
        ],
      ),
    );
  }
}
