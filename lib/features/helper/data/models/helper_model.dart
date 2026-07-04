import 'package:cloud_firestore/cloud_firestore.dart';

class HelperModel {
  final String uid;
  final String displayName;
  final String? photoURL;
  final String bio;
  final List<String> categories;
  final double hourlyRate;
  final bool isVerified;
  final bool isAvailable;
  final double rating;
  final int completedJobs;
  final String status; // pending, verified, suspended

  HelperModel({
    required this.uid,
    required this.displayName,
    this.photoURL,
    required this.bio,
    required this.categories,
    required this.hourlyRate,
    required this.isVerified,
    required this.isAvailable,
    required this.rating,
    required this.completedJobs,
    required this.status,
  });

  factory HelperModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HelperModel(
      uid: doc.id,
      displayName: data['displayName'] ?? 'Unknown Helper',
      photoURL: data['photoURL'],
      bio: data['bio'] ?? '',
      categories: List<String>.from(data['categories'] ?? []),
      hourlyRate: (data['hourlyRate'] ?? 0.0).toDouble(),
      isVerified: data['isVerified'] ?? false,
      isAvailable: data['isAvailable'] ?? false,
      rating: (data['rating'] ?? 0.0).toDouble(),
      completedJobs: data['completedJobs'] ?? 0,
      status: data['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'photoURL': photoURL,
      'bio': bio,
      'categories': categories,
      'hourlyRate': hourlyRate,
      'isVerified': isVerified,
      'isAvailable': isAvailable,
      'rating': rating,
      'completedJobs': completedJobs,
      'status': status,
    };
  }
}
