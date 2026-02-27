import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
// Use the package import to avoid "path not found" errors
import 'package:campus_companion_app/services/ai_service.dart';

class ReportItemScreen extends StatefulWidget {
  const ReportItemScreen({super.key});

  @override
  State<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends State<ReportItemScreen> {
  File? _selectedImage;
  bool _isAnalyzing = false;
  String _aiDescription = "";
  final AIService _aiService = AIService();
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70, // Optimized for faster upload
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _aiDescription = ""; 
        });
      }
    } catch (e) {
      _showSnackBar("Error picking image: $e");
    }
  }

  Future<void> _submitAndAnalyze() async {
    if (_selectedImage == null) {
      _showSnackBar("Please capture an image first!");
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      // Calls the logic to upload to Storage and get Gemini description
      final result = await _aiService.uploadAndAnalyze(_selectedImage!);
      setState(() {
        _aiDescription = result;
      });
      _showSnackBar("Item analyzed and stored!");
    } catch (e) {
      _showSnackBar("Analysis failed: $e");
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Found an Item")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Fixed: Using Image.file instead of Image.all
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.image_search, size: 80, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Camera"),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text("Gallery"),
                ),
              ],
            ),
            const SizedBox(height: 25),
            if (_isAnalyzing)
              const CircularProgressIndicator()
            else if (_aiDescription.isNotEmpty)
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text("AI Summary: $_aiDescription", 
                    style: const TextStyle(fontStyle: FontStyle.italic)),
                ),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null : _submitAndAnalyze,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Confirm & Upload Found Item"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}