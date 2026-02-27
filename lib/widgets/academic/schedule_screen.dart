import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/user_provider.dart';
import 'add_schedule_screen.dart';
import 'schedule_tab_view.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // .watch() ensures the UI rebuilds the moment the admin role is confirmed
    final userProvider = context.watch<UserProvider>();
    String today = DateFormat('EEEE').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Attendance Header (Visible to everyone)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                children: [
                  Text("GRAND TOTAL ATTENDANCE", 
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                  Text("61.5%", 
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  Text("8 sessions attended out of 13", 
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
          // Scrollable Timetable List
          Expanded(
            child: ScheduleTabView(weekday: today),
          ),
        ],
      ),
      // ONLY SHOW ADD BUTTON IF ADMIN
      floatingActionButton: userProvider.isAdmin 
        ? FloatingActionButton(
            backgroundColor: Colors.deepPurple,
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (c) => const AddScheduleScreen())
            ),
            child: const Icon(Icons.add, color: Colors.white),
          )
        : null,
    );
  }
}