import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

// ---------------------------------------------------------------------------
// Avatar URLs — Unsplash curated portraits (CORS-friendly for Flutter Web CanvasKit)
// ---------------------------------------------------------------------------
const _portraits = {
  'marco': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&auto=format&fit=crop&q=80',
  'sofia': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&auto=format&fit=crop&q=80',
  'james': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&auto=format&fit=crop&q=80',
  'anna': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&auto=format&fit=crop&q=80',
  'carlos': 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150&auto=format&fit=crop&q=80',
  'lucia': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150&auto=format&fit=crop&q=80',
  'rico': 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=150&auto=format&fit=crop&q=80',
  'mae': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&auto=format&fit=crop&q=80',
  'ben': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150&auto=format&fit=crop&q=80',
  'grace': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150&auto=format&fit=crop&q=80',
};


/// Seeds the Firestore database with realistic demo data.
///
/// Safe to call multiple times — uses [set] with merge so existing documents
/// are overwritten cleanly without duplicating subcollection entries.
Future<void> seedMockData() async {
  if (!kDebugMode) return;

  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  try {
    debugPrint('[Seeder] Starting mock data seed…');

    await _seedCategories(db);
    final customerUid = await _resolveOrCreateAuthUser(
      auth, db,
      email: 'demo.customer@helper.app',
      password: 'Password123!',
      displayName: 'Demo Customer',
      role: 'customer',
    );
    final helperUid = await _resolveOrCreateAuthUser(
      auth, db,
      email: 'demo.helper@helper.app',
      password: 'Password123!',
      displayName: 'Demo Helper',
      role: 'helper',
    );

    await _seedHelpers(db, primaryHelperUid: helperUid);
    await _seedBookings(db, customerUid: customerUid, helperUid: helperUid);
    await _seedReviews(db, customerUid: customerUid, helperUid: helperUid);

    debugPrint('[Seeder] ✅ Mock data seeded successfully!');
  } catch (e, st) {
    debugPrint('[Seeder] ❌ Error: $e\n$st');
  }
}

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------
Future<void> _seedCategories(FirebaseFirestore db) async {
  final categories = [
    {'name': 'Cleaning', 'description': 'House cleaning and organization', 'icon': 'cleaning_services'},
    {'name': 'Plumbing', 'description': 'Pipe repair and installations', 'icon': 'plumbing'},
    {'name': 'Electrical', 'description': 'Fixture installation and wiring', 'icon': 'flash_on'},
    {'name': 'Gardening', 'description': 'Lawn care and landscaping', 'icon': 'local_florist'},
    {'name': 'Carpentry', 'description': 'Furniture assembly and woodwork', 'icon': 'handyman'},
    {'name': 'Painting', 'description': 'Interior and exterior painting', 'icon': 'format_paint'},
  ];
  for (final cat in categories) {
    await db.collection('categories').doc(cat['name'] as String).set(cat);
  }
}

