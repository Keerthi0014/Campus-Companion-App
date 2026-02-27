// lib/models/schedule_event.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleEvent {
  final String id;
  final String title;
  final String location;
  final String startTime;
  final String endTime;
  final String dayOfWeek;
  final String courseCode;

  ScheduleEvent({
    required this.id,
    required this.title,
    required this.location,
    required this.startTime,
    required this.endTime,
    required this.dayOfWeek,
    required this.courseCode,
  });

  // Factory constructor to create a ScheduleEvent from a Firestore document
  factory ScheduleEvent.fromMap(Map<String, dynamic> data, String id) {
    return ScheduleEvent(
      id: id,
      title: data['title'] ?? 'No Title',
      location: data['location'] ?? 'Online',
      startTime: data['startTime'] ?? '00:00',
      endTime: data['endTime'] ?? '00:00',
      dayOfWeek: data['dayOfWeek'] ?? 'MON', // E.g., MON, TUE, WED
      courseCode: data['courseCode'] ?? '',
    );
  }
}
