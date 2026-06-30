// Smoke tests for the Key Club app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:key_club_app/models/service_project.dart';
import 'package:key_club_app/widgets/project_card.dart';

void main() {
  group('ServiceProject.parseStartMinute', () {
    test('parses 12-hour times with meridiem', () {
      expect(ServiceProject.parseStartMinute('8:00 AM'), 8 * 60);
      expect(ServiceProject.parseStartMinute('12:00 AM'), 0);
      expect(ServiceProject.parseStartMinute('12:30 PM'), 12 * 60 + 30);
      expect(ServiceProject.parseStartMinute('1:15 pm'), 13 * 60 + 15);
    });

    test('parses 24-hour times', () {
      expect(ServiceProject.parseStartMinute('13:30'), 13 * 60 + 30);
      expect(ServiceProject.parseStartMinute('08:05'), 8 * 60 + 5);
    });

    test('returns null for junk', () {
      expect(ServiceProject.parseStartMinute('soon'), isNull);
      expect(ServiceProject.parseStartMinute(''), isNull);
    });
  });

  testWidgets('Inactive project card shows "False"', (tester) async {
    final project = ServiceProject(
      id: '1',
      title: 'Beach Cleanup',
      timeText: '8:00 AM',
      placeLabel: '10.00000, 20.00000',
      description: 'Pick up litter',
      latitude: 10,
      longitude: 20,
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ProjectCard(project: project, now: DateTime(2026)),
      ),
    ));

    expect(find.text('Beach Cleanup'), findsOneWidget);
    expect(find.text('False'), findsOneWidget);
  });
}
