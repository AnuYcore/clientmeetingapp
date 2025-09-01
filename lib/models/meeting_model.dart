import 'package:intl/intl.dart';

enum MeetingStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
  postponed
}

enum MeetingType {
  inPerson,
  videoCall,
  phoneCall,
  hybrid
}

class MeetingParticipant {
  final String userId;
  final String name;
  final String email;
  final bool isHost;
  final DateTime joinedAt;
  final bool isOnline;

  MeetingParticipant({
    required this.userId,
    required this.name,
    required this.email,
    required this.isHost,
    required this.joinedAt,
    this.isOnline = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'isHost': isHost,
      'joinedAt': joinedAt.toIso8601String(),
      'isOnline': isOnline,
    };
  }

  factory MeetingParticipant.fromJson(Map<String, dynamic> json) {
    return MeetingParticipant(
      userId: json['userId'],
      name: json['name'],
      email: json['email'],
      isHost: json['isHost'] ?? false,
      joinedAt: DateTime.parse(json['joinedAt']),
      isOnline: json['isOnline'] ?? false,
    );
  }
}

class MeetingMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final String? attachmentUrl;
  final String? attachmentType;

  MeetingMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    this.attachmentUrl,
    this.attachmentType,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
    };
  }

  factory MeetingMessage.fromJson(Map<String, dynamic> json) {
    return MeetingMessage(
      id: json['id'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      attachmentUrl: json['attachmentUrl'],
      attachmentType: json['attachmentType'],
    );
  }
}

class Meeting {
  final String id;
  final String clientId;
  final String title;
  final DateTime dateTime;
  final String location;
  final String notes;
  final String clientName;
  final MeetingStatus status;
  final MeetingType type;
  final List<MeetingParticipant> participants;
  final List<MeetingMessage> messages;
  final String? meetingLink;
  final String? recordingUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final bool isRecurring;
  final String? recurrencePattern;

  Meeting({
    required this.id,
    required this.clientId,
    required this.title,
    required this.dateTime,
    required this.location,
    required this.notes,
    required this.clientName,
    this.status = MeetingStatus.scheduled,
    this.type = MeetingType.inPerson,
    this.participants = const [],
    this.messages = const [],
    this.meetingLink,
    this.recordingUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.isRecurring = false,
    this.recurrencePattern,
  });

  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  String get formattedTime {
    return DateFormat('hh:mm a').format(dateTime);
  }

  String get statusText {
    switch (status) {
      case MeetingStatus.scheduled:
        return 'Scheduled';
      case MeetingStatus.inProgress:
        return 'In Progress';
      case MeetingStatus.completed:
        return 'Completed';
      case MeetingStatus.cancelled:
        return 'Cancelled';
      case MeetingStatus.postponed:
        return 'Postponed';
    }
  }

  bool get isUpcoming {
    return dateTime.isAfter(DateTime.now()) && status == MeetingStatus.scheduled;
  }

  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'location': location,
      'notes': notes,
      'clientName': clientName,
      'status': status.index,
      'type': type.index,
      'participants': participants.map((p) => p.toJson()).toList(),
      'messages': messages.map((m) => m.toJson()).toList(),
      'meetingLink': meetingLink,
      'recordingUrl': recordingUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'createdBy': createdBy,
      'isRecurring': isRecurring,
      'recurrencePattern': recurrencePattern,
    };
  }

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'],
      clientId: json['clientId'],
      title: json['title'],
      dateTime: DateTime.parse(json['dateTime']),
      location: json['location'],
      notes: json['notes'],
      clientName: json['clientName'],
      status: MeetingStatus.values[json['status'] ?? 0],
      type: MeetingType.values[json['type'] ?? 0],
      participants: (json['participants'] as List<dynamic>?)
              ?.map((p) => MeetingParticipant.fromJson(p))
              .toList() ??
          [],
      messages: (json['messages'] as List<dynamic>?)
              ?.map((m) => MeetingMessage.fromJson(m))
              .toList() ??
          [],
      meetingLink: json['meetingLink'],
      recordingUrl: json['recordingUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      createdBy: json['createdBy'],
      isRecurring: json['isRecurring'] ?? false,
      recurrencePattern: json['recurrencePattern'],
    );
  }

  Meeting copyWith({
    String? id,
    String? clientId,
    String? title,
    DateTime? dateTime,
    String? location,
    String? notes,
    String? clientName,
    MeetingStatus? status,
    MeetingType? type,
    List<MeetingParticipant>? participants,
    List<MeetingMessage>? messages,
    String? meetingLink,
    String? recordingUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    bool? isRecurring,
    String? recurrencePattern,
  }) {
    return Meeting(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      clientName: clientName ?? this.clientName,
      status: status ?? this.status,
      type: type ?? this.type,
      participants: participants ?? this.participants,
      messages: messages ?? this.messages,
      meetingLink: meetingLink ?? this.meetingLink,
      recordingUrl: recordingUrl ?? this.recordingUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrencePattern: recurrencePattern ?? this.recurrencePattern,
    );
  }
}