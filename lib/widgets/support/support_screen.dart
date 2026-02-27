import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/user_provider.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _issueController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = "";
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  // --- Helper to launch phone/email ---
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not launch $url")),
      );
    }
  }

  // --- Submit Support Ticket ---
  Future<void> _submitTicket() async {
    if (_issueController.text.trim().isEmpty) return;

    setState(() => _isSubmitting = true);
    final user = FirebaseAuth.instance.currentUser;
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    try {
      await FirebaseFirestore.instance.collection('support_tickets').add({
        'studentId': user?.uid,
        'studentName': userProvider.userName ?? "Student",
        'issue': _issueController.text.trim(),
        'status': 'Pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      _issueController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Ticket raised successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Support & Faculty"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Search Bar ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search faculty by name or dept...",
                  prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                  suffixIcon: _searchQuery.isNotEmpty 
                      ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _searchController.clear()) 
                      : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text("Faculty Directory", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            
            _buildFacultyList(),

            const Divider(thickness: 1.5, height: 40),

            // --- Ticket Form (For Students) ---
            if (!userProvider.isAdmin) _buildTicketForm(),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Text("Active Tickets", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            
            _buildTicketList(userProvider.isAdmin),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFacultyList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('faculty_directory').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final filteredDocs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          final dept = (data['dept'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery) || dept.contains(_searchQuery);
        }).toList();

        if (filteredDocs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("No matching faculty found."),
          );
        }

        return Column(
          children: filteredDocs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.person, color: Colors.white)),
                title: Text(data['name'] ?? 'Unknown'),
                subtitle: Text(data['dept'] ?? 'General'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.phone, color: Colors.green), onPressed: () => _launchURL('tel:${data['phone']}')),
                    IconButton(icon: const Icon(Icons.email, color: Colors.blue), onPressed: () => _launchURL('mailto:${data['email']}')),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTicketForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Raise a Support Ticket", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _issueController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "Describe your issue...",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitTicket,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
              child: _isSubmitting ? const CircularProgressIndicator(color: Colors.white) : const Text("Submit Ticket"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketList(bool isAdmin) {
    final user = FirebaseAuth.instance.currentUser;
    Query query = FirebaseFirestore.instance.collection('support_tickets');
    if (!isAdmin) {
      query = query.where('studentId', isEqualTo: user?.uid);
    }
    query = query.orderBy('timestamp', descending: true);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        if (snapshot.data!.docs.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text("No tickets found."));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var doc = snapshot.data!.docs[index];
            var ticket = doc.data() as Map<String, dynamic>;
            bool resolved = ticket['status'] == 'Resolved';

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                title: Text(ticket['issue'] ?? ''),
                subtitle: Text("Status: ${ticket['status']}"),
                trailing: isAdmin && !resolved
                  ? TextButton(
                      onPressed: () => doc.reference.update({'status': 'Resolved'}),
                      child: const Text("Resolve"),
                    )
                  : Icon(resolved ? Icons.check_circle : Icons.pending, color: resolved ? Colors.green : Colors.orange),
              ),
            );
          },
        );
      },
    );
  }
}