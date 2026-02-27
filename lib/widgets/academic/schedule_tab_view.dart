import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../models/user_provider.dart';

class ScheduleTabView extends StatelessWidget {
  final String weekday;

  const ScheduleTabView({super.key, required this.weekday});

  // Function to delete a class from Firestore
  Future<void> _confirmDelete(BuildContext context, String classId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Class"),
        content: const Text("Remove this class from the timetable?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("Delete", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await FirebaseFirestore.instance
          .collection('global_schedules')
          .doc(weekday)
          .collection('classes')
          .doc(classId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to user role changes
    final userProvider = context.watch<UserProvider>();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('global_schedules')
          .doc(weekday)
          .collection('classes')
          .orderBy('startTime')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text("No classes scheduled for $weekday"));
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var data = doc.data() as Map<String, dynamic>;

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.book)),
                title: Text(data['subject'] ?? 'No Subject', 
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("${data['startTime']} - ${data['endTime']} | ${data['room']}"),
                
                // SHOW DELETE ICON ONLY FOR ADMINS
                trailing: userProvider.isAdmin 
                  ? IconButton(
                      icon: const Icon(Icons.delete_sweep, color: Colors.red),
                      onPressed: () => _confirmDelete(context, doc.id),
                    )
                  : const Icon(Icons.chevron_right),
                  
                // ALLOW LONG PRESS DELETE FOR ADMINS
                onLongPress: userProvider.isAdmin 
                  ? () => _confirmDelete(context, doc.id) 
                  : null,
              ),
            );
          },
        );
      },
    );
  }
}