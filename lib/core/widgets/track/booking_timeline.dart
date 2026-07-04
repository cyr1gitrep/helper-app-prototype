import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'timeline_entry.dart';
import 'timeline_entry_widget.dart';

class BookingTimeline extends StatelessWidget {
  final List<TimelineEntry> entries;

  const BookingTimeline({
    super.key,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: const Text(
            'No tracking events available yet.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    final sortedEntries = List<TimelineEntry>.from(entries)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedEntries.length,
      itemBuilder: (context, index) {
        return TimelineEntryWidget(
          entry: sortedEntries[index],
          isLast: index == sortedEntries.length - 1,
        );
      },
    );
  }
}
