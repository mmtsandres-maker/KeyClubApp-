import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/service_project.dart';
import '../state/app_state.dart';
import '../theme/key_club_theme.dart';
import 'map_picker_screen.dart';

/// Form for creating a new service project: title, time, place (map pin),
/// and description. Submitting validates that all four fields are present.
class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _title = TextEditingController();
  final _startTime = TextEditingController();
  final _endTime = TextEditingController();
  final _place = TextEditingController();
  final _description = TextEditingController();

  TimeOfDay? _start;
  TimeOfDay? _end;
  PickedPlace? _picked;

  @override
  void dispose() {
    _title.dispose();
    _startTime.dispose();
    _endTime.dispose();
    _place.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final result = await showTimePicker(
      context: context,
      initialTime: (isStart ? _start : _end) ?? TimeOfDay.now(),
      helpText: isStart
          ? 'SERVICE PROJECT START TIME'
          : 'SERVICE PROJECT END TIME',
    );
    if (result != null && mounted) {
      setState(() {
        if (isStart) {
          _start = result;
          _startTime.text = result.format(context);
        } else {
          _end = result;
          _endTime.text = result.format(context);
        }
      });
    }
  }

  int _minutesOf(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pickPlace() async {
    final result = await Navigator.of(context).push<PickedPlace>(
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(initial: _picked),
      ),
    );
    if (result != null) {
      setState(() {
        _picked = result;
        _place.text = result.label;
      });
    }
  }

  void _submit() {
    final title = _title.text.trim();
    final place = _place.text.trim();
    final description = _description.text.trim();

    // Validation: all four fields must be filled (the time window needs both
    // a start and an end).
    if (title.isEmpty ||
        _start == null ||
        _end == null ||
        place.isEmpty ||
        description.isEmpty) {
      _showSnack('Need more information', KeyClubColors.red);
      return;
    }

    final project = ServiceProject(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      timeText: '${_startTime.text} – ${_endTime.text}',
      placeLabel: place,
      description: description,
      latitude: _picked?.latitude,
      longitude: _picked?.longitude,
      startMinuteOfDay: _minutesOf(_start!),
      endMinuteOfDay: _minutesOf(_end!),
    );

    context.read<AppState>().addProject(project);
    _showSnack('Service Project Successfully Added', KeyClubColors.sageGreen);

    // Brief pause so the user sees the confirmation, then return home.
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Service Project')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _label('Title'),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Beach Cleanup',
                prefixIcon: Icon(Icons.flag, color: KeyClubColors.blue),
              ),
            ),
            const SizedBox(height: 18),

            _label('Time'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startTime,
                    readOnly: true,
                    onTap: () => _pickTime(isStart: true),
                    decoration: const InputDecoration(
                      labelText: 'Start',
                      hintText: '8:00 AM',
                      prefixIcon: Icon(Icons.play_arrow,
                          color: KeyClubColors.blue),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _endTime,
                    readOnly: true,
                    onTap: () => _pickTime(isStart: false),
                    decoration: const InputDecoration(
                      labelText: 'End',
                      hintText: '11:00 AM',
                      prefixIcon:
                          Icon(Icons.stop, color: KeyClubColors.blue),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            _label('Place'),
            TextField(
              controller: _place,
              readOnly: true,
              onTap: _pickPlace,
              decoration: const InputDecoration(
                hintText: 'Tap to drop a pin on the map',
                prefixIcon:
                    Icon(Icons.location_on, color: KeyClubColors.blue),
                suffixIcon: Icon(Icons.map, color: KeyClubColors.gold),
              ),
            ),
            const SizedBox(height: 18),

            _label('Description'),
            TextField(
              controller: _description,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'What will volunteers be doing?',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 28),

            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_circle),
              label: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 4),
        child: Text(
          text,
          style: const TextStyle(
            color: KeyClubColors.blue,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      );
}
