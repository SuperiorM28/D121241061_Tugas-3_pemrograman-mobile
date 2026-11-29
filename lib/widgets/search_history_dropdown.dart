import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Dropdown riwayat pencarian mengambang yang muncul saat kolom pencarian aktif
/// dan teks pencarian masih kosong. Memenuhi target sentuh >= 44dp & kontras WCAG AA.
class SearchHistoryDropdown extends StatelessWidget {
  final List<String> history;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDeleteItem;
  final VoidCallback onClearAll;

  const SearchHistoryDropdown({
    super.key,
    required this.history,
    required this.onSelect,
    required this.onDeleteItem,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();

    final c = AppColors.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: c.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header riwayat dengan tombol Hapus Semua ber-target sentuh >= 44px
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.history_rounded, size: 16, color: c.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        'Pencarian Terakhir',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.textMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: onClearAll,
                    style: TextButton.styleFrom(
                      foregroundColor: c.danger,
                      minimumSize: const Size(44, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(
                      Icons.delete_sweep_outlined,
                      size: 16,
                      color: c.danger,
                    ),
                    label: Text(
                      'Hapus Semua',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.border),

            // Daftar item riwayat
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 256),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < history.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          color: c.border.withValues(alpha: 0.65),
                          indent: 56,
                        ),
                      _HistoryTile(
                        cityName: history[i],
                        onTap: () => onSelect(history[i]),
                        onDelete: () => onDeleteItem(history[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final String cityName;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _HistoryTile({
    required this.cityName,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: onTap,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 46),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.surfaceAlt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: c.textMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            cityName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Hapus $cityName dari riwayat',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: onDelete,
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: c.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
