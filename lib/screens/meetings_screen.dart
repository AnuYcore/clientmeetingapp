import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meeting_provider.dart';
import '../widgets/meeting_list_item.dart';
import 'add_meeting_screen.dart';
import 'meeting_details_screen.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final upcomingMeetings =
        Provider.of<MeetingProvider>(context).upcomingMeetings;
    final pastMeetings = Provider.of<MeetingProvider>(context).pastMeetings;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Meetings'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => const AddMeetingScreen(),
                  ),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            upcomingMeetings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.event_note,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No upcoming meetings',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => const AddMeetingScreen(),
                              ),
                            );
                          },
                          child: const Text('Schedule a Meeting'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: upcomingMeetings.length,
                    itemBuilder: (ctx, i) => MeetingListItem(
                      meeting: upcomingMeetings[i],
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (ctx) => MeetingDetailsScreen(
                              meeting: upcomingMeetings[i],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

            pastMeetings.isEmpty
                ? const Center(
                    child: Text(
                      'No past meetings',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: pastMeetings.length,
                    itemBuilder: (ctx, i) => MeetingListItem(
                      meeting: pastMeetings[i],
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (ctx) => MeetingDetailsScreen(
                              meeting: pastMeetings[i],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}