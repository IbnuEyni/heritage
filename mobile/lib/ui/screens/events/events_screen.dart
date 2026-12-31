import '../../../core/utils/l10n_ext.dart';
import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

final _mockEvents = [
  _EventData(
    title: 'Kebena Cultural Festival',
    description:
        'Annual celebration of Kebena heritage, traditions, music and food. Join the community for a day of cultural pride.',
    location: 'Kebena Special Woreda',
    category: 'Culture',
    start: DateTime(2025, 9, 11),
    end: DateTime(2025, 9, 12),
    time: '9:00 AM – 6:00 PM',
    color: AppColors.terracotta,
  ),
  _EventData(
    title: 'Woreda Community Meeting',
    description:
        'Quarterly community coordination and planning meeting. All residents are encouraged to attend.',
    location: 'Woreda Administration Hall',
    category: 'Governance',
    start: DateTime(2025, 8, 1, 9, 0),
    end: DateTime(2025, 8, 1, 12, 0),
    time: '9:00 AM – 12:00 PM',
    color: AppColors.secondary,
  ),
  _EventData(
    title: 'Affoo Language Workshop',
    description:
        'Interactive workshop to learn and preserve the Affoo language. Open to all ages.',
    location: 'Kebena Community Center',
    category: 'Education',
    start: DateTime(2025, 10, 5, 10, 0),
    end: DateTime(2025, 10, 5, 14, 0),
    time: '10:00 AM – 2:00 PM',
    color: AppColors.primary,
  ),
];

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.communityEvents)),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, MediaQuery.viewPaddingOf(context).bottom + 24),
        itemCount: _mockEvents.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, i) => _EventCard(_mockEvents[i]),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final _EventData event;
  const _EventCard(this.event);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image header with gradient + category badge ──────────
          Stack(
            children: [
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      event.color.withValues(alpha: isDark ? 0.55 : 0.35),
                      event.color.withValues(alpha: isDark ? 0.25 : 0.12),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(
                    _categoryIcon(event.category),
                    size: 56,
                    color: event.color.withValues(alpha: 0.45),
                  ),
                ),
              ),
              // Bottom gradient scrim for text legibility
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 80,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                ),
              ),
              // Category badge top-left
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: event.color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    event.category.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              // Date badge bottom-right
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Text(
                    DateFormat('MMM d, y').format(event.start),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Body ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title,
                    style: tt.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700, height: 1.25)),
                const SizedBox(height: 8),
                Text(event.description,
                    style: tt.bodyMedium?.copyWith(height: 1.55),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 14),

                // Meta row — time, location
                Row(
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 14, color: event.color),
                    const SizedBox(width: 5),
                    Text(event.time,
                        style: tt.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 14, color: event.color),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(event.location,
                          style: tt.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Add to calendar button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: event.color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(l.addToCalendar,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    onPressed: () => Add2Calendar.addEvent2Cal(Event(
                      title: event.title,
                      description: event.description,
                      location: event.location,
                      startDate: event.start,
                      endDate: event.end,
                    )),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category.toLowerCase()) {
      'culture' => Icons.celebration_outlined,
      'governance' => Icons.account_balance_outlined,
      'education' => Icons.school_outlined,
      'sports' => Icons.sports_outlined,
      _ => Icons.event_outlined,
    };
  }
}

class _EventData {
  final String title, description, location, category, time;
  final DateTime start, end;
  final Color color;
  const _EventData({
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    required this.start,
    required this.end,
    required this.time,
    required this.color,
  });
}
