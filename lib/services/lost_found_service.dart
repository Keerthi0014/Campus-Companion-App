import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LostFoundService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> submitItem({
    required String type,
    required String category,
    required String name,
    required String description,
    required DateTime date,
    required String location,
    required File imageFile,
    double? price,
  }) async {
    // 1. Upload to Storage
    String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    Reference ref = _storage.ref().child('${type}_items/$fileName');
    UploadTask uploadTask = ref.putFile(imageFile);
    String imageUrl = await (await uploadTask).ref.getDownloadURL();

    // 2. Determine Collection
    String collection = (type == 'lost') ? 'lost_items' : 'found_items';
    DocumentReference docRef = _db.collection(collection).doc();
    
    // 3. Save Data
    await docRef.set({
      'id': docRef.id,
      'userId': uid,
      'type': type,
      'category': category,
      'name': name,
      'description': description, // Now correctly saved
      'date': Timestamp.fromDate(date),
      'location': location, // Now correctly saved
      'imageUrl': imageUrl,
      'price': price ?? 0,
      'status': (type == 'lost') ? 'waiting' : (type == 'exchange' ? 'available' : 'holding'),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 4. Trigger Matching
    if (type != 'exchange') {
       // Automatic matching logic here...
    }
  }
}