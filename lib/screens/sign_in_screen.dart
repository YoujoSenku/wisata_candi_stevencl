import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../providers/auth_provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _isSignedIn = false;
  bool _obscurePassword = true;

  Future _retrieveAndDecryptDataFromPrefs(
      Future<SharedPreferences> prefs,
      ) async {
    final sharedPreferences = await prefs;
    final encryptedFullName = sharedPreferences.getString('fulname') ?? '';
    final encryptedUsername = sharedPreferences.getString('username') ?? '';
    final encryptedPassword = sharedPreferences.getString('password') ?? '';
    final keyString = sharedPreferences.getString('key') ?? '';
    final ivString = sharedPreferences.getString('iv') ?? '';

    if (encryptedUsername.isEmpty ||
        encryptedPassword.isEmpty ||
        keyString.isEmpty ||
        ivString.isEmpty) {
      return {};
    }

    final encrypt.Key key = encrypt.Key.fromBase64(keyString);
    final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
    final encrypt.Encrypter encrypter = encrypt.Encrypter(encrypt.AES(key));

    final decryptedFullName = encryptedFullName.isNotEmpty
        ? encrypter.decrypt64(encryptedFullName, iv: iv)
        : '';
    final decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
    final decryptedPassword = encrypter.decrypt64(encryptedPassword, iv: iv);

    // Mengembalikan data terdekripsi
    return {
      'fulname': decryptedFullName,
      'username': decryptedUsername,
      'password': decryptedPassword,
    };
  }

  void _signIn() async {
    try {
      final Future<SharedPreferences> prefsFuture =
      SharedPreferences.getInstance();
      final String enteredUsername = _usernameController.text.trim();
      final String enteredPassword = _passwordController.text.trim();

      if (enteredUsername.isEmpty || enteredPassword.isEmpty) {
        setState(() {
          _errorText = 'Nama pengguna dan kata sandi harus diisi.';
        });
        return;
      }

      final SharedPreferences prefs = await prefsFuture;
      final data = await _retrieveAndDecryptDataFromPrefs(prefsFuture);

      if (data.isEmpty) {
        setState(() {
          _errorText =
          'Pengguna belum terdaftar. Silakan daftar terlebih dahulu.';
        });
        return;
      }

      final decryptedUsername = data['username'] ?? '';
      final decryptedPassword = data['password'] ?? '';
      final decryptedFullName = data['fulname'] ?? '';

      if (enteredUsername == decryptedUsername &&
          enteredPassword == decryptedPassword) {
        setState(() {
          _errorText = '';
          _isSignedIn = true;
        });
        await prefs.setBool('isSignedIn', true);

        // Memperbarui status login di AuthProvider agar ProfileScreen ikut berubah
        if (mounted) {
          await context
              .read<AuthProvider>()
              .signIn(decryptedUsername, decryptedFullName);
        }

        if (!mounted) return;
        // Pemanggilan untuk menghapus semua halaman dalam tumpukan navigasi
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        });
        // Sign in berhasil, navigasikan ke layar utama
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacementNamed(context, '/');
        });
      } else {
        setState(() {
          _errorText = 'Nama pengguna atau kata sandi salah.';
        });
      }
    } catch (e) {
      setState(() {
        _errorText = 'Terjadi kesalahan: $e';
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      errorText: _errorText.isNotEmpty ? _errorText : null,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    obscureText: _obscurePassword,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/signup');
                    },
                    child: const Text("Belum punya akun? Daftar di sini."),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}