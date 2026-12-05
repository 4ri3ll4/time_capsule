import 'package:cloud_firestore/cloud_firestore.dart';

class Capsule {
  Capsule({
    this.id = '',
    required this.creatorId,
    required this.title,
    required this.unlockDate,
    required this.receiverIds,
    this.entryCount = 0,
  });

  final String id;
  final String creatorId;
  final String title;
  final DateTime unlockDate;
  final List<String> receiverIds;
  final int entryCount;

  bool get isLocked => DateTime.now().isBefore(unlockDate);

  Duration get timeUntilUnlock {
    if (!isLocked) return Duration.zero;
    return unlockDate.difference(DateTime.now());
  }

  Map<String, dynamic> toMap() => {
    'creatorId': creatorId,
    'title': title,
    'unlockDate': Timestamp.fromDate(unlockDate),
    'receiverIds': receiverIds,
    'entryCount': entryCount,
  };

  factory Capsule.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Capsule(
      id: doc.id,
      creatorId: data['creatorId'] as String,
      title: data['title'] as String,
      unlockDate: (data['unlockDate'] as Timestamp).toDate(),
      receiverIds: List<String>.from(data['receiverIds'] ?? []),
      entryCount: data['entryCount'] as int? ?? 0,
    );
  }
}