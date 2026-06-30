import 'package:flutter/material.dart';

import '../models/service_project.dart';
import '../theme/key_club_theme.dart';

/// A single service project entry shown in the "Current Service Projects"
/// list, including the live "Active?:" stopwatch / "False" indicator.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.now,
  });

  final ServiceProject project;
  final DateTime now;

  String _formatDuration(int seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final active = project.isActive;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(
              color: active ? KeyClubColors.goldBright : KeyClubColors.blue,
              width: 6,
            ),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: KeyClubColors.blue,
              ),
            ),
            const SizedBox(height: 10),
            _infoRow(Icons.access_time, 'Time', project.timeText),
            const SizedBox(height: 6),
            _infoRow(Icons.location_on, 'Place', project.placeLabel),
            const SizedBox(height: 6),
            _infoRow(Icons.notes, 'Description', project.description),
            const Divider(height: 22),
            _activeRow(active),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: KeyClubColors.gold),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: KeyClubColors.black,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: KeyClubColors.black),
          ),
        ),
      ],
    );
  }

  Widget _activeRow(bool active) {
    return Row(
      children: [
        const Text(
          'Active?: ',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: KeyClubColors.blue,
            fontSize: 16,
          ),
        ),
        if (active) ...[
          const Icon(Icons.timer, color: KeyClubColors.sageGreen, size: 20),
          const SizedBox(width: 6),
          Text(
            _formatDuration(project.elapsedSeconds(now)),
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
              fontWeight: FontWeight.w800,
              color: KeyClubColors.sageGreen,
              fontSize: 18,
            ),
          ),
          const SizedBox(width: 8),
          const _PulsingDot(),
        ] else
          const Text(
            'False',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: KeyClubColors.red,
              fontSize: 16,
            ),
          ),
      ],
    );
  }
}

/// Small breathing dot to signal a live, ticking stopwatch.
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.3, end: 1.0).animate(_c),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: KeyClubColors.sageGreen,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
