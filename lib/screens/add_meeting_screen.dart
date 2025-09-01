import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/meeting_provider.dart';
import '../providers/client_provider.dart';
import '../providers/auth_provider.dart';
import '../models/meeting_model.dart';
import '../services/meeting_link_service.dart';

class AddMeetingScreen extends StatefulWidget {
  const AddMeetingScreen({super.key});

  @override
  State<AddMeetingScreen> createState() => _AddMeetingScreenState();
}

class _AddMeetingScreenState extends State<AddMeetingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedClientId;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate() || _selectedClientId == null) {
      return;
    }

    final clients = Provider.of<ClientProvider>(context, listen: false).clients;
    final selectedClient = clients.firstWhere(
      (client) => client.id == _selectedClientId,
    );

    final meetingDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final newMeeting = Meeting(
      id: DateTime.now().toString(),
      clientId: _selectedClientId!,
      title: _titleController.text,
      dateTime: meetingDateTime,
      location: _locationController.text,
      notes: _notesController.text,
      clientName: selectedClient.name,
      meetingLink: MeetingLinkService.generateMeetingLink(
        Meeting(
          id: DateTime.now().toString(),
          clientId: _selectedClientId!,
          title: _titleController.text,
          dateTime: meetingDateTime,
          location: _locationController.text,
          notes: _notesController.text,
          clientName: selectedClient.name,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: Provider.of<AuthProvider>(context, listen: false).user?.id ?? '',
        ),
      ),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: Provider.of<AuthProvider>(context, listen: false).user?.id ?? '',
    );

    Provider.of<MeetingProvider>(context, listen: false).addMeeting(newMeeting);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final clients = Provider.of<ClientProvider>(context).clients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Meeting'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedClientId,
                decoration: const InputDecoration(labelText: 'Client'),
                items: clients
                    .map((client) => DropdownMenuItem(
                          value: client.id,
                          child: Text(client.name),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedClientId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a client';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Meeting Title'),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration:
                          const InputDecoration(labelText: 'Meeting Date'),
                      controller: TextEditingController(
                        text: DateFormat.yMMMd().format(_selectedDate),
                      ),
                      onTap: () => _selectDate(context),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      decoration:
                          const InputDecoration(labelText: 'Meeting Time'),
                      controller: TextEditingController(
                        text: _selectedTime.format(context),
                      ),
                      onTap: () => _selectTime(context),
                      readOnly: true,
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveForm,
                child: const Text('Save Meeting'),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 