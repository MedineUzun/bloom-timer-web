import 'dart:async';
import 'package:flutter/material.dart';
import '../models/lap.dart';
import '../models/workDay.dart';
import '../database/database_helper.dart';
import '../database/session_manager.dart'; // YENİ EKLEDİĞİMİZ SINIF

class TimerProvider with ChangeNotifier {
  Timer? _timer;
  Duration _currentLapElapsed = Duration.zero;
  int _accumulatedSeconds = 0;
  List<Lap> _laps = [];
  bool _isRunning = false;
  bool _isPaused = false;
  int _weekOffset = 0;

  DateTime? _lastStartTime;
  DateTime? _sessionStartTime;
  List<WorkDay> _allWorkDays = [];

  // Getters
  int get weekOffset => _weekOffset;
  Duration get currentLapElapsed => _currentLapElapsed;
  List<Lap> get laps => _laps;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;

  Duration get totalElapsed {
    int totalSeconds = _laps.fold(0, (sum, lap) => sum + lap.durationInSeconds);
    return Duration(seconds: totalSeconds) + _currentLapElapsed;
  }

  TimerProvider() {
    loadHistory();
  }

  Future<void> loadHistory() async {
    // 1. SharedPreferences'tan aktif oturum durumunu yükle
    final sessionData = await SessionManager.loadActiveSessionState();

    _isRunning = sessionData['isRunning'];
    _isPaused = sessionData['isPaused'] ?? false;
    _accumulatedSeconds = sessionData['currentSeconds'];
    _laps = sessionData['laps'];
    _sessionStartTime = sessionData['sessionStartTime'];

    if (_isRunning) {
      if (!_isPaused && sessionData['lastStartTime'] != null) {
        _lastStartTime = sessionData['lastStartTime'];
        final int diff = DateTime.now().difference(_lastStartTime!).inSeconds;
        _currentLapElapsed = Duration(seconds: _accumulatedSeconds + diff);
        _startTimer(resume: true);
      } else {
        _currentLapElapsed = Duration(seconds: _accumulatedSeconds);
      }
    } else {
      _currentLapElapsed = Duration(seconds: _accumulatedSeconds);
    }

    // 2. SQLite Yükle (Grafik için)
    _allWorkDays = await DatabaseHelper.instance.getAllWorkDays();
    notifyListeners();
  }

  void toggleTimer() async {
    if (_isRunning && !_isPaused) {
      pauseTimer();
    } else {
      resumeTimer();
    }
  }

  /// Zamanlayıcıyı duraklatır, mevcut tur süresini korur.
  void pauseTimer() {
    if (_isPaused) return; // Çifte duraklatmayı önle
    _timer?.cancel();
    _isPaused = true;
    
    // Timer'ın son tikinden (tam saniyeden) bu yana geçen küsuratlı veya 
    // eksik kalmış süreyi de ekleyerek gerçek zamanlı net birikimi yapıyoruz.
    if (_lastStartTime != null) {
      final diff = DateTime.now().difference(_lastStartTime!);
      _accumulatedSeconds += diff.inSeconds;
      _lastStartTime = null; // Yeniden başlatılana kadar null ki üstüne eklenmesin
    }
    _currentLapElapsed = Duration(seconds: _accumulatedSeconds);
    
    _saveCurrentState();
    notifyListeners();
  }

  /// Duraklatılmış zamanlayıcıyı kaldığı yerden devam ettirir
  /// veya ilk kez başlatır.
  void resumeTimer() async {
    _lastStartTime = DateTime.now();
    if (_laps.isEmpty && _currentLapElapsed == Duration.zero) {
      _sessionStartTime = DateTime.now();
      await SessionManager.startNewDay();
    }
    _isPaused = false;
    _startTimer();
    _saveCurrentState();
  }

  /// Mevcut aktif turu bitirir ve turlar listesine ekler.
  /// Timer çalışıyorsa veya duraklatılmışsa çalışır.
  void finishLap() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;

    // Eğer timer çalışıyorken bitirilirse son küsuratlı mili-saniyeleri de toparla
    if (_lastStartTime != null) {
      final diff = DateTime.now().difference(_lastStartTime!);
      _accumulatedSeconds += diff.inSeconds;
      _currentLapElapsed = Duration(seconds: _accumulatedSeconds);
    }

