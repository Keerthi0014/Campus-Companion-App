import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../match_result_screen.dart'; // FIX: Correct path

class LostItemReportScreen extends StatefulWidget {
  const LostItemReportScreen({super.key});
  @override
  State<LostItemReportScreen> createState() => _LostItemReportScreenState();
}

class _LostItemReportScreenState extends State<LostItemReportScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  Future<void> _submitReport() async {
    final user = FirebaseAuth.instance.currentUser;
    DocumentReference docRef = await FirebaseFirestore.instance.collection('lost_items').add({
      'name': _nameController.text.trim(),
      'description': _descController.text.trim(),
      'userId': user?.uid,
      'timestamp': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MatchResultScreen(lostItemId: docRef.id)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Lost Item")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Item Name")),
            const SizedBox(height: 16),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: "Description")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _submitReport, child: const Text("Scan for Matches")),
          ],
        ),
      ),
    );
  }
}