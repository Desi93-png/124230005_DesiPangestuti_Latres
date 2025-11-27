import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/amiibo_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  DatabaseHelper._init();

  final String _usersBoxName = 'users';
  final String _favoritesBoxName = 'favorites';

  Box<UserModel> get _userBox => Hive.box<UserModel>(_usersBoxName);
  Box<AmiiboModel> get _favBox => Hive.box<AmiiboModel>(_favoritesBoxName);

  Future<int> registerUser(UserModel user) async {
    final isNimExist = _userBox.values.any((u) => u.nim == user.nim);

    if (isNimExist) {
      throw Exception('NIM sudah terdaftar!');
    }

    final int id = await _userBox.add(user);

    return id;
  }

  Future<UserModel?> loginUser(String username, String password) async {
    try {
      final user = _userBox.values.firstWhere(
        (u) => u.username == username && u.password == password,
      );

      return user;
    } catch (e) {
      return null;
    }
  }

  Future<int> updateUser(UserModel user) async {
    if (user.id != null) {
      await _userBox.put(user.id, user);
      return 1;
    }
    return 0;
  }

  Future<UserModel?> getUserById(int id) async {
    return _userBox.get(id);
  }

  Future<void> insertFavorite(AmiiboModel amiibo) async {
    await _favBox.put(amiibo.id, amiibo);
  }

  Future<void> deleteFavorite(String id) async {
    await _favBox.delete(id);
  }

  Future<List<AmiiboModel>> getFavorites() async {
    return _favBox.values.toList();
  }

  Future<bool> isFavorite(String id) async {
    return _favBox.containsKey(id);
  }
}
