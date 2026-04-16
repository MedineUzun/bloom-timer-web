import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart'; // Eğer hata verirse yolu '../database/database_helper.dart' yapabilirsin
import '../models/lap.dart';
import '../models/workDay.dart';

class SessionManager {
  static const String _lapsKey = 'temp_laps';
  static const String _isRunningKey = 'is_running';
  static const String _isPausedKey = 'is_paused';
  static const String _currentSecondsKey = 'current_seconds';
  static const String _lastStartTimeKey = 'last_start_time';
  static const String _sessionStartTimeKey = 'session_start_time';

  /// 1. Yeni bir gün (oturum) başladığında ilk çalışma zamanını kaydeder
  static Future<void> startNewDay() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionStartTimeKey, DateTime.now().toIso8601String());
    await prefs.remove(_lapsKey); // Yeni gün başlarken eski geçici turları temizle
  }

  /// 2. Kronometrede her tur bittiğinde bu fonksiyonu çağırarak turu geçici kaydet
  static Future<void> saveLapToPrefs(Lap lap) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedLaps = prefs.getStringList(_lapsKey) ?? [];
    savedLaps.add(jsonEncode(lap.toJson()));
    await prefs.setStringList(_lapsKey, savedLaps);
  }

  /// 3. Hızlı saniye kaydı (Kronometre çalışırken her saniye tetiklenir)
  static Future<void> saveCurrentSeconds(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentSecondsKey, seconds);
  }

  /// 4. Uygulama arka plana atıldığında vb. mevcut durumu komple kaydet
  static Future<void> saveSessionState({
    required bool isRunning,
    required bool isPaused,
    required int currentSeconds,
    required List<Lap> laps,
    DateTime? lastStartTime,
    DateTime? sessionStartTime,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isRunningKey, isRunning);
    await prefs.setBool(_isPausedKey, isPaused);
    await prefs.setInt(_currentSecondsKey, currentSeconds);
    await prefs.setStringList(_lapsKey, laps.map((l) => jsonEncode(l.toJson())).toList());

    if (lastStartTime != null) {
      await prefs.setString(_lastStartTimeKey, lastStartTime.toIso8601String());
    } else {
      await prefs.remove(_lastStartTimeKey);
    }

    if (sessionStartTime != null) {
      await prefs.setString(_sessionStartTimeKey, sessionStartTime.toIso8601String());
    }
  }

  /// 5. Uygulama ilk açıldığında SharedPreferences'tan eski durumu yükle
  static Future<Map<String, dynamic>> loadActiveSessionState() async {
    final prefs = await SharedPreferences.getInstance();

    bool isRunning = prefs.getBool(_isRunningKey) ?? false;
    bool isPaused = prefs.getBool(_isPausedKey) ?? false;
    int currentSeconds = prefs.getInt(_currentSecondsKey) ?? 0;

    List<String> lapsJson = prefs.getStringList(_lapsKey) ?? [];
    List<Lap> laps = lapsJson.map((jsonStr) => Lap.fromJson(jsonDecode(jsonStr))).toList();

    String? lastStartStr = prefs.getString(_lastStartTimeKey);
    DateTime? lastStartTime = lastStartStr != null ? DateTime.parse(lastStartStr) : null;

    String? sessionStartStr = prefs.getString(_sessionStartTimeKey);
    DateTime? sessionStartTime = sessionStartStr != null ? DateTime.parse(sessionStartStr) : null;

    return {
      'isRunning': isRunning,
      'isPaused': isPaused,
      'currentSeconds': currentSeconds,
      'laps': laps,
      'lastStartTime': lastStartTime,
      'sessionStartTime': sessionStartTime,
    };
  }

  /// 6. "Günü Bitir" Butonuna Basıldığında Çalışacak Ana Fonksiyon (SQLite'a hatasız aktarım)
  static Future<bool> endDayAndSaveToDatabase() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      List<String> savedLapsJson = prefs.getStringList(_lapsKey) ?? [];
      String? dayStartTimeStr = prefs.getString(_sessionStartTimeKey);

      if (savedLapsJson.isEmpty || dayStartTimeStr == null) {
        return false;
      }

      DateTime sessionStartTime = DateTime.parse(dayStartTimeStr);
      DateTime sessionEndTime = DateTime.now();
      int totalSeconds = 0;
      List<Lap> laps = [];

      for (var jsonStr in savedLapsJson) {
        Map<String, dynamic> lapMap = jsonDecode(jsonStr);
        Lap lap = Lap.fromJson(lapMap);
        laps.add(lap);
        totalSeconds += lap.durationInSeconds;
      }

      WorkDay newWorkDay = WorkDay(
        sessionStartTime: sessionStartTime,
        sessionEndTime: sessionEndTime,
        totalSeconds: totalSeconds,
      );

      // Veritabanına GÜVENLİ KAYIT yap
      await DatabaseHelper.instance.saveSession(newWorkDay, laps);

      // KAYIT BAŞARILIYSA: Tüm geçici verileri temizle ki ertesi güne sarkmasın
      await prefs.remove(_lapsKey);
      await prefs.remove(_sessionStartTimeKey);
      await prefs.remove(_isRunningKey);
      await prefs.remove(_isPausedKey);
      await prefs.remove(_currentSecondsKey);
      await prefs.remove(_lastStartTimeKey);

      return true; // İşlem başarıyla bitti
    } catch (e) {
      print("Kayıt sırasında hata oluştu: $e");
      return false;
    }
  }
}