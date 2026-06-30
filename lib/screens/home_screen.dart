import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/key_club_theme.dart';
import '../widgets/project_card.dart';
import 'add_project_screen.dart';

/// Start screen: volunteer-hours banner, "Add Service Project" button,
/// and the "Current Service Projects" list.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KEY CLUB'),
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _VolunteerHoursBanner(hours: state.volunteerHours),
                const SizedBox(height: 20),
                _AddProjectButton(),
                const SizedBox(height: 28),
                const _SectionHeader(title: 'Current Service Projects'),
                const SizedBox(height: 12),
                if (state.projects.isEmpty)
                  const _EmptyState()
                else
                  ...state.projects.map(
                    (p) => ProjectCard(
                      project: p,
                      now: state.now,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VolunteerHoursBanner extends StatelessWidget {
  const _VolunteerHoursBanner({required this.hours});
  final double hours;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [KeyClubColors.blue, KeyClubColors.blueLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: KeyClubColors.blue.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: KeyClubColors.gold,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.volunteer_activism,
                color: KeyClubColors.blue, size: 32),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Volunteer Hours:',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hours.toStringAsFixed(2),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddProjectButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AddProjectScreen()),
      ),
      icon: const Icon(Icons.add_circle_outline),
      label: const Text('Add Service Project'),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 24,
          decoration: BoxDecoration(
            color: KeyClubColors.gold,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: KeyClubColors.blue,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KeyClubColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined,
              size: 48, color: KeyClubColors.blue.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          const Text(
            'No Service Projects Found.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: KeyClubColors.blue,
            ),
          ),
        ],
      ),
    );
  }
}
