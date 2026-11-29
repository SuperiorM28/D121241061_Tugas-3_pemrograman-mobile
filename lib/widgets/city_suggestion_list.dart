import 'package:flutter/material.dart';
import '../models/city_suggestion.dart';
import '../theme/app_theme.dart';

/// Daftar saran kota (autocomplete) mengambang di bawah kolom pencarian.
/// Menggunakan ikon vektor Material + kode ISO negara (tanpa emoji sebagai ikon UI).
class CitySuggestionList extends StatelessWidget {
  final String query;
  final List<CitySuggestion> suggestions;
  final bool isLoading;
  final bool noResult;
  final ValueChanged<CitySuggestion> onSelected;
  final ValueChanged<String>? onQuickSearch;

  const CitySuggestionList({
    super.key,
    required this.query,
    required this.suggestions,
    required this.isLoading,
    required this.noResult,
    required this.onSelected,
    this.onQuickSearch,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final visible = isLoading || suggestions.isNotEmpty || noResult;
    if (!visible) return const SizedBox.shrink();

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
        child: _buildContent(context, c),
      ),
    );
  }

  Widget _buildContent(BuildContext context, AppColors c) {
    if (isLoading && suggestions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: c.accent,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Mencari lokasi "$query"...',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (noResult) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.travel_explore_rounded,
                    size: 19,
                    color: c.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tidak ada kota yang cocok dengan "$query"',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Periksa ejaan atau pilih salah satu kota populer berikut:',
                        style: TextStyle(fontSize: 12, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (onQuickSearch != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final city in const [
                    'Makassar',
                    'Jakarta',
                    'Surabaya',
                    'Bandung',
                  ])
                    ActionChip(
                      label: Text(
                        city,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      avatar: Icon(
                        Icons.location_city_rounded,
                        size: 15,
                        color: c.accent,
                      ),
                      backgroundColor: c.surfaceAlt,
                      side: BorderSide(color: c.border),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onPressed: () => onQuickSearch!(city),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 264),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < suggestions.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.border, indent: 60),
              _SuggestionTile(
                suggestion: suggestions[i],
                query: query,
                onTap: () => onSelected(suggestions[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final CitySuggestion suggestion;
  final String query;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.suggestion,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final code = suggestion.countryCode?.trim().toUpperCase();
    final hasIso = code != null && code.length == 2;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        mouseCursor: SystemMouseCursors.click,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 19,
                    color: c.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _highlightedName(c),
                      if (suggestion.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          suggestion.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasIso) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      code,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        fontFeatures: AppTheme.tabularFigures,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Icon(Icons.north_west_rounded, size: 16, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Menebalkan bagian nama kota yang cocok dengan teks yang diketik.
  Widget _highlightedName(AppColors c) {
    final name = suggestion.name;
    final cleanQuery = query.split(',').first.trim();
    final idx = name.toLowerCase().indexOf(cleanQuery.toLowerCase());
    final base = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: c.textPrimary,
    );
    final bold = TextStyle(
      fontSize: 14,
      color: c.accent,
      fontWeight: FontWeight.w800,
    );

    if (cleanQuery.isEmpty || idx < 0) {
      return Text(
        name,
        style: base.copyWith(fontWeight: FontWeight.w700),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: base,
        children: [
          TextSpan(text: name.substring(0, idx)),
          TextSpan(
            text: name.substring(idx, idx + cleanQuery.length),
            style: bold,
          ),
          TextSpan(text: name.substring(idx + cleanQuery.length)),
        ],
      ),
    );
  }
}
