import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddScheduleScreen extends StatefulWidget {
  const AddScheduleScreen({super.key});

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final _subjectController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  final _roomController = TextEditingController();
  
  // Matches the Document IDs we created in Firebase (Monday, Tuesday, etc.)
  String _selectedDay = "Monday"; 
  final List<String> _days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];

  Future<void> _saveSchedule() async {
    if (_subjectController.text.isEmpty) return;

    try {
      // UPDATED PATH: Saves to the global collection for all students to see
      await FirebaseFirestore.instance
          .collection('global_schedules')
          .doc(_selectedDay)
          .collection('classes')
          .add({
        'subject': _subjectController.text,
        'startTime': _startController.text, // e.g., "09:00 AM"
        'endTime': _endController.text,     // e.g., "10:00 AM"
        'room': _roomController.text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Schedule Added Successfully!")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Class to Timetable')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedDay,
              decoration: const InputDecoration(labelText: 'Select Day'),
              items: _days.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
              onChanged: (val) => setState(() => _selectedDay = val!),
            ),
            const SizedBox(height: 15),
            TextField(controller: _subjectController, decoration: const InputDecoration(labelText: 'Subject Name')),
            TextField(controller: _startController, decoration: const InputDecoration(labelText: 'Start Time (e.g. 09:00 AM)')),
            TextField(controller: _endController, decoration: const InputDecoration(labelText: 'End Time (e.g. 10:00 AM)')),
            TextField(controller: _roomController, decoration: const InputDecoration(labelText: 'Room Number')),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveSchedule,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Save to Timetable'),
            ),
          ],
        ),
      ),
    );
  }
}