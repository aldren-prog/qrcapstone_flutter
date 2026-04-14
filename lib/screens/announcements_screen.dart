import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class _AnnouncementItem {
  const _AnnouncementItem({
    required this.title,
    required this.dateLabel,
    required this.body,
    this.highlight = false,
  });

  final String title;
  final String dateLabel;
  final String body;
  final bool highlight;
}

/// Prototype list of establishment announcements (replace with Firebase later).
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  static const _items = <_AnnouncementItem>[
    _AnnouncementItem(
      title: 'Free General Consultation',
      dateLabel: 'Apr 14 — Apr 30',
      body:
          'Limited slots for free general consultation at General OPD. Walk-ins may be subject to queue availability.',
      highlight: true,
    ),
    _AnnouncementItem(
      title: 'Free Medicine Assistance (PWD & Seniors)',
      dateLabel: 'Every Friday',
      body:
          'Bring a valid ID and priority card (if applicable). Medicines are subject to stock availability.',
      highlight: true,
    ),
    _AnnouncementItem(
      title: 'Dental Checkup Promo',
      dateLabel: 'Until supplies last',
      body:
          'Discounted dental checkups for new patients. Book through the app to reserve your slot.',
    ),
    _AnnouncementItem(
      title: 'Holiday Schedule Notice',
      dateLabel: 'Apr 18',
      body:
          'Selected departments may operate on reduced hours. Please check the reception desk for updates.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.mintBackground,
      appBar: AppBar(
        backgroundColor: AppColors.mintBackground,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: AppColors.textDark,
        ),
        centerTitle: true,
        title: Text(
          'Announcements',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        itemCount: _items.length,
        separatorBuilder: (context, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final a = _items[index];
          return Container(
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 6,
                      child: ColoredBox(
                        color: a.highlight
                            ? AppColors.primaryGreen
                            : AppColors.vibrantGreen,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    a.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textDark,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                                if (a.highlight) ...[
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.vibrantGreen
                                          .withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'FEATURED',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.navBarIcon,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.event_rounded,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    a.dateLabel,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              a.body,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textDark,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
