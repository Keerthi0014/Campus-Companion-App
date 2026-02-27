import 'package:flutter/material.dart';

class InternshipScreen extends StatefulWidget {
  const InternshipScreen({super.key});

  @override
  State<InternshipScreen> createState() => _InternshipScreenState();
}

class _InternshipScreenState extends State<InternshipScreen> {
  // 1. Controller for the search field
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  final List<Map<String, dynamic>> _allInternships = [
    {
      "role": "Software Engineering Intern",
      "company": "Google",
      "location": "Hyderabad (Remote)",
      "stipend": "₹50,000/mo",
      "duration": "3 Months",
      "tags": ["Remote", "Paid", "Urgent"],
      "logo": Icons.code,
    },
    {
      "role": "UI/UX Design Intern",
      "company": "Adobe",
      "location": "Bangalore",
      "stipend": "₹35,000/mo",
      "duration": "6 Months",
      "tags": ["Design", "On-site"],
      "logo": Icons.palette,
    },
    {
      "role": "Data Analyst Intern",
      "company": "Microsoft",
      "location": "Chennai",
      "stipend": "Unpaid",
      "duration": "2 Months",
      "tags": ["Data", "Mentorship"],
      "logo": Icons.analytics,
    },
  ];

  // 2. Filter logic
  List<Map<String, dynamic>> get _filteredInternships {
    if (_searchQuery.isEmpty) {
      return _allInternships;
    }
    return _allInternships.where((internship) {
      final role = internship['role'].toLowerCase();
      final company = internship['company'].toLowerCase();
      return role.contains(_searchQuery.toLowerCase()) || 
             company.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Internships', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 3. Search Bar UI
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search by role or company...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() { _searchQuery = ""; });
                      },
                    )
                  : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
          ),

          // 4. Results List
          Expanded(
            child: _filteredInternships.isEmpty
              ? const Center(child: Text("No internships found matching your search."))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredInternships.length,
                  itemBuilder: (context, index) {
                    final job = _filteredInternships[index];
                    return _buildInternshipCard(job);
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildInternshipCard(Map<String, dynamic> job) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue[50],
                  child: Icon(job['logo'], color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job['role'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(job['company'], style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text("${job['location']} • ${job['duration']} • ${job['stipend']}", 
                 style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Apply Now"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}