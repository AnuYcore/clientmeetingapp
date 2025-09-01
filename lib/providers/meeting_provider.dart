import 'package:flutter/foundation.dart';
import '../models/meeting_model.dart';
import '../services/firebase_service.dart';

class MeetingProvider with ChangeNotifier {
  final List<Meeting> _meetings = [];
  bool _isLoading = false;
  final FirebaseService _firebaseService = FirebaseService();

  List<Meeting> get meetings {
    return [..._meetings];
  }

  List<Meeting> get upcomingMeetings {
    final now = DateTime.now();
    return _meetings
        .where((meeting) => meeting.dateTime.isAfter(now))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<Meeting> get pastMeetings {
    final now = DateTime.now();
    return _meetings
        .where((meeting) => meeting.dateTime.isBefore(now))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  bool get isLoading => _isLoading;

  Meeting findById(String id) {
    return _meetings.firstWhere((meeting) => meeting.id == id);
  }

  // Initialize with sample data including Google Meet links
  void initializeWithSampleData() {
    if (_meetings.isEmpty) {
      _meetings.addAll([
        Meeting(
          id: 'meeting-1',
          clientId: 'client-1',
          title: 'Project Kickoff Meeting',
          dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
          location: 'Google Meet',
          notes: 'Initial project discussion and planning',
          clientName: 'John Doe',
          meetingLink: 'https://meet.google.com/new',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'demo-user-1',
        ),
        Meeting(
          id: 'meeting-2',
          clientId: 'client-2',
          title: 'Design Review Session',
          dateTime: DateTime.now().add(const Duration(days: 2, hours: 10)),
          location: 'Google Meet',
          notes: 'Review of UI/UX designs and feedback',
          clientName: 'Jane Smith',
          meetingLink: 'https://meet.google.com/new',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'demo-user-1',
        ),
        Meeting(
          id: 'meeting-3',
          clientId: 'client-1',
          title: 'Progress Update Call',
          dateTime: DateTime.now().add(const Duration(hours: 3)),
          location: 'Google Meet',
          notes: 'Weekly progress update and next steps',
          clientName: 'John Doe',
          meetingLink: 'https://meet.google.com/new',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'demo-user-1',
        ),
        Meeting(
          id: 'meeting-4',
          clientId: 'client-2',
          title: 'Final Presentation',
          dateTime: DateTime.now().add(const Duration(days: 3, hours: 14)),
          location: 'Google Meet',
          notes: 'Final project presentation and Q&A session',
          clientName: 'Jane Smith',
          meetingLink: 'https://meet.google.com/new',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'demo-user-1',
        ),
      ]);
      notifyListeners();
      print('Sample meetings loaded: ${_meetings.length} meetings');
      print('Upcoming meetings: ${upcomingMeetings.length} meetings');
    }
  }

  // Initialize from Firebase realtime stream
  void startRealtimeSync() {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    _firebaseService.getMeetingsStream().listen((remoteMeetings) {
      _meetings
        ..clear()
        ..addAll(remoteMeetings);
      _isLoading = false;
      notifyListeners();
    });
  }

  void addMeeting(Meeting meeting) {
    // Ensure Google Meet link and location
    final meetingToSave = (meeting.meetingLink == null)
        ? meeting.copyWith(
            meetingLink: _generateGoogleMeetLink(),
            location: 'Google Meet',
          )
        : meeting.copyWith(location: 'Google Meet');

    // Save to Firestore; local list will update via stream
    _firebaseService.addMeeting(meetingToSave);
  }

  void updateMeeting(String id, Meeting newMeeting) {
    final index = _meetings.indexWhere((meeting) => meeting.id == id);
    if (index >= 0) {
      _meetings[index] = newMeeting;
      notifyListeners();
    }
  }

  void deleteMeeting(String id) {
    _meetings.removeWhere((meeting) => meeting.id == id);
    notifyListeners();
  }

  // Generate a Google Meet link
  String _generateGoogleMeetLink() {
    return 'https://meet.google.com/new';
  }
}