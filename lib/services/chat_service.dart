import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Create or get an existing chat room
  Future<String> getOrCreateChat(String receiverId, String itemId) async {
    // Generate a unique room ID based on users and item
    List<String> ids = [_currentUserId, receiverId];
    ids.sort();
    String chatRoomId = "${ids.join("_")}_$itemId";

    DocumentReference roomRef = _db.collection('claims_chat').doc(chatRoomId);
    
    // Initialize room if it doesn't exist
    await roomRef.set({
      'participants': [_currentUserId, receiverId],
      'itemId': itemId,
      'lastMessage': 'Claim request initiated',
      'timestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return chatRoomId;
  }

  // Send a message
  Future<void> sendMessage(String chatRoomId, String message) async {
    await _db.collection('claims_chat').doc(chatRoomId).collection('messages').add({
      'senderId': _currentUserId,
      'text': message,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Update last message in the main room doc
    await _db.collection('claims_chat').doc(chatRoomId).update({
      'lastMessage': message,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}