import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Existing screen imports
import 'package:campus_companion_app/screens/main_view.dart'; 
import 'package:campus_companion_app/screens/login_screen.dart'; 
import 'package:campus_companion_app/screens/registration_screen.dart'; 

// --- FIXED IMPORTS ---
// Pointing to the marketplace folder inside widgets
import 'package:campus_companion_app/widgets/marketplace/marketplace_screen.dart'; 
import 'package:campus_companion_app/screens/lost_found/report_item_screen.dart'; 
import 'package:campus_companion_app/screens/lost_found/chat_screen.dart'; 

class CampusCompanionApp extends StatelessWidget {
  const CampusCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ... (Theme and Home code remains the same)
      routes: {
        '/main-view': (context) => const MainView(), 
        '/login': (context) => const LoginScreen(), 
        '/register': (context) => const RegistrationScreen(), 
        
        // --- FIXED ROUTE ---
        '/marketplace': (context) => const MarketplaceScreen(), 
        '/post-item': (context) => const ReportItemScreen(), 
        
        '/chat': (context) { 
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ChatScreen(
            chatRoomId: args['chatRoomId'] as String,
            receiverName: args['receiverName'] as String,
          );
        },
      },
    );
  }
}