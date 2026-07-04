enum TimelineEntryStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
  paid,
  reviewLeft;

  String get label {
    switch (this) {
      case TimelineEntryStatus.pending:
        return 'Pending';
      case TimelineEntryStatus.accepted:
        return 'Accepted';
      case TimelineEntryStatus.inProgress:
        return 'In Progress';
      case TimelineEntryStatus.completed:
        return 'Completed';
      case TimelineEntryStatus.cancelled:
        return 'Cancelled';
      case TimelineEntryStatus.paid:
        return 'Paid';
      case TimelineEntryStatus.reviewLeft:
        return 'Review Left';
    }
  }
}

class TimelineEntry {
  final String id;
  final DateTime timestamp;
  final String title;
  final String? description;
  final TimelineEntryStatus status;
  final String? actor; // 'customer' | 'helper' | 'system'
  final Map<String, String>? meta;

  const TimelineEntry({
    required this.id,
    required this.timestamp,
    required this.title,
    this.description,
    required this.status,
    this.actor,
    this.meta,
  });
}
