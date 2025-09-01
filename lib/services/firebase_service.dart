import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../models/meeting_model.dart';
import '../models/client_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  // Collections
  CollectionReference get _meetingsCollection => _firestore.collection('meetings');
  CollectionReference get _clientsCollection => _firestore.collection('clients');
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _chatMessagesCollection => _firestore.collection('chat_messages');

  // Real-time streams
  Stream<List<Meeting>> getMeetingsStream() {
    return _meetingsCollection
        .orderBy('dateTime', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Meeting.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Stream<List<Client>> getClientsStream() {
    return _clientsCollection
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Client.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Stream<List<User>> getUsersStream() {
    return _usersCollection
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return User.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Stream<Meeting?> getMeetingStream(String meetingId) {
    return _meetingsCollection
        .doc(meetingId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return Meeting.fromJson({...data, 'id': doc.id});
      }
      return null;
    });
  }

  Stream<List<MeetingMessage>> getMeetingMessagesStream(String meetingId) {
    return _chatMessagesCollection
        .where('meetingId', isEqualTo: meetingId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return MeetingMessage.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  // CRUD operations for meetings
  Future<void> addMeeting(Meeting meeting) async {
    await _meetingsCollection.add(meeting.toJson());
  }

  Future<void> updateMeeting(String meetingId, Meeting meeting) async {
    await _meetingsCollection.doc(meetingId).update(meeting.toJson());
  }

  Future<void> deleteMeeting(String meetingId) async {
    await _meetingsCollection.doc(meetingId).delete();
  }

  Future<Meeting?> getMeeting(String meetingId) async {
    final doc = await _meetingsCollection.doc(meetingId).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return Meeting.fromJson({...data, 'id': doc.id});
    }
    return null;
  }

  // CRUD operations for clients
  Future<void> addClient(Client client) async {
    await _clientsCollection.add(client.toJson());
  }

  Future<void> updateClient(String clientId, Client client) async {
    await _clientsCollection.doc(clientId).update(client.toJson());
  }

  Future<void> deleteClient(String clientId) async {
    await _clientsCollection.doc(clientId).delete();
  }

  Future<Client?> getClient(String clientId) async {
    final doc = await _clientsCollection.doc(clientId).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return Client.fromJson({...data, 'id': doc.id});
    }
    return null;
  }

  // CRUD operations for users
  Future<void> addUser(User user) async {
    await _usersCollection.doc(user.id).set(user.toJson());
  }

  Future<void> updateUser(String userId, User user) async {
    await _usersCollection.doc(userId).update(user.toJson());
  }

  Future<void> deleteUser(String userId) async {
    await _usersCollection.doc(userId).delete();
  }

  Future<User?> getUser(String userId) async {
    final doc = await _usersCollection.doc(userId).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      return User.fromJson({...data, 'id': doc.id});
    }
    return null;
  }

  // Chat operations
  Future<void> addChatMessage(MeetingMessage message) async {
    await _chatMessagesCollection.add(message.toJson());
  }

  Future<void> deleteChatMessage(String messageId) async {
    await _chatMessagesCollection.doc(messageId).delete();
  }

  // Meeting participants
  Future<void> addMeetingParticipant(String meetingId, MeetingParticipant participant) async {
    await _meetingsCollection
        .doc(meetingId)
        .collection('participants')
        .doc(participant.userId)
        .set(participant.toJson());
  }

  Future<void> removeMeetingParticipant(String meetingId, String userId) async {
    await _meetingsCollection
        .doc(meetingId)
        .collection('participants')
        .doc(userId)
        .delete();
  }

  Stream<List<MeetingParticipant>> getMeetingParticipantsStream(String meetingId) {
    return _meetingsCollection
        .doc(meetingId)
        .collection('participants')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return MeetingParticipant.fromJson({...data, 'userId': doc.id});
      }).toList();
    });
  }

  // Search operations
  Future<List<Meeting>> searchMeetings(String query) async {
    final snapshot = await _meetingsCollection
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThan: query + '\uf8ff')
        .get();
    
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Meeting.fromJson({...data, 'id': doc.id});
    }).toList();
  }

  Future<List<Client>> searchClients(String query) async {
    final snapshot = await _clientsCollection
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThan: query + '\uf8ff')
        .get();
    
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Client.fromJson({...data, 'id': doc.id});
    }).toList();
  }

  // User authentication
  Future<firebase_auth.UserCredential> signInWithEmailAndPassword(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<firebase_auth.UserCredential> createUserWithEmailAndPassword(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  firebase_auth.User? get currentUser => _auth.currentUser;

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  // Batch operations
  Future<void> batchUpdateMeetings(List<Meeting> meetings) async {
    final batch = _firestore.batch();
    
    for (final meeting in meetings) {
      final docRef = _meetingsCollection.doc(meeting.id);
      batch.update(docRef, meeting.toJson());
    }
    
    await batch.commit();
  }

  // Real-time presence
  Future<void> updateUserPresence(String userId, bool isOnline) async {
    await _usersCollection.doc(userId).update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  // Meeting status updates
  Future<void> updateMeetingStatus(String meetingId, MeetingStatus status) async {
    await _meetingsCollection.doc(meetingId).update({
      'status': status.index,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Client status updates
  Future<void> updateClientStatus(String clientId, ClientStatus status) async {
    await _clientsCollection.doc(clientId).update({
      'status': status.index,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
