import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/meeting_model.dart';
import '../models/client_model.dart';
import '../models/user_model.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  IO.Socket? _socket;
  WebSocketChannel? _webSocketChannel;
  StreamController<MeetingUpdate>? _meetingUpdateController;
  StreamController<ClientUpdate>? _clientUpdateController;
  StreamController<UserUpdate>? _userUpdateController;
  StreamController<ChatMessage>? _chatMessageController;
  StreamController<NotificationUpdate>? _notificationController;

  bool _isConnected = false;
  String? _userId;
  String? _authToken;

  // Getters for streams
  Stream<MeetingUpdate> get meetingUpdates => 
      _meetingUpdateController?.stream ?? Stream.empty();
  Stream<ClientUpdate> get clientUpdates => 
      _clientUpdateController?.stream ?? Stream.empty();
  Stream<UserUpdate> get userUpdates => 
      _userUpdateController?.stream ?? Stream.empty();
  Stream<ChatMessage> get chatMessages => 
      _chatMessageController?.stream ?? Stream.empty();
  Stream<NotificationUpdate> get notifications => 
      _notificationController?.stream ?? Stream.empty();

  bool get isConnected => _isConnected;

  // Initialize the service
  Future<void> initialize({
    required String serverUrl,
    required String userId,
    required String authToken,
  }) async {
    _userId = userId;
    _authToken = authToken;

    // Initialize stream controllers
    _meetingUpdateController = StreamController<MeetingUpdate>.broadcast();
    _clientUpdateController = StreamController<ClientUpdate>.broadcast();
    _userUpdateController = StreamController<UserUpdate>.broadcast();
    _chatMessageController = StreamController<ChatMessage>.broadcast();
    _notificationController = StreamController<NotificationUpdate>.broadcast();

    // Connect to WebSocket server
    await _connectToServer(serverUrl);
  }

  Future<void> _connectToServer(String serverUrl) async {
    try {
      // Using Socket.IO for better reliability
      _socket = IO.io(serverUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'auth': {
          'token': _authToken,
          'userId': _userId,
        },
      });

      _socket!.onConnect((_) {
        _isConnected = true;
        print('Connected to real-time server');
        _setupEventListeners();
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        print('Disconnected from real-time server');
      });

      _socket!.onError((error) {
        print('Socket error: $error');
        _isConnected = false;
      });

      _socket!.connect();
    } catch (e) {
      print('Error connecting to real-time server: $e');
      _isConnected = false;
    }
  }

  void _setupEventListeners() {
    // Meeting updates
    _socket!.on('meeting_update', (data) {
      final update = MeetingUpdate.fromJson(data);
      _meetingUpdateController?.add(update);
    });

    // Client updates
    _socket!.on('client_update', (data) {
      final update = ClientUpdate.fromJson(data);
      _clientUpdateController?.add(update);
    });

    // User updates
    _socket!.on('user_update', (data) {
      final update = UserUpdate.fromJson(data);
      _userUpdateController?.add(update);
    });

    // Chat messages
    _socket!.on('chat_message', (data) {
      final message = ChatMessage.fromJson(data);
      _chatMessageController?.add(message);
    });

    // Notifications
    _socket!.on('notification', (data) {
      final notification = NotificationUpdate.fromJson(data);
      _notificationController?.add(notification);
    });
  }

  // Join a meeting room
  void joinMeeting(String meetingId) {
    if (_isConnected) {
      _socket!.emit('join_meeting', {'meetingId': meetingId});
    }
  }

  // Leave a meeting room
  void leaveMeeting(String meetingId) {
    if (_isConnected) {
      _socket!.emit('leave_meeting', {'meetingId': meetingId});
    }
  }

  // Send a chat message
  void sendChatMessage(String meetingId, String message, {String? attachmentUrl}) {
    if (_isConnected) {
      _socket!.emit('send_message', {
        'meetingId': meetingId,
        'message': message,
        'attachmentUrl': attachmentUrl,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  }

  // Update meeting status
  void updateMeetingStatus(String meetingId, MeetingStatus status) {
    if (_isConnected) {
      _socket!.emit('update_meeting_status', {
        'meetingId': meetingId,
        'status': status.index,
      });
    }
  }

  // Update user online status
  void updateOnlineStatus(bool isOnline) {
    if (_isConnected) {
      _socket!.emit('update_online_status', {
        'isOnline': isOnline,
        'lastSeen': DateTime.now().toIso8601String(),
      });
    }
  }

  // Subscribe to client updates
  void subscribeToClient(String clientId) {
    if (_isConnected) {
      _socket!.emit('subscribe_client', {'clientId': clientId});
    }
  }

  // Unsubscribe from client updates
  void unsubscribeFromClient(String clientId) {
    if (_isConnected) {
      _socket!.emit('unsubscribe_client', {'clientId': clientId});
    }
  }

  // Disconnect from server
  Future<void> disconnect() async {
    _isConnected = false;
    _socket?.disconnect();
    _socket?.dispose();
    _webSocketChannel?.sink.close();
    
    await _meetingUpdateController?.close();
    await _clientUpdateController?.close();
    await _userUpdateController?.close();
    await _chatMessageController?.close();
    await _notificationController?.close();
  }
}

// Data classes for real-time updates
class MeetingUpdate {
  final String meetingId;
  final MeetingUpdateType type;
  final Meeting? meeting;
  final String? message;

  MeetingUpdate({
    required this.meetingId,
    required this.type,
    this.meeting,
    this.message,
  });

  factory MeetingUpdate.fromJson(Map<String, dynamic> json) {
    return MeetingUpdate(
      meetingId: json['meetingId'],
      type: MeetingUpdateType.values[json['type']],
      meeting: json['meeting'] != null 
          ? Meeting.fromJson(json['meeting']) 
          : null,
      message: json['message'],
    );
  }
}

enum MeetingUpdateType {
  created,
  updated,
  deleted,
  statusChanged,
  participantJoined,
  participantLeft,
}

class ClientUpdate {
  final String clientId;
  final ClientUpdateType type;
  final Client? client;
  final String? message;

  ClientUpdate({
    required this.clientId,
    required this.type,
    this.client,
    this.message,
  });

  factory ClientUpdate.fromJson(Map<String, dynamic> json) {
    return ClientUpdate(
      clientId: json['clientId'],
      type: ClientUpdateType.values[json['type']],
      client: json['client'] != null 
          ? Client.fromJson(json['client']) 
          : null,
      message: json['message'],
    );
  }
}

enum ClientUpdateType {
  created,
  updated,
  deleted,
  statusChanged,
  onlineStatusChanged,
}

class UserUpdate {
  final String userId;
  final UserUpdateType type;
  final User? user;
  final String? message;

  UserUpdate({
    required this.userId,
    required this.type,
    this.user,
    this.message,
  });

  factory UserUpdate.fromJson(Map<String, dynamic> json) {
    return UserUpdate(
      userId: json['userId'],
      type: UserUpdateType.values[json['type']],
      user: json['user'] != null 
          ? User.fromJson(json['user']) 
          : null,
      message: json['message'],
    );
  }
}

enum UserUpdateType {
  online,
  offline,
  updated,
  typing,
}

class ChatMessage {
  final String id;
  final String meetingId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final String? attachmentUrl;
  final String? attachmentType;

  ChatMessage({
    required this.id,
    required this.meetingId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    this.attachmentUrl,
    this.attachmentType,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      meetingId: json['meetingId'],
      senderId: json['senderId'],
      senderName: json['senderName'],
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
      attachmentUrl: json['attachmentUrl'],
      attachmentType: json['attachmentType'],
    );
  }
}

class NotificationUpdate {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  NotificationUpdate({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.data,
  });

  factory NotificationUpdate.fromJson(Map<String, dynamic> json) {
    return NotificationUpdate(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      type: NotificationType.values[json['type']],
      timestamp: DateTime.parse(json['timestamp']),
      data: json['data'],
    );
  }
}

enum NotificationType {
  meetingReminder,
  meetingUpdate,
  newMessage,
  clientUpdate,
  system,
}
