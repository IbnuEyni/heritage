import '../../../core/utils/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/theme/app_theme.dart';

class HeritageScreen extends ConsumerWidget {
  const HeritageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final state = ref.watch(heritageProvider);
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(heritageProvider),
        child: state.when(
          loading: () =>
              Center(child: CircularProgressIndicator(color: primary)),
          error: (e, _) => _ErrorState(
            message: e.toString(),
            onRetry: () => ref.invalidate(heritageProvider),
          ),
          data: (result) {
            if (result.failure != null) {
              return _ErrorState(
                message: result.failure!.message,
                onRetry: () => ref.invalidate(heritageProvider),
              );
            }
            final articles = result.data ?? [];
            if (articles.isEmpty) return const _EmptyState();
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return CustomScrollView(
              slivers: [
                // ── Rich SliverAppBar ─────────────────────────────
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  stretch: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
                  surfaceTintColor: Colors.transparent,
                  scrolledUnderElevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: _HeritageAppBarBg(isDark: isDark, articleCount: articles.length),
                  ),
                  title: Text(
                    l.heritageTimeline,
                    style: TextStyle(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      fontFamily: 'Playfair Display',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  titleSpacing: 16,
                ),
                // ── Intro banner ──────────────────────────────────
                SliverToBoxAdapter(
                  child: _HeritageBanner(articleCount: articles.length),
                ),
                // ── Timeline label ────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: Row(
                      children: [
                        Text('Timeline',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Spacer(),
                        Text('${articles.length} eras',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                // ── Timeline items ────────────────────────────────
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _TimelineItem(
                      article: articles[i],
                      isLast: i == articles.length - 1,
                    ),
                    childCount: articles.length,
                  ),
                ),
                // ── Read section — horizontal article cards ───────
                SliverToBoxAdapter(
                  child: _ReadSection(articles: articles),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.viewPaddingOf(context).bottom + 80 + 24,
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

// ── Heritage AppBar background ──────────────────────────────────────
class _HeritageAppBarBg extends StatelessWidget {
  final bool isDark;
  final int articleCount;
  const _HeritageAppBarBg({required this.isDark, required this.articleCount});

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF1C1710), Color(0xFF2A1D08), Color(0xFF3A2A10)]
                  : [AppColors.parchment, const Color(0xFFE8D5B0), AppColors.lightBg],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        // Bottom content
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          top: topPad + kToolbarHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.terracotta.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.terracotta.withValues(alpha: 0.35)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Text(
                    'EST. 1300s · ETHIOPIAN HIGHLANDS',
                    style: TextStyle(
                      color: AppColors.terracotta,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              Text(
                'Seven Centuries\nin the Highlands',
                style: TextStyle(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  fontFamily: 'Playfair Display',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Row(children: [
                _AppBarStatPill(value: '$articleCount', label: 'Eras'),
                const SizedBox(width: 8),
                const _AppBarStatPill(value: '700+', label: 'Years'),
                const SizedBox(width: 8),
                const _AppBarStatPill(value: 'Affoo', label: 'Language'),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppBarStatPill extends StatelessWidget {
  final String value, label;
  const _AppBarStatPill({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$value ',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(
              text: label,
              style: TextStyle(
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final HeritageEntity article;
  final bool isLast;
  const _TimelineItem({required this.article, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 22,
                  height: 22,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    border: Border.all(
                      color: AppColors.terracotta,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.terracotta.withValues(alpha: 0.35),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(width: 1.5, color: lineColor),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _ArticleCard(article: article)),
        ],
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  final HeritageEntity article;
  const _ArticleCard({required this.article});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return GestureDetector(
      onTap: () => context.push('/heritage/detail', extra: article),
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl != null)
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(13)),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: article.imageUrl!,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        height: 160,
                        color: primary.withValues(alpha: 0.06),
                        child: Icon(Icons.image_outlined,
                            color: primary.withValues(alpha: 0.2), size: 32),
                      ),
                      errorWidget: (_, __, ___) => const SizedBox.shrink(),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 70,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.primary.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.terracotta.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: AppColors.terracotta.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      article.era.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.terracotta,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(article.title,
                      style: tt.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700, height: 1.3)),
                  const SizedBox(height: 8),
                  Text(article.content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodyMedium?.copyWith(height: 1.55)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(l.readMore,
                          style: TextStyle(
                            color: primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: primary.withValues(alpha: 0.4),
                          )),
                      const SizedBox(width: 5),
                      Text('→',
                          style: TextStyle(
                              color: primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Heritage intro banner ─────────────────────────────────────────────────
class _HeritageBanner extends StatelessWidget {
  final int articleCount;
  const _HeritageBanner({required this.articleCount});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1C1710), const Color(0xFF2A1D08)]
              : [AppColors.parchment, AppColors.lightBg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.terracotta.withValues(alpha: isDark ? 0.35 : 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.terracotta.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.terracotta.withValues(alpha: 0.35)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text(
                  'EST. 1300s · ETHIOPIAN HIGHLANDS',
                  style: TextStyle(
                    color: AppColors.terracotta,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Text(
            'Seven Centuries\nin the Highlands',
            style: tt.displayMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'The Kebena people trace their history through oral tradition, genealogy, and the landscape of the Ethiopian highlands.',
            style: tt.bodyMedium?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 14),
          Row(children: [
            _StatPill(value: '$articleCount', label: 'Eras'),
            const SizedBox(width: 12),
            _StatPill(value: '700+', label: 'Years'),
            const SizedBox(width: 12),
            _StatPill(value: 'Affoo', label: 'Language'),
          ]),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String value, label;
  const _StatPill({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              )),
          Text(label,
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
                fontSize: 10,
              )),
        ],
      ),
    );
  }
}

// ── Read section — horizontal article cards ────────────────────────────────
class _ReadSection extends StatelessWidget {
  final List<HeritageEntity> articles;
  const _ReadSection({required this.articles});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Read', style: tt.titleMedium),
                    Text('Heritage articles',
                        style: tt.bodySmall?.copyWith(
                            color: (tt.bodySmall?.color ?? AppColors.darkTextMuted)
                                .withValues(alpha: 0.7))),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: articles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _ArticleHCard(articles[i]),
          ),
        ),
      ],
    );
  }
}

class _ArticleHCard extends StatelessWidget {
  final HeritageEntity article;
  const _ArticleHCard(this.article);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return GestureDetector(
      onTap: () => context.push('/heritage/detail', extra: article),
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                article.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: article.imageUrl!,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          height: 120,
                          color: AppColors.terracotta.withValues(alpha: 0.08),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          height: 120,
                          color: AppColors.terracotta.withValues(alpha: 0.1),
                          child: const Icon(Icons.image_outlined,
                              color: AppColors.terracotta, size: 32),
                        ),
                      )
                    : Container(
                        height: 120,
                        color: AppColors.terracotta.withValues(alpha: 0.1),
                        child: const Icon(Icons.account_balance_outlined,
                            color: AppColors.terracotta, size: 32),
                      ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.terracotta,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      article.era.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700, height: 1.25),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        article.content,
                        style: tt.bodySmall?.copyWith(height: 1.45),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(children: [
                      Text('Read more',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(width: 3),
                      const Icon(Icons.arrow_forward_rounded,
                          color: AppColors.primary, size: 11),
                    ]),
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

// ── Empty state ────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Opacity(
              opacity: 0.6, child: Text('🏛️', style: TextStyle(fontSize: 52))),
          const SizedBox(height: 16),
          Text(l.noHeritageArticles,
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.error(message),
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: Text(l.retry)),
          ],
        ),
      ),
    );
  }
}
