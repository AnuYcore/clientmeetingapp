import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/meeting_model.dart';
import '../services/meeting_link_service.dart';

class MeetingListItem extends StatelessWidget {
  final Meeting meeting;
  final VoidCallback onTap;

  const MeetingListItem({
    super.key,
    required this.meeting,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.event),
            title: Text(
              meeting.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('With: ${meeting.clientName}'),
                Text('${meeting.formattedDate} at ${meeting.formattedTime}'),
                Text('Location: ${meeting.location}'),
                if (meeting.meetingLink != null)
                  GestureDetector(
                    onTap: () => _openMeetingLink(context),
                    child: Row(
                      children: [
                        const Icon(Icons.link, size: 16, color: Colors.blue),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Click to join meeting',
                            style: TextStyle(
                              color: Colors.blue[600],
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () => _showShareOptions(context),
                  tooltip: 'Share meeting',
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: onTap,
          ),
        ],
      ),
    );
  }

  void _openMeetingLink(BuildContext context) {
    MeetingLinkService.openMeetingLink(meeting).then((success) {
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open meeting link'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  void _showShareOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Share Meeting',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.green),
                title: const Text('Share via WhatsApp'),
                onTap: () {
                  Navigator.pop(context);
                  _shareViaWhatsApp(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Share via Email'),
                onTap: () {
                  Navigator.pop(context);
                  _shareViaEmail(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Copy Meeting Link'),
                onTap: () {
                  Navigator.pop(context);
                  _copyMeetingLink(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareViaWhatsApp(BuildContext context) {
    MeetingLinkService.shareViaWhatsApp(meeting).then((success) {
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  void _shareViaEmail(BuildContext context) {
    MeetingLinkService.shareMeetingLink(meeting).then((success) {
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open email app'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  void _copyMeetingLink(BuildContext context) {
    final meetingLink = MeetingLinkService.generateMeetingLink(meeting);
    Clipboard.setData(ClipboardData(text: meetingLink)).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meeting link copied to clipboard'),
          backgroundColor: Colors.green,
        ),
      );
    });
  }
}