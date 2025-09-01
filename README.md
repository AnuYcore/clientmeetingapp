# Client Meeting App - Real-time Edition

A Flutter application for managing client meetings with real-time features including live chat, notifications, and collaborative meeting management.

## Features

### Real-time Features
- **Live Chat**: Real-time messaging during meetings
- **Push Notifications**: Instant notifications for meeting updates
- **Live Status Updates**: Real-time meeting status changes
- **Online Presence**: See who's online and available
- **Collaborative Notes**: Shared meeting notes and updates

### Core Features
- **User Authentication**: Firebase Authentication with company email validation
- **Meeting Management**: Create, edit, and manage meetings
- **Client Management**: Add and manage client information
- **Meeting Types**: Support for in-person, video call, phone call, and hybrid meetings
- **Meeting Status Tracking**: Scheduled, in progress, completed, cancelled, postponed
- **Participant Management**: Add/remove meeting participants

## Firebase Setup

This app uses Firebase for backend services:

### Services Used
- **Firebase Authentication**: User login and registration
- **Cloud Firestore**: Real-time database for meetings, clients, and users
- **Firebase Cloud Messaging**: Push notifications
- **Firebase Hosting**: Web deployment (optional)

### Configuration
The app is already configured with Firebase. The configuration files are:
- `lib/firebase_options.dart` - Firebase configuration for all platforms
- `firebase.json` - Firebase project configuration
- `.firebaserc` - Firebase project reference

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Firebase CLI
- FlutterFire CLI

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd clientmeetingapp/meeting
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Firebase Setup (Already Done)

The Firebase project is already configured. If you need to set up a new Firebase project:

1. **Install Firebase CLI**
   ```bash
   npm install -g firebase-tools
   ```

2. **Login to Firebase**
   ```bash
   firebase login
   ```

3. **Initialize Firebase**
   ```bash
   firebase init
   ```

4. **Configure FlutterFire**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## Project Structure

```
lib/
├── models/
│   ├── meeting_model.dart      # Meeting data model with real-time features
│   ├── client_model.dart       # Client data model
│   └── user_model.dart         # User data model
├── providers/
│   ├── auth_provider.dart      # Firebase Authentication provider
│   ├── client_provider.dart    # Client management provider
│   └── meeting_provider.dart   # Meeting management provider
├── services/
│   ├── firebase_service.dart   # Firebase database operations
│   ├── realtime_service.dart   # WebSocket real-time communication
│   └── notification_service.dart # Push notification handling
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home_screen.dart
│   ├── meetings_screen.dart
│   ├── clients_screen.dart
│   ├── add_meeting_screen.dart
│   ├── add_client_screen.dart
│   └── meeting_chat_screen.dart # Real-time chat interface
├── widgets/
│   ├── meeting_list_item.dart
│   └── client_list_item.dart
├── firebase_options.dart       # Firebase configuration
└── main.dart                   # App entry point
```

## Real-time Features Implementation

### WebSocket Communication
The app uses Socket.IO for real-time communication:
- Meeting updates in real-time
- Live chat during meetings
- User presence tracking
- Instant notifications

### Firebase Firestore
Real-time database operations:
- Live meeting data synchronization
- Client information updates
- User profile management
- Chat message storage

### Push Notifications
Firebase Cloud Messaging for:
- Meeting reminders
- Status change notifications
- New message alerts
- Client updates

## Usage

### Authentication
- Use company email addresses for registration/login
- Personal email domains are not allowed
- Firebase handles password security

### Creating Meetings
1. Navigate to Meetings screen
2. Tap "Add Meeting"
3. Fill in meeting details
4. Select meeting type and participants
5. Save meeting

### Real-time Chat
1. Open a meeting
2. Tap "Chat" to open real-time chat
3. Send messages instantly
4. See participant status

### Notifications
- Meeting reminders 15 minutes before start
- Real-time status updates
- New message notifications
- Client activity alerts

## Dependencies

### Core Dependencies
- `flutter`: Flutter framework
- `provider`: State management
- `intl`: Internationalization

### Firebase Dependencies
- `firebase_core`: Firebase core functionality
- `firebase_auth`: User authentication
- `cloud_firestore`: Real-time database
- `firebase_messaging`: Push notifications

### Real-time Dependencies
- `web_socket_channel`: WebSocket communication
- `socket_io_client`: Socket.IO client
- `flutter_local_notifications`: Local notifications

### UI Dependencies
- `flutter_local_notifications`: Local notifications
- `permission_handler`: Permission handling
- `uuid`: Unique ID generation
- `image_picker`: Image selection
- `file_picker`: File selection

## Deployment

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
firebase deploy --only hosting
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check Firebase documentation for backend issues
