import 'package:cloud_firestore/cloud_firestore.dart';

class AcademicResult {
  final String id;
  final String subjectName;
  final String grade;
  final int credits;
  final String semester;

  AcademicResult({
    required this.id,
    required this.subjectName,
    required this.grade,
    required this.credits,
    required this.semester,
  });

  factory AcademicResult.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AcademicResult(
      id: doc.id,
      subjectName: data['subjectName'] ?? 'Unknown Subject',
      grade: data['grade'] ?? 'N/A',
      credits: (data['credits'] ?? 0) as int,
      semester: data['semester'] ?? '1',
    );
  }
}