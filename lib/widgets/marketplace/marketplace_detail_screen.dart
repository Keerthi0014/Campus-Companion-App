// lib/widgets/marketplace/marketplace_detail_screen.dart (FINAL CODE with Contact Fix)

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:campus_companion_app/models/marketplace_item.dart';

class MarketplaceDetailScreen extends StatelessWidget {
  final MarketplaceItem item;

  const MarketplaceDetailScreen({super.key, required this.item});

  // Helper to format the price
  String get formattedPrice {
    final format = NumberFormat.currency(locale: 'en_US', symbol: '\$'); 
    return format.format(item.price);
  }

  // Helper to format the date
  String get formattedDate {
    final date = item.timestamp.toDate();
    return DateFormat.yMMMd().add_jm().format(date); 
  }

  // --- Widget to Fetch and Display Seller Profile (Contact Fix) ---
  Widget _buildSellerDetails(BuildContext context, String sellerId) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isSeller = currentUserId == sellerId;

    if (isSeller) {
      // Logic for when YOU are the seller 
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Seller Information:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.person, size: 20, color: Colors.blueGrey),
              SizedBox(width: 10),
              Text(
                'This is your listing.',
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ],
          ),
        ],
      );
    }

    // Logic for when you are NOT the seller (Performs fetch)
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(sellerId).snapshots(),
      
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Text('Seller profile not found.', style: TextStyle(color: Colors.red));
        }

        final sellerData = snapshot.data!.data();
        
        // Data Retrieval: Fetches contactNumber, which should now exist in /users
        final sellerName = sellerData?['email']?.toString().split('@')[0] ?? 'Unknown Seller';
        final rollNumber = sellerData?['rollNumber'] ?? 'N/A';
        final contactNumber = sellerData?['contactNumber'] ?? 'N/A'; 
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seller Information:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // Seller Name/Alias (using email prefix)
            Row(
              children: [
                const Icon(Icons.person_pin, size: 20, color: Colors.grey),
                const SizedBox(width: 10),
                Text(
                  'Name/Alias: $sellerName',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 5),

            // Seller Email (from Marketplace Item)
            Row(
              children: [
                const Icon(Icons.email, size: 20, color: Colors.grey),
                const SizedBox(width: 10),
                Text(
                  'Email: ${item.userEmail}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 5),

            // Seller Contact Number
            Row(
              children: [
                const Icon(Icons.phone, size: 20, color: Colors.grey),
                const SizedBox(width: 10),
                Text(
                  'Contact: $contactNumber', 
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 5),

            // Roll Number
            Row(
              children: [
                const Icon(Icons.verified_user, size: 20, color: Colors.grey),
                const SizedBox(width: 10),
                Text(
                  'Roll Number: $rollNumber',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
  // --- End Seller Details Widget ---

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isSeller = currentUserId == item.userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Item Image (Large Display)
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: Image.network(
                item.imageUrl,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: double.infinity,
                  height: 300,
                  color: Colors.grey[300],
                  child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 2. Price and Title
            Text(
              formattedPrice,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            const Divider(height: 30),

            // 3. Description Section
            const Text(
              'Description:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              style: TextStyle(fontSize: 16, color: Colors.grey[800]),
            ),
            const Divider(height: 30),

            // 4. Seller Details Section (Uses the new fetching widget)
            _buildSellerDetails(context, item.userId),
            
            // Posting Date (always show)
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.access_time, size: 20, color: Colors.grey),
                const SizedBox(width: 10),
                Text(
                  'Posted on: $formattedDate',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            
            const SizedBox(height: 40),

            // 5. Action Button (Message Seller / Manage Listing)
            if (isSeller)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // This is the button for the owner to manage the listing
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Manage Listing functionality (Edit/Delete) to be implemented.')),
                    );
                  },
                  icon: const Icon(Icons.delete, size: 24),
                  label: const Text('Manage Listing', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.red[700],
                    foregroundColor: Colors.white,
                  ),
                ),
              )
            else 
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // This is the button for the buyer to contact the seller
                    Navigator.of(context).pushNamed(
                      '/chat',
                      arguments: {
                        'receiverId': item.userId,
                        'receiverEmail': item.userEmail,
                      },
                    );
                  },
                  icon: const Icon(Icons.message, size: 24),
                  label: const Text('Message Seller', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}