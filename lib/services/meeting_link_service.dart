import 'package:url_launcher/url_launcher.dart';
import '../models/meeting_model.dart';

class MeetingLinkService {
  /// Generate a Google Meet meeting link
  static String generateMeetingLink(Meeting meeting) {
    // For demo purposes, we'll create a link that opens Google Meet
    // In production, you'd use Google Calendar API to create actual meetings
    return 'https://meet.google.com/new';
  }
  
  /// Generate a WhatsApp share message
  static String generateWhatsAppMessage(Meeting meeting) {
    final meetingLink = meeting.meetingLink ?? generateMeetingLink(meeting);
    final formattedDate = meeting.formattedDate;
    final formattedTime = meeting.formattedTime;
    
    return '''📅 Meeting Invitation

*${meeting.title}*
📅 Date: $formattedDate
⏰ Time: $formattedTime
📍 Location: ${meeting.location}
👤 Client: ${meeting.clientName}

${meeting.notes.isNotEmpty ? '📝 Notes: ${meeting.notes}\n' : ''}🔗 Join Google Meet: $meetingLink

Please join the meeting using the Google Meet link above.''';
  }
  
  /// Share meeting link via WhatsApp
  static Future<bool> shareViaWhatsApp(Meeting meeting) async {
    final message = generateWhatsAppMessage(meeting);
    final encodedMessage = Uri.encodeComponent(message);
    final whatsappUrl = 'https://wa.me/?text=$encodedMessage';
    
    if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
      return await launchUrl(
        Uri.parse(whatsappUrl),
        mode: LaunchMode.externalApplication,
      );
    }
    return false;
  }
  
  /// Share meeting link via WhatsApp with specific phone number
  static Future<bool> shareViaWhatsAppToNumber(Meeting meeting, String phoneNumber) async {
    final message = generateWhatsAppMessage(meeting);
    final encodedMessage = Uri.encodeComponent(message);
    
    // Remove any non-digit characters from phone number
    final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final whatsappUrl = 'https://wa.me/$cleanPhoneNumber?text=$encodedMessage';
    
    if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
      return await launchUrl(
        Uri.parse(whatsappUrl),
        mode: LaunchMode.externalApplication,
      );
    }
    return false;
  }
  
  /// Share meeting link via general sharing
  static Future<bool> shareMeetingLink(Meeting meeting) async {
    final meetingLink = meeting.meetingLink ?? generateMeetingLink(meeting);
    final shareText = '''Meeting: ${meeting.title}
Date: ${meeting.formattedDate} at ${meeting.formattedTime}
Location: ${meeting.location}
Client: ${meeting.clientName}

Join Google Meet: $meetingLink''';
      
    final shareUrl = 'mailto:?subject=Meeting Invitation: ${meeting.title}&body=${Uri.encodeComponent(shareText)}';
    
    if (await canLaunchUrl(Uri.parse(shareUrl))) {
      return await launchUrl(
        Uri.parse(shareUrl),
        mode: LaunchMode.externalApplication,
      );
    }
    return false;
  }
  
  /// Open meeting link in browser
  static Future<bool> openMeetingLink(Meeting meeting) async {
    final meetingLink = meeting.meetingLink ?? generateMeetingLink(meeting);
    
    if (await canLaunchUrl(Uri.parse(meetingLink))) {
      return await launchUrl(
        Uri.parse(meetingLink),
        mode: LaunchMode.externalApplication,
      );
    }
    return false;
  }
  
  /// Generate QR code data for meeting link
  static String generateQRCodeData(Meeting meeting) {
    return meeting.meetingLink ?? generateMeetingLink(meeting);
  }
}
