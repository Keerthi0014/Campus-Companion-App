import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddResultScreen extends StatefulWidget {
  const AddResultScreen({super.key});
  @override
  State<AddResultScreen> createState() => _AddResultScreenState();
}

class _AddResultScreenState extends State<AddResultScreen> {
  final _sub = TextEditingController();
  final _cre = TextEditingController();
  final _sem = TextEditingController();
  String _grade = 'A';

  void _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await FirebaseFirestore.instance.collection('users').doc(uid).collection('results').add({
      'subjectName': _sub.text,
      'credits': int.parse(_cre.text),
      'semester': _sem.text,
      'grade': _grade,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Result')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _sub, decoration: const InputDecoration(labelText: 'Subject')),
            TextField(controller: _cre, decoration: const InputDecoration(labelText: 'Credits'), keyboardType: TextInputType.number),
            TextField(controller: _sem, decoration: const InputDecoration(labelText: 'Semester')),
            DropdownButton<String>(
              value: _grade,
              items: ['O', 'A+', 'A', 'B+', 'B'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _grade = v!),
            ),
            ElevatedButton(onPressed: _save, child: const Text('Save Result'))
          ],
        ),
      ),
    );
  }
}