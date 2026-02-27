import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // Replace with your actual Gemini API Key from Google AI Studio
  final String _apiKey = "AIzaSyDNhkRU5rS3mHUaAIdgvzemfvxxu0pvSn4"; 

  Future<String> uploadAndAnalyze(File imageFile) async {
    try {
      // 1. Upload the image to Firebase Storage
      final fileName = 'found_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child('found_items/$fileName');
      await ref.putFile(imageFile);
      final url = await ref.getDownloadURL();

      // 2. Initialize Gemini 1.5 Flash
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
      
      // 3. Prepare the prompt and image data
      final prompt = TextPart("Describe this found item objectively. Mention color, brand, and material.");
      final imageBytes = await imageFile.readAsBytes();
      
      final response = await model.generateContent([
        Content.multi([prompt, DataPart('image/jpeg', imageBytes)])
      ]);

      final description = response.text ?? "No description generated";
      
      // 4. Store the URL and description in Firestore
      await FirebaseFirestore.instance.collection('found_items').add({
        'imageUrl': url,
        'description': description,
        'timestamp': FieldValue.serverTimestamp(),
      });
      
      return description;
    } catch (e) {
      return "Error: $e";
    }
  }
}