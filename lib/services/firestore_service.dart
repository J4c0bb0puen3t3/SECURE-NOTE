import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUser({
    required String email,
    required String password,
    String? image,
  }) async {
    await _db.collection('users').add({
      'email': email,
      'password': password,
      'image': image,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<QuerySnapshot> getUserByEmail(String email) async {
    return await _db
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
  }

  Future<void> updateUserImage(String id, String image) async {
    await _db.collection('users').doc(id).update({
      'image': image,
    });
  }

  Future<void> deleteUser(String id) async {
    await _db.collection('users').doc(id).delete();
  }
}