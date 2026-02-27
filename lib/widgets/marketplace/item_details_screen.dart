import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// You will need to add url_launcher: ^6.2.5 to your pubspec.yaml for this
import 'package:url_launcher/url_launcher.dart';

class ItemDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> itemData;

  const ItemDetailsScreen({super.key, required this.itemData});

  // Function to open WhatsApp
  Future<void> _contactSeller(BuildContext context) async {
    final sellerId = itemData['userId'];
    
    // 1. Fetch seller's phone number from their user profile
    final sellerDoc = await FirebaseFirestore.instance.collection('users').doc(sellerId).get();
    final phoneNumber = sellerDoc.data()?['phone'];

    if (phoneNumber == null || phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Seller hasn't provided a phone number.")),
      );
      return;
    }

    // 2. Format WhatsApp URL
    final message = "Hi, I'm interested in your item: ${itemData['title']}";
    final whatsappUrl = Uri.parse("https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}");

    // 3. Launch URL
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open WhatsApp.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(itemData['title'] ?? 'Item Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Image Placeholder
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.image, size: 100, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          Text(
            itemData['title'] ?? '',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          
          Text(
            "₹${itemData['price']}",
            style: const TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          
          Chip(label: Text(itemData['category'] ?? 'Other')),
          const Divider(height: 30),
          
          const Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(itemData['description'] ?? 'No description provided.'),
          
          const SizedBox(height: 40),
          
          // --- CONTACT BUTTON ---
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _contactSeller(context),
              icon: const Icon(Icons.chat),
              label: const Text("Contact Seller via WhatsApp"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}