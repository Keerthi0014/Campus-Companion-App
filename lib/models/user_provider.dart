import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProvider with ChangeNotifier {
  bool _isAdmin = false;
  String? _name; // Add this line

  bool get isAdmin => _isAdmin;
  String? get userName => _name; // This fixes the error in SupportScreen

  Future<void> fetchUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        _isAdmin = doc.data()?['userType'] == 'admin';
        _name = doc.data()?['name']; // Fetch the name from Firestore
      }
    }
    notifyListeners();
  }
}