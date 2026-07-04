import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/helper_model.dart';

final helperRepositoryProvider = Provider<HelperRepository>((ref) {
  return HelperRepository(FirebaseFirestore.instance);
});

final helpersProvider = StreamProvider<List<HelperModel>>((ref) {
  return ref.watch(helperRepositoryProvider).getHelpers();
});

final helperStreamProvider = StreamProvider.family<HelperModel, String>((ref, helperId) {
  return ref.watch(helperRepositoryProvider).streamHelper(helperId);
});

final helperReviewsProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, helperId) {
  return ref.watch(helperRepositoryProvider).streamHelperReviews(helperId);
});


class HelperRepository {
  final FirebaseFirestore _firestore;

  HelperRepository(this._firestore);

  Stream<List<HelperModel>> getHelpers() {
    return _firestore
        .collection('helpers')
        .where('status', isEqualTo: 'verified')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => HelperModel.fromFirestore(doc)).toList();
    });
  }

  Stream<HelperModel> streamHelper(String helperId) {
    return _firestore
        .collection('helpers')
        .doc(helperId)
        .snapshots()
        .map((doc) => HelperModel.fromFirestore(doc));
  }

  Stream<List<Map<String, dynamic>>> streamHelperReviews(String helperId) {
    return _firestore
        .collection('reviews')
        .where('helperId', isEqualTo: helperId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
