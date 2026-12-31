import '../../../core/utils/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// Filter by part-of-speech category on the dictionary list. `null` = all.
final dictionaryCategoryFilterProvider = StateProvider<String?>((ref) => null);

class DictionaryScreen extends ConsumerWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final query = ref.watch(searchQueryProvider);
    final categoryFilter = ref.watch(dictionaryCategoryFilterProvider);
    final state = ref.watch(dictionaryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final scheme = Theme.of(context).colorScheme;

    // surface colors driven by theme
    final searchFill = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final searchBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final hintColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final iconColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final divColor = isDark ? AppColors.darkDivider : AppColors.lightDivider;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.affooDictionary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: l.searchHint,
                hintStyle: TextStyle(color: hintColor, fontSize: 14),
                prefixIcon:
                    Icon(Icons.search_rounded, color: iconColor, size: 20),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            color: iconColor, size: 18),
                        onPressed: () =>
                            ref.read(searchQueryProvider.notifier).state = '',
                      )
                    : null,
                filled: true,
                fillColor: searchFill,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: searchBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: searchBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primary, width: 1.5),
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dictionaryProvider),
        child: state.when(
          loading: () =>
              Center(child: CircularProgressIndicator(color: primary)),
          error: (e, _) => Center(
            child: Text('Error: $e', style: TextStyle(color: scheme.error)),
          ),
          data: (result) {
            if (result.failure != null) {
              return Center(
                child: Text(context.l.error(result.failure!.message),
                    style: TextStyle(color: scheme.error)),
              );
            }
            final allEntries = result.data ?? [];
            if (allEntries.isEmpty && query.trim().isNotEmpty) {
              return _NoResults(query: query, l: l);
            }
            if (allEntries.isEmpty) {
              return _EmptyLibrary(l: l);
            }
            final categories = allEntries
                .map((e) => e.category)
                .whereType<String>()
                .toSet()
                .toList()
              ..sort();
            final entries = categoryFilter == null
                ? allEntries
                : allEntries
                    .where((e) => e.category == categoryFilter)
                    .toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (categories.isNotEmpty)
                  _CategoryFilterBar(
                    categories: categories,
                    selected: categoryFilter,
                    onSelect: (c) => ref
                        .read(dictionaryCategoryFilterProvider.notifier)
                        .state = c,
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                  child: Text(
                    query.trim().isEmpty
                        ? l.wordsInLibrary(entries.length)
                        : l.searchResults(entries.length, query),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: entries.isEmpty
                      ? _NoResults(query: query, l: l)
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                              16,
                              8,
                              16,
                              MediaQuery.viewPaddingOf(context).bottom +
                                  80 +
                                  24),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) =>
                              Divider(height: 1, color: divColor),
                          itemBuilder: (_, i) => _WordTile(entries[i]),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Part-of-speech filter pills ─────────────────────────────────────────────
class _CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelect;

  const _CategoryFilterBar({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveBorder =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final inactiveText =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    Widget pill(String? value, String label) {
      final sel = selected == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: () => onSelect(sel ? null : value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: sel
                  ? AppColors.terracotta.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: sel ? AppColors.terracotta : inactiveBorder,
                width: sel ? 1.3 : 1,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: sel ? AppColors.terracotta : inactiveText,
                fontSize: 12,
                fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        children: [
          pill(null, 'All'),
          ...categories.map((c) => pill(c, c)),
        ],
      ),
    );
  }
}

// ── Word tile ──────────────────────────────────────────────────────────────
class _WordTile extends StatelessWidget {
  final DictionaryEntity entry;
  const _WordTile(this.entry);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;

    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return GestureDetector(
      onTap: () => context.push('/word-detail', extra: entry),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // left accent bar
            Container(
              width: 3,
              height: 58,
              margin: const EdgeInsets.only(right: 14),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // kebena word + category badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          entry.kebenaWord,
                          style: tt.displaySmall?.copyWith(
                            color: primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      if (entry.category != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.terracotta.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: AppColors.terracotta
                                    .withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            entry.category!.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.terracotta,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                      height: 1,
                      width: 36,
                      color: primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 8),

                  // amharic
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🇪🇹 ', style: TextStyle(fontSize: 13)),
                      Expanded(
                        child: Text(
                          entry.amharicTranslation,
                          style: AppTheme.ethiopic(
                            color: textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // english
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🇬🇧 ', style: TextStyle(fontSize: 13)),
                      Expanded(
                        child: Text(
                          entry.englishTranslation,
                          style: tt.bodyMedium?.copyWith(color: textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // chevron
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: Icon(Icons.chevron_right_rounded,
                  color: primary.withValues(alpha: 0.4), size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty states ───────────────────────────────────────────────────────────
class _NoResults extends StatelessWidget {
  final String query;
  final AppLocalizations l;
  const _NoResults({required this.query, required this.l});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 52, color: primary.withValues(alpha: 0.25)),
            const SizedBox(height: 16),
            Text(l.noResultsFor(query), style: tt.titleMedium),
            const SizedBox(height: 6),
            Text(l.tryDifferentSpelling,
                style: tt.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  final AppLocalizations l;
  const _EmptyLibrary({required this.l});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Opacity(
              opacity: 0.6, child: Text('📜', style: TextStyle(fontSize: 48))),
          const SizedBox(height: 16),
          Text(l.dictionaryEmpty, style: tt.titleMedium),
          const SizedBox(height: 6),
          Text(l.wordsWillAppear, style: tt.bodyMedium),
        ],
      ),
    );
  }
}
