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

    final Color tone = isNotFound ? c.warning : c.danger;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.border),
              boxShadow: [
                BoxShadow(
                  color: c.shadow,
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: tone, size: 34),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text(
                      'Coba Lagi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                if (isNotFound && onSelectSuggestedCity != null) ...[
                  const SizedBox(height: 20),
                  Divider(height: 1, color: c.border),
                  const SizedBox(height: 14),
                  Text(
                    'Atau pilih kota populer:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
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
                          avatar: Icon(
                            Icons.location_on_rounded,
                            size: 15,
                            color: c.accent,
                          ),
                          label: Text(
                            city,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          backgroundColor: c.surfaceAlt,
                          side: BorderSide(color: c.border),
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onPressed: () => onSelectSuggestedCity!(city),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
