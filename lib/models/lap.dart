class Lap {
  final int? id;
  final int workDayId;
  final int durationInSeconds;
  final DateTime startTime;
  final DateTime endTime;

  Lap({
    this.id,
    required this.workDayId,
    required this.durationInSeconds,
    required this.startTime,
    required this.endTime,
  });

  // SQLite için (Mevcut yapın)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workDayId': workDayId,
      'durationInSeconds': durationInSeconds,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    };
  }

  // SharedPreferences için (Yeni eklenen)
  Map<String, dynamic> toJson() => {
    'id': id,
    'workDayId': workDayId,
    'durationInSeconds': durationInSeconds,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
  };

  factory Lap.fromJson(Map<String, dynamic> json) => Lap(
    id: json['id'],
    workDayId: json['workDayId'],
    durationInSeconds: json['durationInSeconds'],
    startTime: DateTime.parse(json['startTime']),
    endTime: DateTime.parse(json['endTime']),
  );
}