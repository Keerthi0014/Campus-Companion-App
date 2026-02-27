import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart'; // 1. Import Share Plus

class ItemCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const ItemCard({super.key, required this.data, required this.docId});

  // --- NEW: Share Function ---
  void _shareItem() {
    final String type = data['category'] == "LostAndFound" ? "LOST/FOUND" : "FREE EXCHANGE";
    final String message = 
        "📢 *Campus $type Alert!*\n\n"
        "📦 *Item:* ${data['title']}\n"
        "📝 *Details:* ${data['description']}\n"
        "📞 *Contact:* ${data['contact']}\n\n"
        "Sent via Campus Companion App";

    Share.share(message); // Opens the native share sheet
  }

  // ... (keep _contactOwner and _markAsResolved functions from previous steps) ...

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final bool isOwner = data['userId'] == currentUser?.uid;
    final bool isAvailable = data['isAvailable'] ?? true;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Badge
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBadge(data['category']),
                // 2. Add Share Icon here
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.grey, size: 20),
                  onPressed: _shareItem,
                ),
              ],
            ),
          ),

          // Image (if exists)
          if (data['imageUrl'] != null)
            ClipRRect(
              child: Image.network(data['imageUrl'], height: 180, width: double.infinity, fit: BoxFit.cover),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(data['description'] ?? '', style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),

          const Divider(height: 1),

          // Footer Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Contact: ${data['contact']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                if (isOwner && isAvailable)
                  TextButton.icon(
                    onPressed: () => _markAsResolved(context),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text("Mark Found"),
                  )
                else if (isAvailable)
                  ElevatedButton(
                    onPressed: () => _contactOwner(data['contact'] ?? ''),
                    child: const Text("Contact"),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String? category) {
    bool isLost = category == "LostAndFound";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isLost ? Colors.orange.shade100 : Colors.green.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(isLost ? "Lost & Found" : "Exchange", style: TextStyle(color: isLost ? Colors.orange.shade900 : Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}