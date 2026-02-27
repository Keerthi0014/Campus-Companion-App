import 'package:cloud_firestore/cloud_firestore.dart';

class AcademicClass {
  final String id;
  final String courseTitle; 
  final String startTime;
  final String room;        
  final String weekday;
  final String facultyName;
  final int attendanceCount;
  final int totalClasses;

  AcademicClass({
    required this.id,
    required this.courseTitle,
    required this.startTime,
    required this.room,
    required this.weekday,
    required this.facultyName,
    this.attendanceCount = 0,
    this.totalClasses = 0,
  });

  factory AcademicClass.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return AcademicClass(
      id: doc.id,
      courseTitle: data['courseName'] ?? 'No Title', 
      startTime: data['startTime'] ?? '',
      room: data['roomNumber'] ?? 'N/A', 
      weekday: data['weekday'] ?? '',
      facultyName: data['facultyName'] ?? 'Unknown',
      attendanceCount: (data['attendanceCount'] ?? 0) as int,
      totalClasses: (data['totalClasses'] ?? 0) as int,
    );
  }
}