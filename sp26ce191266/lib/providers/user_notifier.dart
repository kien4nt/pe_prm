import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/db_helper.dart';
import '../models/user.dart';
import './shared_prefs_provider.dart';

part 'user_notifier.g.dart';

@Riverpod(keepAlive: true)
class UserNotifier extends _$UserNotifier {
  final _dbHelper = DatabaseHelper.instance;
  static const _sessionKey = 'logged_in_id';

  @override
  Future<User?> build() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final int? id = prefs.getInt(_sessionKey);

    return id != null ? await _dbHelper.getUserById(id) : null;
  }

  Future<bool> login(String username, String password) async {
    final user = await _dbHelper.getUserByUsernameAndPassword(
      username,
      password,
    );
    if (user != null && user.id != null) {
      final prefs = await ref.read(sharedPreferencesProvider);
      await prefs.setInt(_sessionKey, user.id!);
      state = AsyncData(user);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    state = AsyncData(null);
  }

  Future<User?> register(User user) async {
    return await _dbHelper.insert(user);
  }

  Future<bool> isUsernameExists(String username) async {
    return await _dbHelper.isUsernameExists(username);
  }
}
