import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/capsule.dart';
import '../repositories/capsule_repository.dart';

class CapsuleState extends ChangeNotifier {
  CapsuleState(this._repo) {
    _receivedSub = _repo.watchReceived().listen((list) {
      _received = list;
      _loadingReceived = false;
      notifyListeners();
    });

    _sentSub = _repo.watchSent().listen((list) {
      _sent = list;
      _loadingSent = false;
      notifyListeners();
    });
  }

  final CapsuleRepository _repo;
  StreamSubscription<List<Capsule>>? _receivedSub;
  StreamSubscription<List<Capsule>>? _sentSub;

  List<Capsule> _received = [];
  List<Capsule> _sent = [];
  bool _loadingReceived = true;
  bool _loadingSent = true;

  List<Capsule> get received => _received;
  List<Capsule> get sent => _sent;
  bool get loadingReceived => _loadingReceived;
  bool get loadingSent => _loadingSent;

  int get totalSent => _sent.length;
  int get totalReceived => _received.length;
  int get totalLikes => 0;

  Capsule? get nextUnlockingCapsule {
    final locked = _received.where((c) => c.isLocked).toList();
    if (locked.isEmpty) return null;
    locked.sort((a, b) => a.unlockDate.compareTo(b.unlockDate));
    return locked.first;
  }

  Future<void> createCapsule(Capsule capsule) => _repo.create(capsule);

  @override
  void dispose() {
    _receivedSub?.cancel();
    _sentSub?.cancel();
    super.dispose();
  }
}