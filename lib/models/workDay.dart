class WorkDay {
  final int? id;
  final DateTime sessionStartTime;
  DateTime? sessionEndTime;
  int totalSeconds;

  WorkDay({
    this.id,
    required this.sessionStartTime,
    this.sessionEndTime,
    this.totalSeconds = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sessionStartTime': sessionStartTime.toIso8601String(),
      'sessionEndTime': sessionEndTime?.toIso8601String(),
      'totalSeconds': totalSeconds,
    };
  }

  factory WorkDay.fromMap(Map<String, dynamic> map) {
    return WorkDay(
      id: map['id'],
      sessionStartTime: DateTime.parse(map['sessionStartTime']),
      sessionEndTime: map['sessionEndTime'] != null ? DateTime.parse(map['sessionEndTime']) : null,
      totalSeconds: map['totalSeconds'],
    );
  }
}