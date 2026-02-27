import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _rollNumberController = TextEditingController(); 
  
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  String? _errorMessage;
  bool _isLoading = false;

  // --- Core Registration Logic ---
  Future<void> _register() async {
    setState(() {
      _errorMessage = null; 
      _isLoading = true;    
    });
    
    // Basic validation
    if (_rollNumberController.text.isEmpty || _passwordController.text.length < 6) {
      setState(() {
        _errorMessage = "Roll Number is required, and Password must be at least 6 characters.";
        _isLoading = false;
      });
      return;
    }

    try {
      // 1. Create User in Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      
      final String uid = userCredential.user!.uid;

      // 2. Save additional user data to Firestore
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': _emailController.text.trim(),
        'rollNumber': _rollNumberController.text.trim(),
        'dateJoined': Timestamp.now(),
        'userType': 'student', // Setting the default role
      });

      // 3. Send email verification (Optional but good for security)
      await userCredential.user!.sendEmailVerification();
      
      // 4. Success feedback and navigation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration success! Please check your email and then log in.')),
        );
        Navigator.of(context).pop(); // Go back to Login Screen
      }

    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "An unknown error occurred: $e";
      });
    } finally {
      setState(() {
        _isLoading = false; 
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register College Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            
            TextField(
              controller: _rollNumberController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(labelText: 'College Roll Number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'College Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password (min 6 characters)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Register Account', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 16),
            
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Go back to Login
              },
              child: const Text('Already have an account? Sign In'),
            ),
            
          ],
        ),
      ),
    );
  }
}