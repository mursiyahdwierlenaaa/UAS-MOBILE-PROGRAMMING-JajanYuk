import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Menyimpan nama dan username pengguna secara lokal.
class ProfileService extends ChangeNotifier {
  ProfileService._();

  static final ProfileService instance = ProfileService._();

  static const String _nameKey = 'jajanyuk_profile_name';
  static const String _usernameKey = 'jajanyuk_profile_username';

  String _name = 'Mursiyah Dwi Erlena';
  String _username = 'mursiyahdwierlena';

  String get name => _name;
  String get username => '@$_username';

  // Memuat data profil yang tersimpan.
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey) ?? _name;
    _username = prefs.getString(_usernameKey) ?? _username;
    notifyListeners();
  }

  // Menyimpan perubahan nama dan username.
  Future<void> updateProfile({
    required String name,
    required String username,
  }) async {
    _name = name.trim();
    _username = username.trim().replaceAll('@', '');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, _name);
    await prefs.setString(_usernameKey, _username);

    notifyListeners();
  }
}