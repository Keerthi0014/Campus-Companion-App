import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminApprovalScreen extends StatelessWidget {
  const AdminApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Handover"), backgroundColor: Colors.red),
      body: StreamBuilder<QuerySnapshot>(
        // Use a simple query with NO extra filters to test permissions first
        stream: FirebaseFirestore.instance.collection('matches').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            // This will now print the EXACT reason for the error
            return Center(child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Firebase Error: ${snapshot.error}"),
            ));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text("No matches found in database."));

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(data['itemName'] ?? "Unnamed Match"),
                  subtitle: Text("Status: ${data['status']}"),
                  trailing: ElevatedButton(
                    onPressed: () => FirebaseFirestore.instance
                        .collection('matches')
                        .doc(docs[index].id)
                        .update({'status': 'resolved'}),
                    child: const Text("Verify"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}