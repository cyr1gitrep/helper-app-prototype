import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/widgets/track/timeline_entry.dart';

class BookingModel {
  final String id;
  final String customerId;
  final String helperId;
  final String categoryId;
  final String serviceDescription;
  final DateTime scheduledAt;
  final double estimatedHours;
  final double totalAmount;
  final double platformFee;
  final TimelineEntryStatus status;
  final String paymentStatus;
  final String address;
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.helperId,
    required this.categoryId,
    required this.serviceDescription,
    required this.scheduledAt,
    required this.estimatedHours,
    required this.totalAmount,
    required this.platformFee,
    required this.status,
    required this.paymentStatus,
    required this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    TimelineEntryStatus parseStatus(String? statusStr) {
      switch (statusStr) {
        case 'accepted': return TimelineEntryStatus.accepted;
        case 'in_progress': return TimelineEntryStatus.inProgress;
        case 'completed': return TimelineEntryStatus.completed;
        case 'cancelled': return TimelineEntryStatus.cancelled;
        case 'paid': return TimelineEntryStatus.paid;
        case 'review_left': return TimelineEntryStatus.reviewLeft;
        default: return TimelineEntryStatus.pending;
      }
    }

    return BookingModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      helperId: data['helperId'] ?? '',
      categoryId: data['categoryId'] ?? '',
      serviceDescription: data['serviceDescription'] ?? '',
      scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estimatedHours: (data['estimatedHours'] ?? 0.0).toDouble(),
      totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
      platformFee: (data['platformFee'] ?? 0.0).toDouble(),
      status: parseStatus(data['status']),
      paymentStatus: data['paymentStatus'] ?? 'unpaid',
      address: data['address'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    String formatStatus(TimelineEntryStatus s) {
      switch (s) {
        case TimelineEntryStatus.pending: return 'pending';
        case TimelineEntryStatus.accepted: return 'accepted';
        case TimelineEntryStatus.inProgress: return 'in_progress';
        case TimelineEntryStatus.completed: return 'completed';
        case TimelineEntryStatus.cancelled: return 'cancelled';
        case TimelineEntryStatus.paid: return 'paid';
        case TimelineEntryStatus.reviewLeft: return 'review_left';
      }
    }

    return {
      'customerId': customerId,
      'helperId': helperId,
      'categoryId': categoryId,
      'serviceDescription': serviceDescription,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'estimatedHours': estimatedHours,
      'totalAmount': totalAmount,
      'platformFee': platformFee,
      'status': formatStatus(status),
      'paymentStatus': paymentStatus,
      'address': address,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
