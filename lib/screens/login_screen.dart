import 'package:flutter/material.dart';
import 'package:campus_companion_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _auth = AuthService();
  bool _isAdminMode = false;

  void _handleLogin() async {
    try {
      if (_isAdminMode) {
        await _auth.loginAdmin(_email.text, _pass.text);
      } else {
        await _auth.loginStudent(_email.text, _pass.text);
      }
      if (mounted) Navigator.pushReplacementNamed(context, '/main-view');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isAdminMode ? "Admin Secure Access" : "Student Login", 
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: _email, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: _pass, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _handleLogin,
              style: ElevatedButton.styleFrom(backgroundColor: _isAdminMode ? Colors.red : Colors.blue),
              child: Text(_isAdminMode ? "Authenticate Biometrics & Login" : "Login"),
            ),
            TextButton(
              onPressed: () => setState(() => _isAdminMode = !_isAdminMode),
              child: Text(_isAdminMode ? "Switch to Student Login" : "Switch to Admin Access"),
            )
          ],
        ),
      ),
    );
  }
}