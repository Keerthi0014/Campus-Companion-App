import 'package:flutter/material.dart';
import 'package:campus_companion_app/screens/admin/attendance_update_screen.dart';
import 'package:campus_companion_app/screens/admin/admin_approval_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Command Center"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildAdminTile(context, "Attendance", Icons.how_to_reg, Colors.blue, 
                const AttendanceUpdateScreen()),
            _buildAdminTile(context, "Handover", Icons.verified_user, Colors.green, 
                const AdminApprovalScreen()),
            _buildAdminTile(context, "Results", Icons.grading, Colors.orange, 
                null), // Link your Result Upload Screen here
            _buildAdminTile(context, "Internships", Icons.post_add, Colors.purple, 
                null), // Link your Internship Post Screen here
            _buildAdminTile(context, "Schedules", Icons.edit_calendar, Colors.teal, 
                null), // Link your Schedule Edit Screen here
            _buildAdminTile(context, "Faculty", Icons.contact_phone, Colors.brown, 
                null), // Link your Faculty Update Screen here
          ],
        ),
      ),
    );
  }

  Widget _buildAdminTile(BuildContext context, String title, IconData icon, Color color, Widget? target) {
    return InkWell(
      onTap: () {
        if (target != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => target));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$title management coming soon!")),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}