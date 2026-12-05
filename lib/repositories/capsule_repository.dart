import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/capsule.dart';

class CapsuleRepository {
  CapsuleRepository(this.uid);

  final String uid;

  CollectionReference<Map<String, dynamic>> get _capsules =>
      FirebaseFirestore.instance.collection('capsules');

  Stream<List<Capsule>> watchReceived() {
    return _capsules
        .where('receiverIds', arrayContains: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Capsule.fromDoc).toList());
  }

  Stream<List<Capsule>> watchSent() {
    return _capsules
        .where('creatorId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Capsule.fromDoc).toList());
  }

  Future<void> create(Capsule capsule) => _capsules.add(capsule.toMap());

  Future<void> forceUnlock(String id, DateTime newDate) {
    return _capsules.doc(id).update({
      'unlockDate': Timestamp.fromDate(newDate),
    });
  }

  Future<void> deleteCapsule(String id) async {
    await _capsules.doc(id).delete();
  }
}