    if (_currentLapElapsed.inSeconds > 0) {
      final newLap = Lap(
        workDayId: 0,
        durationInSeconds: _currentLapElapsed.inSeconds,
        // Eğer duraklatılmışsa _lastStartTime null olacaktır, bu duruma alternatif bir saat
        startTime: _lastStartTime ?? DateTime.now().subtract(_currentLapElapsed),
        endTime: DateTime.now(),
      );

      _laps.add(newLap);
      SessionManager.saveLapToPrefs(newLap);

      _currentLapElapsed = Duration.zero;
      _accumulatedSeconds = 0;
      _lastStartTime = null;
    } else {
      _lastStartTime = null;
    }
    _saveCurrentState();
    notifyListeners();
  }

  void _startTimer({bool resume = false}) {
    _isRunning = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lastStartTime != null) {
        final diff = DateTime.now().difference(_lastStartTime!);
        _currentLapElapsed = Duration(seconds: _accumulatedSeconds + diff.inSeconds);
      }
      notifyListeners();
    });
    if (!resume) notifyListeners();
  }

  Future<void> _saveCurrentState() async {
    await SessionManager.saveSessionState(
        isRunning: _isRunning,
        isPaused: _isPaused,
        currentSeconds: _accumulatedSeconds,
        laps: _laps,
        lastStartTime: _lastStartTime,
        sessionStartTime: _sessionStartTime
    );
  }

  void endDay() async {
    if (_laps.isEmpty && _currentLapElapsed.inSeconds == 0) return;

    if (_isRunning || _isPaused) {
      finishLap(); // Eğer kronometre çalışıyorsa veya duraklatılmışsa önce turu bitir.
    }

    // Günü bitirme ve veritabanına kaydetme işlemini SessionManager'a devrettik
    bool success = await SessionManager.endDayAndSaveToDatabase();

    if (success) {
      // Kayıt başarılıysa arayüzü sıfırla ve listeyi güncelle
      _allWorkDays = await DatabaseHelper.instance.getAllWorkDays();
      _laps.clear();
      _currentLapElapsed = Duration.zero;
      _sessionStartTime = null;
      notifyListeners();
    } else {
      // Başarısız olursa kullanıcıya bir hata mesajı gösterebilirsin.
      print("Günü bitirme işlemi başarısız oldu.");
    }
  }

  // --- GRAFİK MANTIĞI: SIRALI ÇALIŞMA GÜNLERİ ---
  void shiftWeek(int delta) { _weekOffset += delta; notifyListeners(); }

  String getWeekLabel() {
    if (_allWorkDays.isEmpty) return "Henüz kayıt yok";
    return _weekOffset == 0 ? "Son Çalışmalar" : "Önceki Kayıtlar (${_weekOffset.abs()})";
  }

  List<double> getWeeklyChartData() {
    List<double> data = List.generate(7, (index) => 0.0);

    // 1. Tüm günleri tarihe göre yeniden eskiye doğru sıralıyoruz (En yeni en başta)
    List<WorkDay> sorted = List.from(_allWorkDays)
      ..sort((a, b) => b.sessionStartTime.compareTo(a.sessionStartTime));

    int start = _weekOffset.abs() * 7;

    // 2. İlgili haftanın verilerini alıyoruz (en fazla 7 tane)
    List<WorkDay> currentWeekChunk = [];
    for (int i = 0; i < 7; i++) {
      int idx = start + i;
      if (idx < sorted.length) {
        currentWeekChunk.add(sorted[idx]);
      }
    }

    // 3. ÇÖZÜM NOKTASI: "İlk yapılan sola (Gün 1), yeni yapılan sağa"
    // dolsun diye bu 7'lik grubu tersine çeviriyoruz (Eskiden yeniye sıralıyoruz)
    currentWeekChunk = currentWeekChunk.reversed.toList();

    // 4. Verileri soldan sağa (0. indeksten ileriye) doğru grafiğe yerleştiriyoruz
    for (int i = 0; i < currentWeekChunk.length; i++) {
      data[i] = currentWeekChunk[i].totalSeconds / 60.0;
    }

    return data;
  }
}