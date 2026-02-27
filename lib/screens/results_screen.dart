import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  // Default filter to show all semesters, or a specific one
  int? selectedSemester; 

  @override
  Widget build(BuildContext context) {
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Results'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No academic records found. Add fields in Firebase."));
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;
          
          // Pulling the GPA and Subjects you added via "Add Field"
          double gpa = (userData['gpa'] ?? 0.0).toDouble();
          List allSubjects = userData['subjects'] ?? [];

          // Logic for Semester Filtering
          List displayedSubjects = selectedSemester == null 
              ? allSubjects 
              : allSubjects.where((s) => s['semester'] == selectedSemester).toList();

          return Column(
            children: [
              // GPA Header Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30),
                decoration: const BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    const Text("OVERALL GPA", style: TextStyle(color: Colors.white70, letterSpacing: 1.2)),
                    Text(
                      gpa.toStringAsFixed(2),
                      style: const TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Semester Filter Chips
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      FilterChip(
                        label: const Text("All"),
                        selected: selectedSemester == null,
                        onSelected: (bool selected) => setState(() => selectedSemester = null),
                      ),
                      const SizedBox(width: 8),
                      // You can add more semester chips here
                      ...[1, 2, 3, 4, 5, 6, 7, 8].map((sem) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text("Sem $sem"),
                          selected: selectedSemester == sem,
                          onSelected: (bool selected) {
                            setState(() => selectedSemester = selected ? sem : null);
                          },
                        ),
                      )),
                    ],
                  ),
                ),
              ),

              // Subjects List
              Expanded(
                child: displayedSubjects.isEmpty
                    ? const Center(child: Text("No subjects found for this semester."))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: displayedSubjects.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          var sub = displayedSubjects[index];
                          return Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              title: Text(sub['name'] ?? 'Subject Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("Semester ${sub['semester']}"),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.deepPurple.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  sub['grade'] ?? 'N/A',
                                  style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}