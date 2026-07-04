import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../glass/glass_card.dart';
import 'timeline_entry.dart';
import 'timeline_entry_badge.dart';

class TimelineEntryWidget extends StatelessWidget {
  final TimelineEntry entry;
  final bool isLast;

  const TimelineEntryWidget({
    super.key,
    required this.entry,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    switch (entry.status) {
      case TimelineEntryStatus.pending:
        dotColor = AppColors.warning;
        break;
      case TimelineEntryStatus.accepted:
        dotColor = AppColors.primary;
        break;
      case TimelineEntryStatus.inProgress:
        dotColor = AppColors.secondary;
        break;
      case TimelineEntryStatus.completed:
        dotColor = AppColors.success;
        break;
      case TimelineEntryStatus.cancelled:
        dotColor = AppColors.danger;
        break;
      case TimelineEntryStatus.paid:
        dotColor = Colors.teal;
        break;
      case TimelineEntryStatus.reviewLeft:
        dotColor = Colors.purple;
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side node & line
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: dotColor.withValues(alpha: 0.4),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.gradientA,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Right side details inside GlassCard
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TimelineEntryBadge(status: entry.status),
                      ],
                    ),
                    if (entry.description != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        entry.description!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      _formatDate(entry.timestamp),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