// ---------------------------------------------------------------------------
// Auth user resolution (create or find existing)
// ---------------------------------------------------------------------------
Future<String> _resolveOrCreateAuthUser(
  FirebaseAuth auth,
  FirebaseFirestore db, {
  required String email,
  required String password,
  required String displayName,
  required String role,
}) async {
  String uid;
  try {
    final cred = await auth.createUserWithEmailAndPassword(email: email, password: password);
    uid = cred.user!.uid;
  } catch (_) {
    // Already exists — look up UID from Firestore users collection
    final query = await db.collection('users').where('email', isEqualTo: email).limit(1).get();
    uid = query.docs.isNotEmpty ? query.docs.first.id : email.hashCode.toRadixString(16);
  }

  await db.collection('users').doc(uid).set({
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'role': role,
    'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  return uid;
}

// ---------------------------------------------------------------------------
// Helpers  (10 profiles with real-photo avatars)
// ---------------------------------------------------------------------------
Future<void> _seedHelpers(FirebaseFirestore db, {required String primaryHelperUid}) async {
  // Primary demo helper (linked to real Firebase Auth account)
  await db.collection('helpers').doc(primaryHelperUid).set({
    'displayName': 'Marco Reyes',
    'photoURL': _portraits['marco'],
    'bio': 'Licensed electrician with 8 years of experience. Specializes in smart home installations and panel upgrades.',
    'categories': ['Electrical', 'Carpentry'],
    'hourlyRate': 500.0,
    'isVerified': true,
    'isAvailable': true,
    'rating': 4.9,
    'completedJobs': 87,
    'status': 'verified',
  });

  // Additional helpers (Firestore-only profiles for the category listing feed)
  final helpers = [
    {
      'id': 'helper_sofia_01',
      'displayName': 'Sofia Dela Cruz',
      'photoURL': _portraits['sofia'],
      'bio': 'Professional home cleaner and organizer. Eco-friendly products only. Your home, spotless in hours.',
      'categories': ['Cleaning'],
      'hourlyRate': 350.0,
      'rating': 4.8,
      'completedJobs': 124,
    },
    {
      'id': 'helper_james_02',
      'displayName': 'James Villanueva',
      'photoURL': _portraits['james'],
      'bio': 'Master plumber with 12 years in residential and commercial pipe systems. Fast, reliable, guaranteed.',
      'categories': ['Plumbing'],
      'hourlyRate': 480.0,
      'rating': 4.7,
      'completedJobs': 203,
    },
    {
      'id': 'helper_anna_03',
      'displayName': 'Anna Mendoza',
      'photoURL': _portraits['anna'],
      'bio': 'Landscape artist and garden designer. I bring life to outdoor spaces — big and small.',
      'categories': ['Gardening'],
      'hourlyRate': 380.0,
      'rating': 4.9,
      'completedJobs': 61,
    },
    {
      'id': 'helper_carlos_04',
      'displayName': 'Carlos Santos',
      'photoURL': _portraits['carlos'],
      'bio': 'Interior and exterior painting specialist. Clean lines, premium finishes, zero mess left behind.',
      'categories': ['Painting'],
      'hourlyRate': 420.0,
      'rating': 4.6,
      'completedJobs': 98,
    },
    {
      'id': 'helper_lucia_05',
      'displayName': 'Lucia Fernandez',
      'photoURL': _portraits['lucia'],
      'bio': 'Certified electrician and solar panel installer. Energy-efficient solutions for modern homes.',
      'categories': ['Electrical'],
      'hourlyRate': 550.0,
      'rating': 5.0,
      'completedJobs': 45,
    },
    {
      'id': 'helper_rico_06',
      'displayName': 'Rico Bautista',
      'photoURL': _portraits['rico'],
      'bio': 'Furniture assembly and custom woodwork. IKEA? No problem. Custom shelving? My specialty.',
      'categories': ['Carpentry'],
      'hourlyRate': 400.0,
      'rating': 4.5,
      'completedJobs': 77,
    },
    {
      'id': 'helper_mae_07',
      'displayName': 'Mae Torres',
      'photoURL': _portraits['mae'],
      'bio': 'Deep cleaning and sanitization expert. Hospital-grade disinfection for your peace of mind.',
      'categories': ['Cleaning'],
      'hourlyRate': 390.0,
      'rating': 4.8,
      'completedJobs': 156,
    },
    {
      'id': 'helper_ben_08',
      'displayName': 'Benjamin Cruz',
      'photoURL': _portraits['ben'],
      'bio': 'General plumber and drainage specialist. Emergency callouts available. Fast response time.',
      'categories': ['Plumbing', 'Carpentry'],
      'hourlyRate': 460.0,
      'rating': 4.7,
      'completedJobs': 112,
    },
    {
      'id': 'helper_grace_09',
      'displayName': 'Grace Navarro',
      'photoURL': _portraits['grace'],
      'bio': 'Garden maintenance and tropical plant care. Monthly packages available for condo balconies.',
      'categories': ['Gardening', 'Cleaning'],
      'hourlyRate': 330.0,
      'rating': 4.9,
      'completedJobs': 88,
    },
  ];

  for (final h in helpers) {
    final id = h['id'] as String;
    await db.collection('helpers').doc(id).set({
      'displayName': h['displayName'],
      'photoURL': h['photoURL'],
      'bio': h['bio'],
      'categories': h['categories'],
      'hourlyRate': h['hourlyRate'],
      'isVerified': true,
      'isAvailable': true,
      'rating': h['rating'],
      'completedJobs': h['completedJobs'],
      'status': 'verified',
    });
  }
}

// ---------------------------------------------------------------------------
// Bookings (6 bookings in varied states)
// ---------------------------------------------------------------------------
Future<void> _seedBookings(
  FirebaseFirestore db, {
  required String customerUid,
  required String helperUid,
}) async {
  final bookings = [
    {
      'id': 'demo_booking_completed',
      'helperId': helperUid,
      'categoryId': 'Electrical',
      'serviceDescription': 'Install living room chandelier and replace 3 wall sockets.',
      'daysAgo': 5,
      'hoursOffset': 0,
      'estimatedHours': 2.0,
      'totalAmount': 1120.0,
      'platformFee': 120.0,
      'status': 'review_left',
      'paymentStatus': 'paid',
      'address': 'Unit 102, Green Tower, Makati City',
    },
    {
      'id': 'demo_booking_in_progress',
      'helperId': helperUid,
      'categoryId': 'Plumbing',
      'serviceDescription': 'Fix kitchen sink leak and replace faucet.',
      'daysAgo': 0,
      'hoursOffset': -2,
      'estimatedHours': 1.5,
      'totalAmount': 756.0,
      'platformFee': 81.0,
      'status': 'in_progress',
      'paymentStatus': 'unpaid',
      'address': 'Unit 102, Green Tower, Makati City',
    },
    {
      'id': 'demo_booking_accepted',
      'helperId': helperUid,
      'categoryId': 'Plumbing',
      'serviceDescription': 'Repair toilet flush valve and fix bathroom tiles.',
      'daysAgo': 0,
      'hoursOffset': -4,
      'estimatedHours': 2.0,
      'totalAmount': 1008.0,
      'platformFee': 108.0,
      'status': 'accepted',
      'paymentStatus': 'unpaid',
      'address': 'Unit 102, Green Tower, Makati City',
    },
    {
      'id': 'demo_booking_completed_2',
      'helperId': 'helper_sofia_01',
      'categoryId': 'Cleaning',
      'serviceDescription': 'Full apartment deep clean — 2BR unit including bathrooms and kitchen.',
      'daysAgo': 10,
      'hoursOffset': 0,
      'estimatedHours': 4.0,
      'totalAmount': 1568.0,
      'platformFee': 168.0,
      'status': 'review_left',
      'paymentStatus': 'paid',
      'address': 'Unit 102, Green Tower, Makati City',
    },
    {
      'id': 'demo_booking_pending',
      'helperId': 'helper_anna_03',
      'categoryId': 'Gardening',
      'serviceDescription': 'Trim hedges, repot 6 plants, and apply fertilizer.',
      'daysAgo': 0,
      'hoursOffset': -1,
      'estimatedHours': 3.0,
      'totalAmount': 1272.0,
      'platformFee': 137.0,
      'status': 'pending',
      'paymentStatus': 'unpaid',
      'address': 'Unit 102, Green Tower, Makati City',
    },
    {
      'id': 'demo_booking_completed_paint',
      'helperId': 'helper_carlos_04',
      'categoryId': 'Painting',
      'serviceDescription': 'Paint bedroom accent wall and ceiling — 3.5m x 3.5m room.',
      'daysAgo': 20,
      'hoursOffset': 0,
      'estimatedHours': 5.0,
      'totalAmount': 2100.0,
      'platformFee': 225.0,
      'status': 'review_left',
      'paymentStatus': 'paid',
      'address': 'Unit 102, Green Tower, Makati City',
    },
  ];

  final statusProgressions = {
    'review_left': ['pending', 'accepted', 'in_progress', 'completed', 'paid', 'review_left'],
    'in_progress': ['pending', 'accepted', 'in_progress'],
    'accepted': ['pending', 'accepted'],
    'pending': ['pending'],
  };

  for (final b in bookings) {
    final id = b['id'] as String;
    final daysAgo = b['daysAgo'] as int;
    final hoursOffset = b['hoursOffset'] as int;
    final baseTime = DateTime.now()
        .subtract(Duration(days: daysAgo))
        .add(Duration(hours: hoursOffset));
    final status = b['status'] as String;

    final ref = db.collection('bookings').doc(id);
    await ref.set({
      'customerId': customerUid,
      'helperId': b['helperId'],
      'categoryId': b['categoryId'],
      'serviceDescription': b['serviceDescription'],
      'scheduledAt': Timestamp.fromDate(baseTime.add(const Duration(hours: 2))),
      'estimatedHours': b['estimatedHours'],
      'totalAmount': b['totalAmount'],
      'platformFee': b['platformFee'],
      'status': status,
      'paymentStatus': b['paymentStatus'],
      'address': b['address'],
      'createdAt': Timestamp.fromDate(baseTime),
      'updatedAt': Timestamp.fromDate(baseTime),
    });

    // Write status log entries
    final progression = statusProgressions[status] ?? ['pending'];
    for (var i = 0; i < progression.length; i++) {
      await ref.collection('statusLog').doc('log_${i + 1}').set({
        'status': progression[i],
        'actor': i == 0 ? 'customer' : 'helper',
        'note': _statusNote(progression[i]),
        'createdAt': Timestamp.fromDate(baseTime.add(Duration(hours: i))),
      });
    }
  }
}

String _statusNote(String status) => switch (status) {
  'pending' => 'Booking requested by customer',
  'accepted' => 'Helper accepted the job',
  'in_progress' => 'Helper started the job',
  'completed' => 'Helper marked job as completed',
  'paid' => 'Payment processed via GCash',
  'review_left' => 'Customer submitted a review',
  _ => 'Status updated',
};

// ---------------------------------------------------------------------------
// Reviews
// ---------------------------------------------------------------------------
Future<void> _seedReviews(
  FirebaseFirestore db, {
  required String customerUid,
  required String helperUid,
}) async {
  final reviews = [
    {
      'id': 'review_electrical_01',
      'bookingId': 'demo_booking_completed',
      'helperId': helperUid,
      'rating': 5.0,
      'comment': 'Marco was excellent! Arrived on time, super professional, and cleaned up after himself. The chandelier looks perfect.',
    },
    {
      'id': 'review_cleaning_01',
      'bookingId': 'demo_booking_completed_2',
      'helperId': 'helper_sofia_01',
      'rating': 5.0,
      'comment': 'Sofia is a cleaning magician. My apartment has never looked this good. Already booked her for next month!',
    },
    {
      'id': 'review_painting_01',
      'bookingId': 'demo_booking_completed_paint',
      'helperId': 'helper_carlos_04',
      'rating': 4.0,
      'comment': 'Great work on the accent wall. Took a little longer than expected but the finish is immaculate.',
    },
    {
      'id': 'review_helper_anna_01',
      'bookingId': 'demo_booking_gardening_old',
      'helperId': 'helper_anna_03',
      'rating': 5.0,
      'comment': 'Anna transformed my neglected balcony into a beautiful little garden. Highly recommend!',
    },
    {
      'id': 'review_helper_ben_01',
      'bookingId': 'demo_booking_plumbing_old',
      'helperId': 'helper_ben_08',
      'rating': 4.0,
      'comment': 'Fixed the drainage issue quickly. Fair pricing and very polite. Will hire again.',
    },
  ];

  for (final r in reviews) {
    await db.collection('reviews').doc(r['id'] as String).set({
      'id': r['id'],
      'bookingId': r['bookingId'],
      'helperId': r['helperId'],
      'reviewerId': customerUid,
      'reviewerName': 'Demo Customer',
      'rating': r['rating'],
      'comment': r['comment'],
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
    });
  }
}
