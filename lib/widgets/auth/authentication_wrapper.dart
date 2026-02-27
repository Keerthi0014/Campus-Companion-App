// lib/widgets/auth/authentication_wrapper.dart

import 'package:flutter/material.dart'; // <--- ADDED THIS CRITICAL LINE
import 'package:firebase_auth/firebase_auth.dart';
import 'package:campus_companion_app/screens/main_view.dart';
import 'package:campus_companion_app/screens/login_screen.dart';       

class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // This stream listens to changes in the user's authentication state (login/logout).
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a loading screen while checking the initial state
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasData) {
          // If the user is logged in, show the MainView (which has the Bottom Nav Bar).
          return const MainView();
        } else {
          // If the user is NOT logged in, show the login screen.
          return LoginScreen(); 
        }
      },
    );
  }
}