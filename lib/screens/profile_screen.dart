import 'package:flutter/material.dart';
import 'package:campus_companion_app/widgets/academic/results_screen.dart';
import 'package:campus_companion_app/screens/admin/admin_approval_screen.dart';
import 'package:campus_companion_app/screens/notification_inbox_screen.dart';
import 'package:campus_companion_app/widgets/support/support_screen.dart';
import 'package:campus_companion_app/screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(radius: 45, backgroundColor: Colors.blue, child: Icon(Icons.person, size: 45, color: Colors.white)),
            const SizedBox(height: 12),
            const Text("John Doe", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text("Computer Science - Year 3", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            const Divider(),

            _buildProfileTile(context, Icons.assignment_turned_in, "Academic Results", "Grades and GPA", const ResultsScreen()),
            _buildProfileTile(context, Icons.campaign, "Announcements", "Campus notifications", const NotificationInboxScreen()),
            _buildProfileTile(context, Icons.contact_phone, "Faculty Contact", "Directory and support", const SupportScreen()),
            
            const Divider(),
            
            _buildProfileTile(context, Icons.admin_panel_settings, "Admin Approvals", "Verify match claims", const AdminApprovalScreen()),
            
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTile(BuildContext context, IconData icon, String title, String subtitle, Widget dest) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue[700]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => dest)),
    );
  }
}