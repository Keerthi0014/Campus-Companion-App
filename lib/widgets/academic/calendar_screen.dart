import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:campus_companion_app/models/calendar_model.dart'; // Ensure model is created
import 'add_calendar_event_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Academic Calendar')),
      floatingActionButton: StreamBuilder<DocumentSnapshot>(
        // Only show Add button for Admin
        stream: FirebaseFirestore.instance.collection('users').doc(
          // Replace with your auth UID logic
        ).snapshots(),
        builder: (context, snapshot) {
          // Add your admin check logic here to return the FAB
          return FloatingActionButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AddCalendarEventScreen())),
            child: const Icon(Icons.add),
          );
        }
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('academic_calendar')
            .orderBy('date')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final events = snapshot.data!.docs;

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final data = events[index].data() as Map<String, dynamic>;
              DateTime date = (data['date'] as Timestamp).toDate();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getColor(data['type']),
                    child: Icon(_getIcon(data['type']), color: Colors.white, size: 20),
                  ),
                  title: Text(data['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('EEEE, MMM d, yyyy').format(date)),
                  trailing: Text(data['type'] ?? 'Event', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getColor(String? type) {
    if (type == 'Exam') return Colors.red;
    if (type == 'Holiday') return Colors.green;
    return Colors.blue;
  }

  IconData _getIcon(String? type) {
    if (type == 'Exam') return Icons.assignment;
    if (type == 'Holiday') return Icons.beach_access;
    return Icons.event;
  }
}