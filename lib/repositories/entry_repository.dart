import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/entry.dart';

class EntryRepository {
  EntryRepository(this.capsuleId);
  final String capsuleId;

  CollectionReference<Map<String, dynamic>> get _entries =>
      FirebaseFirestore.instance.collection('capsules').doc(capsuleId).collection('entries');

  Stream<List<Entry>> watchAll() {
    return _entries.snapshots().map((snapshot) => snapshot.docs.map(Entry.fromDoc).toList());
  }

  Future<void> add(Entry entry) async {

    await _entries.add(entry.toMap());

    await FirebaseFirestore.instance.collection('capsules').doc(capsuleId).update({
      'entryCount': FieldValue.increment(1),
    });
  }

  Future<void> toggleLike(String entryId, String userId) async {
    try {
      final doc = _entries.doc(entryId);
      final snapshot = await doc.get();
      final likes = List<String>.from(snapshot.data()?['likes'] ?? []);

      if (likes.contains(userId)) {
        await doc.update({'likes': FieldValue.arrayRemove([userId])});
      } else {
        await doc.update({'likes': FieldValue.arrayUnion([userId])});
      }
    } catch (e) {
      print('Error toggling like: $e');
    }
  }

  Future<void> addComment(String entryId, String comment) async {
    try {
      await _entries.doc(entryId).update({'comments': FieldValue.arrayUnion([comment])});
    } catch (e) {
      print('Error adding comment: $e');
    }
  }
}