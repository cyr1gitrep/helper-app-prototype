import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking_model.dart';
import '../../../../core/widgets/track/timeline_entry.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(FirebaseFirestore.instance);
});

final bookingStatusLogProvider = StreamProvider.family<List<TimelineEntry>, String>((ref, bookingId) {
  return ref.watch(bookingRepositoryProvider).streamBookingLog(bookingId);
});

final helperActiveBookingsProvider = StreamProvider.family<List<BookingModel>, String>((ref, helperId) {
  return ref.watch(bookingRepositoryProvider).streamActiveBookingsForHelper(helperId);
});

final bookingStreamProvider = StreamProvider.family<BookingModel, String>((ref, bookingId) {
  return ref.watch(bookingRepositoryProvider).streamBooking(bookingId);
});

final customerBookingsProvider = StreamProvider.family<List<BookingModel>, String>((ref, customerId) {
  return ref.watch(bookingRepositoryProvider).streamBookingsForCustomer(customerId);
});

final helperBookingsProvider = StreamProvider.family<List<BookingModel>, String>((ref, helperId) {
  return ref.watch(bookingRepositoryProvider).streamBookingsForHelper(helperId);
});

class BookingDraftNotifier extends Notifier<BookingDraft> {
  @override
  BookingDraft build() => BookingDraft();

  void updateDraft(BookingDraft draft) => state = draft;
}

final bookingDraftProvider = NotifierProvider<BookingDraftNotifier, BookingDraft>(() {
  return BookingDraftNotifier();
});


class BookingRepository {
  final FirebaseFirestore _firestore;

  BookingRepository(this._firestore);

  Future<String> createBooking(BookingModel booking) async {
    final bookingData = booking.toMap();
    bookingData['createdAt'] = FieldValue.serverTimestamp();
    bookingData['updatedAt'] = FieldValue.serverTimestamp();

    final docRef = await _firestore.collection('bookings').add(bookingData);
    
    // Add initial status log entry
    await docRef.collection('statusLog').add({
      'status': 'pending',
      'actor': 'customer',
      'note': 'Booking requested',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  Stream<List<TimelineEntry>> streamBookingLog(String bookingId) {
    return _firestore
        .collection('bookings')
        .doc(bookingId)
        .collection('statusLog')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        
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

        final status = parseStatus(data['status']);
        final createdAt = (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        
        // Define titles and descriptions based on status
        String title = 'Status Updated';
        String description = data['note'] ?? '';
        
        switch (status) {
          case TimelineEntryStatus.pending:
            title = 'Booking Requested';
            if (description.isEmpty) description = 'You requested a service.';
            break;
          case TimelineEntryStatus.accepted:
            title = 'Booking Accepted';
            if (description.isEmpty) description = 'The helper accepted your request.';
            break;
          case TimelineEntryStatus.inProgress:
            title = 'Job Started';
            if (description.isEmpty) description = 'The helper has started the job.';
            break;
          case TimelineEntryStatus.completed:
            title = 'Job Completed';
            if (description.isEmpty) description = 'The job is marked as completed.';
            break;
          case TimelineEntryStatus.cancelled:
            title = 'Booking Cancelled';
            if (description.isEmpty) description = 'The booking was cancelled.';
            break;
          case TimelineEntryStatus.paid:
            title = 'Payment Received';
            if (description.isEmpty) description = 'Payment was successful.';
            break;
          case TimelineEntryStatus.reviewLeft:
            title = 'Review Left';
            if (description.isEmpty) description = 'A review was submitted.';
            break;
        }

        return TimelineEntry(
          id: doc.id,
          timestamp: createdAt,
          title: title,
          description: description,
          status: status,
          actor: data['actor'] ?? 'system',
        );
      }).toList();
    });
  }

  Stream<List<BookingModel>> streamActiveBookingsForHelper(String helperId) {
    return _firestore
        .collection('bookings')
        .where('helperId', isEqualTo: helperId)
        .where('status', whereIn: ['pending', 'accepted', 'in_progress'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  Future<void> updateBookingStatus(String bookingId, TimelineEntryStatus status, String actor, String note) async {
    String statusStr = 'pending';
    switch (status) {
      case TimelineEntryStatus.accepted: statusStr = 'accepted'; break;
      case TimelineEntryStatus.inProgress: statusStr = 'in_progress'; break;
      case TimelineEntryStatus.completed: statusStr = 'completed'; break;
      case TimelineEntryStatus.cancelled: statusStr = 'cancelled'; break;
      case TimelineEntryStatus.paid: statusStr = 'paid'; break;
      case TimelineEntryStatus.reviewLeft: statusStr = 'review_left'; break;
      default: break;
    }

    await _firestore.collection('bookings').doc(bookingId).update({
      'status': statusStr,
    });

    await _firestore.collection('bookings').doc(bookingId).collection('statusLog').add({
      'status': statusStr,
      'actor': actor,
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<BookingModel> streamBooking(String bookingId) {
    return _firestore
        .collection('bookings')
        .doc(bookingId)
        .snapshots()
        .map((doc) => BookingModel.fromFirestore(doc));
  }

  Stream<List<BookingModel>> streamBookingsForCustomer(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  Stream<List<BookingModel>> streamBookingsForHelper(String helperId) {
    return _firestore
        .collection('bookings')
        .where('helperId', isEqualTo: helperId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  Future<void> submitReview(String bookingId, String helperId, double rating, String comment) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    // [M-3] Guard: session must still be active when review is submitted.
    if (currentUser == null) {
      throw Exception('You must be signed in to leave a review.');
    }

    // [M-4] Compound document ID prevents duplicate reviews per booking per user.
    final reviewDocId = '${bookingId}_${currentUser.uid}';
    final reviewRef = _firestore.collection('reviews').doc(reviewDocId);

    await reviewRef.set({
      'id': reviewDocId,
      'bookingId': bookingId,
      'helperId': helperId,
      'reviewerId': currentUser.uid,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
      // [M-3] Use the real display name, fall back to email, then a generic label.
      'reviewerName': currentUser.displayName ?? currentUser.email ?? 'Customer',
    });

    await updateBookingStatus(
      bookingId,
      TimelineEntryStatus.reviewLeft,
      'customer',
      'Customer left a ${rating.toInt()}-star review.',
    );
  }
}

class BookingDraft {
  final String description;
  final double hours;
  final DateTime? scheduledAt;
  final String address;

  BookingDraft({
    this.description = '',
    this.hours = 2.0,
    this.scheduledAt,
    this.address = '',
  });

  BookingDraft copyWith({
    String? description,
    double? hours,
    DateTime? scheduledAt,
    String? address,
  }) {
    return BookingDraft(
      description: description ?? this.description,
      hours: hours ?? this.hours,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      address: address ?? this.address,
    );
  }
}
