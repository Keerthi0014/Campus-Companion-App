import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatelessWidget {
  final String chatRoomId;
  final String receiverName;

  const ChatScreen({super.key, required this.chatRoomId, required this.receiverName});

  @override
  Widget build(BuildContext context) {
    final TextEditingController _controller = TextEditingController();
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: Text("Chat: $receiverName")),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('claims_chat').doc(chatRoomId)
                  .collection('messages').orderBy('timestamp', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                return ListView.builder(
                  reverse: true,
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var msg = snapshot.data!.docs[index];
                    bool isMe = msg['senderId'] == uid;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue[100] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(msg['text']),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _controller, decoration: const InputDecoration(hintText: "Enter message..."))),
                IconButton(icon: const Icon(Icons.send), onPressed: () {
                  if (_controller.text.isNotEmpty) {
                    FirebaseFirestore.instance.collection('claims_chat').doc(chatRoomId).collection('messages').add({
                      'senderId': uid, 'text': _controller.text, 'timestamp': FieldValue.serverTimestamp(),
                    });
                    _controller.clear();
                  }
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}