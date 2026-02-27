import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:campus_companion_app/models/result_model.dart';
import 'add_result_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  double _getGradePoints(String grade) {
    switch (grade.toUpperCase()) {
      case 'O': return 10.0;
      case 'A+': return 9.0;
      case 'A': return 8.0;
      case 'B+': return 7.0;
      case 'B': return 6.0;
      case 'C': return 5.0;
      default: return 0.0;
    }
  }

  Future<void> _generatePdf(List<AcademicResult> results, double gpa) async {
    final pdf = pw.Document();
    pdf.addPage(pw.Page(
      build: (pw.Context context) => pw.Column(
        children: [
          pw.Header(level: 0, child: pw.Text('Academic Results Report')),
          pw.Text('Cumulative GPA: ${gpa.toStringAsFixed(2)}'),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['Subject', 'Sem', 'Credits', 'Grade'],
            data: results.map((r) => [r.subjectName, r.semester, r.credits, r.grade]).toList(),
          ),
        ],
      ),
    ));
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnap) {
        final isAdmin = (userSnap.data?.data() as Map?)?['userType'] == 'admin';

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(uid).collection('results').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final results = snapshot.data!.docs.map((d) => AcademicResult.fromFirestore(d)).toList();

            double pts = 0; int creds = 0;
            for (var r in results) { pts += (_getGradePoints(r.grade) * r.credits); creds += r.credits; }
            double gpa = creds > 0 ? pts / creds : 0.0;

            return Scaffold(
              appBar: AppBar(
                title: const Text('My Results'),
                actions: [IconButton(icon: const Icon(Icons.download), onPressed: () => _generatePdf(results, gpa))],
              ),
              floatingActionButton: isAdmin ? FloatingActionButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AddResultScreen())),
                child: const Icon(Icons.add),
              ) : null,
              body: Column(
                children: [
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(30), color: Colors.deepPurple,
                    child: Column(children: [
                      const Text('GPA', style: TextStyle(color: Colors.white70)),
                      Text(gpa.toStringAsFixed(2), style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (c, i) => ListTile(
                        title: Text(results[i].subjectName),
                        subtitle: Text('Sem ${results[i].semester}'),
                        trailing: Text(results[i].grade, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}