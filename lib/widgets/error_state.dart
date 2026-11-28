import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ErrorStateWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;
  final ValueChanged<String>? onSelectSuggestedCity;

  const ErrorStateWidget({
    super.key,
    required this.errorMessage,
    required this.onRetry,
    this.onSelectSuggestedCity,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lower = errorMessage.toLowerCase();
    final isOffline =
        lower.contains('internet') ||
        lower.contains('timeout') ||
        lower.contains('jaringan');
    final isNotFound = lower.contains('tidak ditemukan');

    final IconData icon = isOffline
        ? Icons.wifi_off_rounded
        : (isNotFound
              ? Icons.location_off_rounded
              : Icons.error_outline_rounded);

    final String title = isOffline
        ? 'Koneksi Bermasalah'
        : (isNotFound ? 'Kota Tidak Ditemukan' : 'Gagal Memuat Data');

    final titleColor = isDark
        ? const Color(0xFFFCA5A5)
        : const Color(0xFF991B1B);
    final bodyColor = isDark ? const Color(0xFFFECACA) : Colors.red.shade900;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.red.shade900.withValues(alpha: 0.18)
                : Colors.red.shade50.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? Colors.red.shade800.withValues(alpha: 0.6)
                  : Colors.red.shade200,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.red.shade900.withValues(alpha: 0.4)
                      : Colors.red.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: isDark ? Colors.red.shade300 : Colors.red.shade700,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: bodyColor,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
              if (isNotFound && onSelectSuggestedCity != null) ...[
                const SizedBox(height: 18),
                Text(
                  'Atau pilih kota populer:',
                  style: TextStyle(fontSize: 12, color: c.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final city in const [
                      'Makassar',
                      'Jakarta',
                      'Surabaya',
                      'Bandung',
                    ])
                      ActionChip(
                        label: Text(city, style: const TextStyle(fontSize: 12)),
                        backgroundColor: c.surface,
                        side: BorderSide(color: c.border),
                        onPressed: () => onSelectSuggestedCity!(city),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
