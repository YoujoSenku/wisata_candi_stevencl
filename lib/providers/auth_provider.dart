import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  String _fullName = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  String get fullName => _fullName;

  // Memuat status login & data user dari SharedPreferences saat aplikasi dibuka
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    _isSignedIn = prefs.getBool('isSignedIn') ?? false;
    _username = prefs.getString('username') ?? '';
    _fullName = prefs.getString('fulname') ?? '';
    notifyListeners();
  }

  // Dipanggil saat berhasil Sign In
  Future<void> signIn(String username, String fullName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', true);
    _isSignedIn = true;
    _username = username;
    _fullName = fullName;
    notifyListeners();
  }

  // Dipanggil saat Sign Out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    _isSignedIn = false;
    _username = '';
    _fullName = '';
    notifyListeners();
  }
}