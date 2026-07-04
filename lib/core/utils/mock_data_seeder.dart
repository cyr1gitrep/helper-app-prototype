import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

Future<void> seedMockData() async {
  if (!kDebugMode) return;

  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  try {
    debugPrint('Seeding mock data for demo...');

    // 1. Seed Categories collection
    final categories = [
      {'name': 'Cleaning', 'description': 'House cleaning and organization'},
      {'name': 'Plumbing', 'description': 'Pipe repair and installations'},
      {'name': 'Electrical', 'description': 'Fixture installation and wiring'},
      {'name': 'Gardening', 'description': 'Lawn care and landscaping'},
    ];

    for (var cat in categories) {
      await firestore.collection('categories').doc(cat['name'] as String).set(cat);
    }

    // 2. Create/Resolve Demo Customer Account
    String customerUid = 'demo_customer_id';
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: 'demo.customer@helper.app',
        password: 'Password123!',
      );
      customerUid = cred.user!.uid;
    } catch (e) {
      // If already exists, search by email in users collection
      final query = await firestore
          .collection('users')
          .where('email', isEqualTo: 'demo.customer@helper.app')
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        customerUid = query.docs.first.id;
      }
    }

    await firestore.collection('users').doc(customerUid).set({
      'uid': customerUid,
      'email': 'demo.customer@helper.app',
      'displayName': 'Demo Customer',
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 3. Create/Resolve Demo Helper Account
    String helperUid = 'demo_helper_id';
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: 'demo.helper@helper.app',
        password: 'Password123!',
      );
      helperUid = cred.user!.uid;
    } catch (e) {
      // If already exists, search by email in users collection
      final query = await firestore
          .collection('users')
          .where('email', isEqualTo: 'demo.helper@helper.app')
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        helperUid = query.docs.first.id;
      }
    }

    await firestore.collection('users').doc(helperUid).set({
      'uid': helperUid,
      'email': 'demo.helper@helper.app',
      'displayName': 'Demo Helper',
      'role': 'helper',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await firestore.collection('helpers').doc(helperUid).set({
      'displayName': 'Demo Helper',
      'photoURL': null,
      'bio': 'Professional helper with 5+ years experience in plumbing and electrical works.',
      'categories': ['Plumbing', 'Electrical'],
      'hourlyRate': 450.0,
      'isVerified': true,
      'isAvailable': true,
      'rating': 4.8,
      'completedJobs': 15,
      'status': 'verified',
    });

    // 4. Seed Bookings
    // 4a. Booking 1: Completed with review
    final booking1Ref = firestore.collection('bookings').doc('demo_booking_completed');
    await booking1Ref.set({
      'customerId': customerUid,
      'helperId': helperUid,
      'categoryId': 'Electrical',
      'serviceDescription': 'Install living room chandelier.',
      'scheduledAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
      'estimatedHours': 2.0,
      'totalAmount': 1008.0, // 450*2 = 900 + 12% fee
      'platformFee': 108.0,
      'status': 'review_left',
      'paymentStatus': 'paid',
      'address': 'Unit 102, Green Tower, Makati City',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
      'updatedAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
    });

    await booking1Ref.collection('statusLog').doc('log_1').set({
      'status': 'pending',
      'actor': 'customer',
      'note': 'Booking requested',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
    });
    await booking1Ref.collection('statusLog').doc('log_2').set({
      'status': 'accepted',
      'actor': 'helper',
      'note': 'Helper accepted job request',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5, hours: 2))),
    });
    await booking1Ref.collection('statusLog').doc('log_3').set({
      'status': 'completed',
      'actor': 'helper',
      'note': 'Helper completed job',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5, hours: 4))),
    });
    await booking1Ref.collection('statusLog').doc('log_4').set({
      'status': 'paid',
      'actor': 'customer',
      'note': 'Payment successful via GCash',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5, hours: 4, minutes: 15))),
    });
    await booking1Ref.collection('statusLog').doc('log_5').set({
      'status': 'review_left',
      'actor': 'customer',
      'note': 'Customer left a 5-star review.',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5, hours: 4, minutes: 20))),
    });

    // Seed the review document
    await firestore.collection('reviews').doc('demo_review_1').set({
      'id': 'demo_review_1',
      'bookingId': 'demo_booking_completed',
      'helperId': helperUid,
      'reviewerId': customerUid,
      'rating': 5.0,
      'comment': 'Excellent service! Very professional and fast installation.',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5, hours: 4, minutes: 20))),
      'reviewerName': 'Demo Customer',
    });

    // 4b. Booking 2: In progress
    final booking2Ref = firestore.collection('bookings').doc('demo_booking_in_progress');
    await booking2Ref.set({
      'customerId': customerUid,
      'helperId': helperUid,
      'categoryId': 'Plumbing',
      'serviceDescription': 'Fix kitchen sink leak.',
      'scheduledAt': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 1))),
      'estimatedHours': 1.5,
      'totalAmount': 756.0, // 450*1.5 = 675 + 12% fee
      'platformFee': 81.0,
      'status': 'in_progress',
      'paymentStatus': 'unpaid',
      'address': 'Unit 102, Green Tower, Makati City',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
      'updatedAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
    });

    await booking2Ref.collection('statusLog').doc('log_1').set({
      'status': 'pending',
      'actor': 'customer',
      'note': 'Booking requested',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
    });
    await booking2Ref.collection('statusLog').doc('log_2').set({
      'status': 'accepted',
      'actor': 'helper',
      'note': 'Helper accepted job request',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 1))),
    });
    await booking2Ref.collection('statusLog').doc('log_3').set({
      'status': 'in_progress',
      'actor': 'helper',
      'note': 'Helper started job',
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });

    // 4c. Booking 3: Active booking (Accepted state)
    final booking3Ref = firestore.collection('bookings').doc('demo_booking_accepted');
    await booking3Ref.set({
      'customerId': customerUid,
      'helperId': helperUid,
      'categoryId': 'Plumbing',
      'serviceDescription': 'Repair toilet flush valve.',
      'scheduledAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
      'estimatedHours': 2.0,
      'totalAmount': 1008.0,
      'platformFee': 108.0,
      'status': 'accepted',
      'paymentStatus': 'unpaid',
      'address': 'Unit 102, Green Tower, Makati City',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 4))),
      'updatedAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 4))),
    });

    await booking3Ref.collection('statusLog').doc('log_1').set({
      'status': 'pending',
      'actor': 'customer',
      'note': 'Booking requested',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 4))),
    });
    await booking3Ref.collection('statusLog').doc('log_2').set({
      'status': 'accepted',
      'actor': 'helper',
      'note': 'Helper accepted job request',
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 3))),
    });

    debugPrint('Mock data seeded successfully for demo!');
  } catch (e) {
    debugPrint('Error seeding mock data: $e');
  }
}
