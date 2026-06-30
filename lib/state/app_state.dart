import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/service_project.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';

/// Central app state: holds the volunteer-hours total and the list of
/// service projects, and runs the per-minute geofence monitor that flips
/// projects active/inactive and accumulates hours.
class AppState extends ChangeNotifier {
  AppState() {
    _load();
    _startMonitoring();
  }

  static const _kProjects = 'projects';
  static const _kHours = 'volunteer_hours';

  final List<ServiceProject> _projects = [];
  double _volunteerHours = 0.0;

  /// How often (seconds) the geofence monitor pings the device location.
  static const Duration pingInterval = Duration(seconds: 15);

  Timer? _monitorTimer; // periodic geofence ping
  Timer? _tickTimer; // per-second UI tick for running stopwatches
  bool _checking = false;

  List<ServiceProject> get projects => List.unmodifiable(_projects);
  double get volunteerHours => _volunteerHours;
  bool get hasActiveProject => _projects.any((p) => p.isActive);

  /// Current wall-clock time, re-read each rebuild so stopwatches tick live.
  DateTime get now => DateTime.now();

  // ----------------------------------------------------------------- persistence
  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _volunteerHours = prefs.getDouble(_kHours) ?? 0.0;
      final raw = prefs.getString(_kProjects);
      if (raw != null) {
        final list = jsonDecode(raw) as List<dynamic>;
        _projects
          ..clear()
          ..addAll(list.map(
              (e) => ServiceProject.fromJson(e as Map<String, dynamic>)));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('AppState load failed: $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_kHours, _volunteerHours);
      await prefs.setString(
        _kProjects,
        jsonEncode(_projects.map((p) => p.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('AppState save failed: $e');
    }
  }

  // ----------------------------------------------------------------- mutations
  void addProject(ServiceProject project) {
    _projects.add(project);
    _save();
    notifyListeners();
  }

  // ----------------------------------------------------------------- monitoring
  void _startMonitoring() {
    // Ping locations every 15 seconds.
    _monitorTimer = Timer.periodic(pingInterval, (_) => _runChecks());
    // Tick every second so active stopwatches visibly count up.
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (hasActiveProject) notifyListeners();
    });
    // Run an initial check shortly after launch.
    Future.delayed(const Duration(seconds: 3), _runChecks);
  }

  /// Whether the current time-of-day falls within a project's window
  /// (start reached, end not yet passed). A null bound is treated as open.
  bool _withinWindow(ServiceProject p) {
    final t = DateTime.now();
    final nowMinute = t.hour * 60 + t.minute;
    final startOk =
        p.startMinuteOfDay == null || nowMinute >= p.startMinuteOfDay!;
    final endOk = p.endMinuteOfDay == null || nowMinute < p.endMinuteOfDay!;
    return startOk && endOk;
  }

  /// Whether a project's end time-of-day has already passed today.
  bool _pastWindow(ServiceProject p) {
    if (p.endMinuteOfDay == null) return false;
    final t = DateTime.now();
    final nowMinute = t.hour * 60 + t.minute;
    return nowMinute >= p.endMinuteOfDay!;
  }

  /// Core geofence loop: ping location, then activate/deactivate each project.
  Future<void> _runChecks() async {
    if (_checking) return;
    _checking = true;
    try {
      // Once a project's window has ended, stop pinging it. If it was still
      // active (user never left the geofence), finalize its hours now.
      var endedChanged = false;
      for (final p in _projects.where((p) => p.isActive && _pastWindow(p))) {
        _deactivate(p);
        endedChanged = true;
      }
      if (endedChanged) {
        await _save();
        notifyListeners();
      }

      final eligible = _projects
          .where((p) => p.hasLocation && _withinWindow(p))
          .toList();
      if (eligible.isEmpty) return;

      final pos = await LocationService.instance.currentPosition();
      if (pos == null) return;

      var changed = false;
      for (final p in eligible) {
        final meters = LocationService.instance.distanceMeters(
          pos.latitude,
          pos.longitude,
          p.latitude!,
          p.longitude!,
        );
        final onSite = meters <= LocationService.geofenceRadiusMeters;

        if (onSite && !p.isActive) {
          _activate(p);
          changed = true;
        } else if (!onSite && p.isActive) {
          _deactivate(p);
          changed = true;
        }
      }
      if (changed) {
        await _save();
        notifyListeners();
      }
    } finally {
      _checking = false;
    }
  }

  void _activate(ServiceProject p) {
    p.isActive = true;
    p.activatedAt = DateTime.now();
    NotificationService.instance.showProjectActive(p.title);
  }

  void _deactivate(ServiceProject p) {
    final seconds = p.elapsedSeconds(DateTime.now());
    _volunteerHours += seconds / 3600.0;
    p.isActive = false;
    p.activatedAt = null;
  }

  @override
  void dispose() {
    _monitorTimer?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }
}
