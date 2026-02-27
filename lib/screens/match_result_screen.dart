import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MatchResultScreen extends StatelessWidget {
  final String lostItemId;
  const MatchResultScreen({super.key, required this.lostItemId});

  @override
  Widget build(BuildContext context) {
    return Scaffold( // FIX: Required to prevent black screen
      appBar: AppBar(title: const Text("AI Match Results")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('lost_items').doc(lostItemId).collection('matches').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Text("AI is scanning..."));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No matches yet."));

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return ListTile(title: Text(data['name']), subtitle: Text("Match: ${(data['score'] * 100).toStringAsFixed(1)}%"));
            }).toList(),
          );
        },
      ),
    );
  }
}