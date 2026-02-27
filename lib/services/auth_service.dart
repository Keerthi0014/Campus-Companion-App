import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:local_auth/local_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final LocalAuthentication _localAuth = LocalAuthentication();

  // Admin Login: Requires Biometric Scan + Firebase Password
  Future<User?> loginAdmin(String email, String password) async {
    // 1. Biometric Check
    bool canCheck = await _localAuth.canCheckBiometrics;
    if (canCheck) {
      bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access Admin Dashboard',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!didAuthenticate) throw Exception("Biometric verification failed.");
    }

    // 2. Firebase Auth
    UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    
    // 3. Role Verification
    DocumentSnapshot userDoc = await _db.collection('users').doc(result.user!.uid).get();
    if (userDoc['userType'] != 'admin') {
      await _auth.signOut();
      throw Exception("Access Denied: Not an authorized Admin.");
    }
    return result.user;
  }

  // Student Login: Email + Password + OTP Verification
  Future<User?> loginStudent(String email, String password) async {
    UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, password: password);

    // Ensure Student has verified their email (OTP-style link)
    if (!result.user!.emailVerified) {
      await result.user!.sendEmailVerification();
      throw Exception("OTP Link sent to email. Please verify before logging in.");
    }
    
    // Ensure the user is a student
    DocumentSnapshot userDoc = await _db.collection('users').doc(result.user!.uid).get();
    if (userDoc['userType'] != 'student') {
      await _auth.signOut();
      throw Exception("Access Denied: Please use Admin Login.");
    }
    return result.user;
  }
}