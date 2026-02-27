// lib/models/marketplace_item.dart (MODIFIED)

import 'package:cloud_firestore/cloud_firestore.dart';

class MarketplaceItem {
  final String id;
  final String title;
  final double price;
  final String description;
  final String userId;       // Mapped from sellerUid / postedByUid
  final String userEmail;    // Mapped from contactEmail
  final String imageUrl;
  final Timestamp timestamp; // Mapped from postedDate

  MarketplaceItem({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.userId,
    required this.userEmail,
    required this.imageUrl,
    required this.timestamp,
  });

  // Factory constructor to create an item from a Firestore document
  factory MarketplaceItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    // Safely get data from the document
    final data = doc.data() ?? {};
    
    // Helper function to safely read a field as String or default to empty string
    String safeString(String key) => data[key] as String? ?? '';

    // Helper function to safely read an ID, checking multiple keys
    String safeUserId() {
        return (data['sellerUid'] ?? data['postedByUid'] as String?) ?? 'unknown';
    }

    return MarketplaceItem(
      id: doc.id,
      title: safeString('title'),
      
      // Handles price: Maps 'price' from Firestore (as num) to Dart's double
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      
      description: safeString('description'),
      
      // FIX 1: Maps sellerUid or postedByUid (Firestore) to userId (Dart)
      userId: safeUserId(),
      
      // FIX 2: Maps contactEmail (Firestore) to userEmail (Dart)
      userEmail: safeString('contactEmail'),
      
      imageUrl: safeString('imageUrl'),
      
      // FIX 3: Maps postedDate (Firestore) to timestamp (Dart)
      timestamp: data['postedDate'] as Timestamp? ?? Timestamp.now(),
    );
  }
}