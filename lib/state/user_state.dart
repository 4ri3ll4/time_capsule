import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../repositories/photo_repository.dart';

class UserState extends ChangeNotifier {
  UserState(this._repo, this._photoRepo) {
    _sub = _repo.watchProfile().listen((user) {
      _user = user;
      _loading = false;
      notifyListeners();
    });
  }

  final UserRepository _repo;
  final PhotoRepository _photoRepo;
  StreamSubscription<UserModel?>? _sub;

  UserModel? _user;
  bool _loading = true;

  UserModel? get user => _user;
  bool get loading => _loading;

  Future<String> uploadAvatar(File file) => _photoRepo.upload(file);
  Future<void> updateProfile(String name, String? avatarUrl) => _repo.updateProfile(name, avatarUrl);
  Future<List<UserModel>> searchUsers(String query) => _repo.searchUsers(query);
  Future<void> deleteAccount() => _repo.deleteAccount();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}