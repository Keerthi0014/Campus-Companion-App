import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceUpdateScreen extends StatelessWidget {
  const AttendanceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update Attendance"), backgroundColor: Colors.redAccent),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').where('userType', isEqualTo: 'student').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final students = snapshot.data!.docs;
          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              var student = students[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(student['name']),
                  subtitle: Text("ID: ${student.id}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check_circle, color: Colors.green),
                        onPressed: () => _updateAttendance(student.id, true),
                      ),
                      IconButton(
                        icon: const Icon(Icons.cancel, color: Colors.red),
                        onPressed: () => _updateAttendance(student.id, false),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _updateAttendance(String studentId, bool isPresent) async {
    // Admin modification logic
    await FirebaseFirestore.instance.collection('attendance').add({
      'studentId': studentId,
      'date': DateTime.now(),
      'status': isPresent ? 'Present' : 'Absent',
      'updatedBy': 'Admin',
    });
  }
}