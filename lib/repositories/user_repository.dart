import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserRepository {
  UserRepository(this.uid);
  final String uid;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  Stream<UserModel?> watchProfile() {
    return _userDoc.snapshots().map((doc) {
      if (doc.exists) return UserModel.fromDoc(doc);
      return null;
    });
  }

  Future<void> updateProfile(String name, String? avatarUrl) async {
    final query = await FirebaseFirestore.instance
        .collection('users')
        .where('nameLowercase', isEqualTo: name.toLowerCase().trim())
        .get();

    for (var doc in query.docs) {
      if (doc.id != uid) {
        throw Exception('That display name is already taken. Please choose another.');
      }
    }

    return _userDoc.set({
      'name': name,
      'nameLowercase': name.toLowerCase().trim(),
      'avatarUrl': avatarUrl,
      'email': FirebaseAuth.instance.currentUser?.email ?? '',
    }, SetOptions(merge: true));
  }

  Future<List<UserModel>> searchUsers(String query) async {
    if (query.trim().isEmpty) return [];

    final snapshot = await FirebaseFirestore.instance.collection('users').get();
    final lowerQuery = query.toLowerCase().trim();

    return snapshot.docs
        .map((doc) => UserModel.fromDoc(doc))
        .where((user) => user.uid != uid)
        .where((user) => user.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  Future<void> deleteAccount() async {
    await _userDoc.delete();
    await FirebaseAuth.instance.currentUser?.delete();
  }
}