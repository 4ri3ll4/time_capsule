import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.avatarUrl,
  });

  final String uid;
  final String email;
  final String name;
  final String? avatarUrl;

  String get firstName => name.split(' ').first;

  Map<String, dynamic> toMap() => {
    'email': email,
    'name': name,
    'nameLowercase': name.toLowerCase(),
    'avatarUrl': avatarUrl,
  };

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserModel(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      name: data['name'] as String? ?? 'Anonymous',
      avatarUrl: data['avatarUrl'] as String?,
    );
  }
}