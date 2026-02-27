import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationSenderScreen extends StatefulWidget {
  const NotificationSenderScreen({super.key});

  @override
  State<NotificationSenderScreen> createState() => _NotificationSenderScreenState();
}

class _NotificationSenderScreenState extends State<NotificationSenderScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSending = false;

  Future<void> _sendNotification() async {
    if (_titleController.text.isEmpty || _messageController.text.isEmpty) return;

    setState(() => _isSending = true);

    try {
      // Admin-only capability: Writing to global notifications
      await FirebaseFirestore.instance.collection('notifications').add({
        'title': _titleController.text,
        'message': _messageController.text,
        'timestamp': FieldValue.serverTimestamp(),
        'sender': 'College Administration',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Notification sent to all students!")),
        );
        _titleController.clear();
        _messageController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to send: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Broadcast Notification"), backgroundColor: Colors.redAccent),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title (e.g., Holiday Alert)"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(labelText: "Message Body"),
              maxLines: 4,
            ),
            const SizedBox(height: 30),
            _isSending 
              ? const CircularProgressIndicator() 
              : ElevatedButton.icon(
                  onPressed: _sendNotification,
                  icon: const Icon(Icons.send),
                  label: const Text("Send to All Students"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                ),
          ],
        ),
      ),
    );
  }
}