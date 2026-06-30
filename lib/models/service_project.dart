/// A single Key Club service project that the app tracks and geofences.
class ServiceProject {
  ServiceProject({
    required this.id,
    required this.title,
    required this.timeText,
    required this.placeLabel,
    required this.description,
    this.latitude,
    this.longitude,
    this.startMinuteOfDay,
    this.endMinuteOfDay,
    this.isActive = false,
    this.activatedAt,
  });

  /// Stable unique id (ms-since-epoch string at creation time).
  final String id;
  final String title;

  /// Display string for the project's time window, e.g. "8:00 AM – 11:00 AM".
  final String timeText;

  /// Human-readable place label (address or "lat, lng").
  final String placeLabel;
  final String description;

  /// Geofence center selected on the map.
  final double? latitude;
  final double? longitude;

  /// Minutes since midnight for the window's start. Location pinging only
  /// begins once this time of day is reached.
  final int? startMinuteOfDay;

  /// Minutes since midnight for the window's end. Pinging stops once this
  /// time of day has passed.
  final int? endMinuteOfDay;

  /// Whether the user is currently on-site (stopwatch running).
  bool isActive;

  /// When the current active session began (used to tick the stopwatch).
  DateTime? activatedAt;

  bool get hasLocation => latitude != null && longitude != null;

  /// Seconds elapsed in the current active session (0 if inactive).
  int elapsedSeconds(DateTime now) {
    if (!isActive || activatedAt == null) return 0;
    return now.difference(activatedAt!).inSeconds;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'timeText': timeText,
        'placeLabel': placeLabel,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'startMinuteOfDay': startMinuteOfDay,
        'endMinuteOfDay': endMinuteOfDay,
        'isActive': isActive,
        'activatedAt': activatedAt?.toIso8601String(),
      };

  factory ServiceProject.fromJson(Map<String, dynamic> json) => ServiceProject(
        id: json['id'] as String,
        title: json['title'] as String,
        timeText: json['timeText'] as String,
        placeLabel: json['placeLabel'] as String,
        description: json['description'] as String,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        startMinuteOfDay: json['startMinuteOfDay'] as int?,
        endMinuteOfDay: json['endMinuteOfDay'] as int?,
        isActive: json['isActive'] as bool? ?? false,
        activatedAt: json['activatedAt'] == null
            ? null
            : DateTime.tryParse(json['activatedAt'] as String),
      );

  /// Best-effort parse of free-form time text into minutes-since-midnight.
  /// Accepts "8:00 AM", "8 am", "13:30", "8:00am", etc.
  static int? parseStartMinute(String raw) {
    final text = raw.trim().toLowerCase();
    if (text.isEmpty) return null;

    final match = RegExp(r'^(\d{1,2})(?::(\d{2}))?\s*(am|pm)?')
        .firstMatch(text);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
    final meridiem = match.group(3);
    if (hour == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }

    if (meridiem == 'am') {
      if (hour == 12) hour = 0;
    } else if (meridiem == 'pm') {
      if (hour != 12) hour += 12;
    }
    if (hour > 23) return null;
    return hour * 60 + minute;
  }
}
