import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lap.dart';
import '../models/workDay.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  // Web ve telefonlar için evrensel kayıt anahtarı
  static const String _workDaysKey = 'web_work_days_history';

  // Oturumu Kaydetme (Provider bu fonksiyonu aradığı için ismini aynı bırakıyoruz)
  Future<void> saveSession(WorkDay workDay, List<Lap> laps) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> existingData = prefs.getStringList(_workDaysKey) ?? [];

    // WorkDay modelini JSON'a çeviriyoruz (Benzersiz bir ID vererek)
    Map<String, dynamic> workDayMap = workDay.toMap();
    workDayMap['id'] = DateTime.now().millisecondsSinceEpoch;

    existingData.add(jsonEncode(workDayMap));
    await prefs.setStringList(_workDaysKey, existingData);
  }

  // Geçmiş Günleri Okuma (Yine Provider bu fonksiyonu bekliyor)
  Future<List<WorkDay>> getAllWorkDays() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> existingData = prefs.getStringList(_workDaysKey) ?? [];

    // JSON verilerini tekrar WorkDay nesnelerine dönüştür
    List<WorkDay> days = existingData.map((str) => WorkDay.fromMap(jsonDecode(str))).toList();

    // Grafiğin doğru çalışması için eskiden yeniye / yeniden eskiye sıralama (Orijinal koddaki gibi)
    days.sort((a, b) => b.sessionStartTime.compareTo(a.sessionStartTime));

    return days;
  }
}