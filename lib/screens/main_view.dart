import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import your existing widgets and screens
import 'package:campus_companion_app/widgets/academic/schedule_screen.dart'; 
import 'package:campus_companion_app/widgets/marketplace/marketplace_screen.dart';
import 'package:campus_companion_app/widgets/internships/internship_screen.dart'; 
import 'package:campus_companion_app/screens/profile_screen.dart';
import 'package:campus_companion_app/screens/admin/admin_approval_screen.dart'; // New Admin Screen

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _selectedIndex = 0;
  bool _isAdmin = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  // Fetches the userType to determine if Admin or Student
  Future<void> _checkUserRole() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        
        if (mounted) {
          setState(() {
            _isAdmin = doc.data()?['userType'] == 'admin';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching role: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Returns screens based on the user's role
  List<Widget> _getScreens() {
    return [
      const ScheduleScreen(), // Students: View Only | Admin: Modify
      const MarketplaceScreen(), // Shared Marketplace
      _isAdmin ? const AdminApprovalScreen() : const InternshipScreen(), // Swap for Admin
      const ProfileScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Widget> screens = _getScreens();

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today), 
            label: 'Schedule'
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.handshake), 
            label: 'Market'
          ),
          // Dynamic Icon: Shows 'Verify' for Admins, 'Career' for Students
          BottomNavigationBarItem(
            icon: Icon(_isAdmin ? Icons.admin_panel_settings : Icons.work), 
            label: _isAdmin ? 'Verify' : 'Internships'
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person), 
            label: 'Profile'
          ),
        ],
      ),
    );
  }
}