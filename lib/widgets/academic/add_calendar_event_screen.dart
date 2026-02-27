import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddCalendarEventScreen extends StatefulWidget {
  const AddCalendarEventScreen({super.key});

  @override
  State<AddCalendarEventScreen> createState() => _AddCalendarEventScreenState();
}

class _AddCalendarEventScreenState extends State<AddCalendarEventScreen> {
  final _titleController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedType = 'Event';

  void _saveEvent() async {
    if (_titleController.text.isEmpty) return;

    await FirebaseFirestore.instance.collection('academic_calendar').add({
      'title': _titleController.text,
      'date': Timestamp.fromDate(_selectedDate),
      'type': _selectedType,
    });

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Calendar Event')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Event Title')),
            const SizedBox(height: 20),
            Row(
              children: [
                Text("Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}"),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => _selectedDate = picked);
                  },
                  child: const Text("Select Date"),
                )
              ],
            ),
            DropdownButtonFormField<String>(
              value: _selectedType,
              items: ['Event', 'Exam', 'Holiday'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
              decoration: const InputDecoration(labelText: 'Event Type'),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saveEvent,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text('Add to Calendar'),
            )
          ],
        ),
      ),
    );
  }
}