import '../../../core/utils/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/theme/app_theme.dart';

final _newsCategoryFilterProvider = StateProvider<String>((ref) => 'All');

const _newsCategories = ['All', 'Culture', 'Education', 'Economy', 'Events', 'Infrastructure'];

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final state = ref.watch(newsProvider);
    final page = ref.watch(newsPageProvider);
    final categoryFilter = ref.watch(_newsCategoryFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: Text(l.woredaNews)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(newsProvider),
        child: state.when(
          loading: () => Center(child: CircularProgressIndicator(color: primary)),
          error: (e, _) => Center(
            child: Text('Error: $e',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
          data: (result) {
            if (result.failure != null) {
              return Center(child: Text(context.l.error(result.failure!.message)));
            }
            final allItems = result.data?.items ?? [];
            if (allItems.isEmpty) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Opacity(opacity: 0.6, child: Text('🏛️', style: TextStyle(fontSize: 48))),
                  const SizedBox(height: 16),
                  Text(l.noNewsYet, style: Theme.of(context).textTheme.bodyMedium),
                ]),
              );
            }
            final items = categoryFilter == 'All'
                ? allItems
                : allItems
                    .where((n) => n.category.toLowerCase() == categoryFilter.toLowerCase())
                    .toList();
            return Column(
              children: [
                _CategoryFilterBar(
                  selected: categoryFilter,
                  onSelect: (c) => ref.read(_newsCategoryFilterProvider.notifier).state = c,
                  isDark: isDark,
                ),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            const Opacity(opacity: 0.6, child: Text('📰', style: TextStyle(fontSize: 48))),
                            const SizedBox(height: 16),
                            Text(l.noNewsYet, style: Theme.of(context).textTheme.bodyMedium),
                          ]),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(0, 12, 0,
                              MediaQuery.viewPaddingOf(context).bottom + 80 + 24),
                          itemCount: items.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                            indent: 16,
                            endIndent: 16,
                          ),
                          itemBuilder: (_, i) =>
                              i == 0 ? _FeaturedCard(items[i]) : _NewsListTile(items[i]),
                        ),
                ),
                _PaginationBar(
                  page: page,
                  hasNext: result.data?.hasNextPage ?? false,
                  ref: ref,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Category filter bar ────────────────────────────────────────────────────
class _CategoryFilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  final bool isDark;
  const _CategoryFilterBar(
      {required this.selected, required this.onSelect, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final inactiveBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final inactiveText =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        itemCount: _newsCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _newsCategories[i];
          final active = cat == selected;
          return GestureDetector(
            onTap: () => onSelect(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.primary : inactiveBorder,
                  width: active ? 1.3 : 1,
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  color: active ? AppColors.darkBg : inactiveText,
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Featured card — full-width image with gradient overlay (bolt style) ────
class _FeaturedCard extends StatelessWidget {
  final NewsEntity article;
  const _FeaturedCard(this.article);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final catColor = AppColors.categoryColor(article.category);

    return GestureDetector(
      onTap: () => context.push('/news/detail', extra: article),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  article.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: article.imageUrl!,
                          height: 260,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            height: 260,
                            color: catColor.withValues(alpha: 0.08),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            height: 260,
                            color: catColor.withValues(alpha: 0.12),
                            child: Icon(Icons.newspaper_outlined,
                                color: catColor.withValues(alpha: 0.4), size: 48),
                          ),
                        )
                      : Container(
                          height: 260,
                          color: catColor.withValues(alpha: 0.12),
                          child: Icon(Icons.newspaper_outlined,
                              color: catColor.withValues(alpha: 0.4), size: 48),
                        ),
                  // Gradient scrim
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.78),
                          ],
                          stops: const [0.3, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Category badge top-left
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: catColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        article.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  // Title + date at bottom
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'Playfair Display',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.access_time_rounded,
                                color: Colors.white60, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d, y').format(article.timestamp),
                              style: const TextStyle(color: Colors.white60, fontSize: 11),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(article.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.bodyMedium),
            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Compact list tile — card with right thumbnail ──────────────────────────
class _NewsListTile extends StatelessWidget {
  final NewsEntity article;
  const _NewsListTile(this.article);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final catColor = AppColors.categoryColor(article.category);
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return GestureDetector(
      onTap: () => context.push('/news/detail', extra: article),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(color: catColor, width: 3),
              top: BorderSide(color: border),
              right: BorderSide(color: border),
              bottom: BorderSide(color: border),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Chip(label: article.category, color: catColor),
                    const SizedBox(height: 6),
                    Text(article.title,
                        style: tt.titleMedium?.copyWith(height: 1.35),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.access_time_rounded,
                          size: 11, color: AppColors.darkTextMuted),
                      const SizedBox(width: 3),
                      Text(DateFormat('MMM d, y').format(article.timestamp),
                          style: tt.bodySmall),
                    ]),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: article.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: article.imageUrl!,
                        width: 88,
                        height: 88,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: 88,
                          height: 88,
                          color: catColor.withValues(alpha: 0.08),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: 88,
                          height: 88,
                          color: catColor.withValues(alpha: 0.1),
                          child: Icon(Icons.newspaper_outlined,
                              color: catColor.withValues(alpha: 0.4), size: 28),
                        ),
                      )
                    : Container(
                        width: 88,
                        height: 88,
                        color: catColor.withValues(alpha: 0.1),
                        child: Icon(Icons.newspaper_outlined,
                            color: catColor.withValues(alpha: 0.4), size: 28),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Category chip ──────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5),
        ),
      );
}

// ── Page-turn arrow ────────────────────────────────────────────────────────
class _PageArrow extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  const _PageArrow({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: enabled ? AppColors.primary : border),
        ),
        child: Icon(icon, size: 20, color: enabled ? AppColors.primary : muted),
      ),
    );
  }
}

// ── Pagination ─────────────────────────────────────────────────────────────
class _PaginationBar extends StatelessWidget {
  final int page;
  final bool hasNext;
  final WidgetRef ref;
  const _PaginationBar({required this.page, required this.hasNext, required this.ref});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.viewPaddingOf(context).bottom + 80 + 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
            top: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _PageArrow(
            icon: Icons.chevron_left_rounded,
            enabled: page > 1,
            onTap: () => ref.read(newsPageProvider.notifier).state--,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            ),
            child: Text(context.l.page(page), style: tt.labelLarge),
          ),
          _PageArrow(
            icon: Icons.chevron_right_rounded,
            enabled: hasNext,
            onTap: () => ref.read(newsPageProvider.notifier).state++,
          ),
        ],
      ),
    );
  }
}
