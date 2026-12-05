import 'package:cloud_firestore/cloud_firestore.dart';

class Entry {
  Entry({
    this.id = '',
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.message,
    this.photoUrl,
    this.audioUrl,
    this.likes = const [],
    this.comments = const [],
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String message;
  final String? photoUrl;
  final String? audioUrl;
  final List<String> likes;
  final List<String> comments;

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'authorName': authorName,
    'authorAvatarUrl': authorAvatarUrl,
    'message': message,
    'photoUrl': photoUrl,
    'audioUrl': audioUrl,
    'likes': likes,
    'comments': comments,
  };

  factory Entry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Entry(
      id: doc.id,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'Anonymous',
      authorAvatarUrl: data['authorAvatarUrl'] as String?,
      message: data['message'] as String,
      photoUrl: data['photoUrl'] as String?,
      audioUrl: data['audioUrl'] as String?,
      likes: List<String>.from(data['likes'] ?? []),
      comments: List<String>.from(data['comments'] ?? []),
    );
  }
}