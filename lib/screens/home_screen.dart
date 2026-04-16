import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../providers/timer_provider.dart';
import '../widgets/weekly_chart.dart';
import 'fullscreen_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TimerProvider>(context, listen: false).loadHistory();
    });
  }

  String _formatMainTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String h = twoDigits(duration.inHours);
    String m = twoDigits(duration.inMinutes.remainder(60));
    String s = twoDigits(duration.inSeconds.remainder(60));
    return "$h:$m:$s";
  }

  String _formatMilliseconds(Duration duration) {
    String ms = (duration.inMilliseconds.remainder(1000)).toString().padLeft(3, "0");
    return ".$ms";
  }

  // GÜNÜ BİTİR POP-UP ANİMASYONU
  void _showEndDayDialog(BuildContext context, Duration totalTime, TimerProvider timerProvider) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Günü Bitir",
      barrierColor: Colors.black.withOpacity(0.3),
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, animation, secondaryAnimation) => const SizedBox(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: AlertDialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            contentPadding: EdgeInsets.zero,
            content: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Transform.rotate(
                        angle: value * 0.3,
                        child: const Text('🌸', style: TextStyle(fontSize: 160)),
                      ),
                    );
                  },
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, 40 * (1 - value)),
                      child: Opacity(
                        opacity: value,
                        child: Container(
                          margin: const EdgeInsets.only(top: 40),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFFE8A0BF).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Harika İş Çıkardın!',
                                style: GoogleFonts.cormorantGaramond(fontSize: 30, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, color: const Color(0xFF6B4D82)),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Bugünlük toplam çalışma süren:',
                                style: GoogleFonts.outfit(fontSize: 15, color: const Color(0xFFA88DC0), fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatMainTime(totalTime),
                                style: GoogleFonts.outfit(fontSize: 40, fontWeight: FontWeight.w600, color: const Color(0xFF2D1B3D), letterSpacing: -1),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () {
                                  timerProvider.endDay();
                                  Navigator.of(context).pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFB8A9E0),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                                ),
                                child: Text('Dinlenmeye Geç', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)),
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = Provider.of<TimerProvider>(context);
    final isRunning = timerProvider.isRunning;

    const Color rose = Color(0xFFE8A0BF);
    const Color lavender = Color(0xFFB8A9E0);
    const Color textDeep = Color(0xFF2D1B3D);
    const Color textSoft = Color(0xFFA88DC0);
    const Color textMid = Color(0xFF6B4D82);

    // EKRAN BOYUTLARINI ALIYORUZ (Responsive)
    final size = MediaQuery.of(context).size;
    // Maksimum ölçeklenmeyi sınırla (Çok büyük ekranlarda yazılar devasa olmasın diye)
    final double minDim = size.shortestSide > 600 ? 600 : size.shortestSide;

    return Scaffold(
      backgroundColor: const Color(0xFFEFE5F5),
      body: Stack(
        children: [
          // Arka Plan Dekorasyonları (Dinamik Boyutlu)
          Positioned(
            top: -minDim * 0.25, right: -minDim * 0.12,
            child: Container(
              width: minDim * 0.75, height: minDim * 0.75,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0xFFF5C2DB), Colors.transparent]),
              ),
            ),
          ),
          Positioned(
            bottom: minDim * 0.25, left: -minDim * 0.25,
            child: Container(
              width: minDim, height: minDim,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0xFFC8BDEA), Colors.transparent]),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              // BİLGİSAYAR VE TABLET İÇİN SINIRLAYICI: Uygulama maksimum 800px genişliğinde açılır, ortaya hizalanır.
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: minDim * 0.06, vertical: minDim * 0.05),
                  child: Column(
                    children: [
                      // HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'bloom.',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: minDim * 0.08, // Dinamik
                                  fontStyle: FontStyle.italic,
                                  color: rose,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                DateFormat('dd MMMM EEEE', 'tr_TR').format(DateTime.now()).toUpperCase(),
                                style: GoogleFonts.outfit(
                                  fontSize: minDim * 0.028,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.5,
                                  color: textSoft,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: minDim * 0.03, vertical: minDim * 0.015),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(minDim * 0.05),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: minDim * 0.02, height: minDim * 0.02,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isRunning && !timerProvider.isPaused ? rose : const Color(0xFFC9B8DB),
                                  ),
                                ),
                                SizedBox(width: minDim * 0.015),
                                Text(
                                  isRunning && !timerProvider.isPaused ? 'Odakta' : 'Beklemede',
                                  style: GoogleFonts.outfit(fontSize: minDim * 0.03, color: textMid, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: minDim * 0.075),

                      _buildGlassCard(
                        minDim: minDim,
                        child: Stack(
                          alignment: Alignment.center, // Stack içindeki her şeyi ortala
                          children: [
                            // Tam Ekran (Büyütme) Butonu
                            Positioned(
                              // top değerini artırarak (örn: 0.01 veya 0) sayacın üzerine çıkardık
                              top: -minDim * 0.02, // Negatif değer ile kart padding'inin içine ama sayacın üstüne taşıdık
                              right: -minDim * 0.02, // Sağa yasladık
                              child: IconButton(
                                icon: Icon(Icons.fullscreen, color: const Color(0xFFA88DC0), size: minDim * 0.07),
                                onPressed: () {
                                  // Tam ekran sayfasına geçiş yap
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FullscreenScreen()));
                                },
                              ),
                            ),
                            // Ana Sayaç İçeriği (Ortalı kalacak)
                            Column(
                              mainAxisSize: MainAxisSize.min, // Sadece içeriği kadar yer kaplasın
                              children: [
                                // İkonun üzerine binmemesi için buraya ekstra boşluk ekledik
                                SizedBox(height: minDim * 0.04),
                                Text(
                                  _formatMainTime(timerProvider.currentLapElapsed),
                                  style: GoogleFonts.outfit(fontSize: minDim * 0.16, fontWeight: FontWeight.w200, color: textDeep, letterSpacing: -2),
                                ),
                                SizedBox(height: minDim * 0.075),

                                !isRunning
                                ? InkWell(
                                    onTap: () => timerProvider.toggleTimer(),
                                    borderRadius: BorderRadius.circular(minDim * 0.075),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: minDim * 0.1, vertical: minDim * 0.04),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(minDim * 0.075),
                                          gradient: LinearGradient(
                                            colors: [rose, lavender],
                                          ),
                                          boxShadow: [
                                            BoxShadow(color: rose.withOpacity(0.4), blurRadius: 20, offset: Offset(0, minDim * 0.02))
                                          ]
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.play_arrow, color: Colors.white, size: minDim * 0.05),
                                          SizedBox(width: minDim * 0.02),
                                          Text(
                                            'Başlat',
                                            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: minDim * 0.04),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Duraklat / Devam Et Butonu
                                      InkWell(
                                        onTap: () {
                                          if (timerProvider.isPaused) {
                                            timerProvider.resumeTimer();
                                          } else {
                                            timerProvider.pauseTimer();
                                          }
                                        },
                                        borderRadius: BorderRadius.circular(minDim * 0.075),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: minDim * 0.06, vertical: minDim * 0.04),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(minDim * 0.075),
                                              gradient: LinearGradient(
                                                colors: timerProvider.isPaused 
                                                  ? [rose, lavender] 
                                                  : [lavender, const Color(0xFF8872C4)],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: timerProvider.isPaused ? rose.withOpacity(0.4) : lavender.withOpacity(0.4), 
                                                  blurRadius: 20, 
                                                  offset: Offset(0, minDim * 0.02)
                                                )
                                              ]
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(timerProvider.isPaused ? Icons.play_arrow : Icons.pause, color: Colors.white, size: minDim * 0.05),
                                              SizedBox(width: minDim * 0.02),
                                              Text(
                                                timerProvider.isPaused ? 'Devam Et' : 'Duraklat',
                                                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: minDim * 0.035),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: minDim * 0.04),
                                      // Turu Bitir Butonu
                                      InkWell(
                                        onTap: () => timerProvider.finishLap(),
                                        borderRadius: BorderRadius.circular(minDim * 0.075),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: minDim * 0.06, vertical: minDim * 0.04),
                                          decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(minDim * 0.075),
                                              border: Border.all(color: rose.withOpacity(0.5), width: 1.5),
                                              boxShadow: [
                                                BoxShadow(color: rose.withOpacity(0.15), blurRadius: 20, offset: Offset(0, minDim * 0.02))
                                              ]
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: minDim * 0.025,
                                                height: minDim * 0.025,
                                                decoration: BoxDecoration(
                                                  color: rose,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                              ),
                                              SizedBox(width: minDim * 0.02),
                                              Text(
                                                'Turu Bitir',
                                                style: GoogleFonts.outfit(color: textDeep, fontWeight: FontWeight.w600, fontSize: minDim * 0.035),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                SizedBox(height: minDim * 0.05),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: minDim * 0.04),

                      // 2. KART: TURLAR
                      _buildGlassCard(
                        minDim: minDim,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                   // Text('🌸', style: TextStyle(fontSize: minDim * 0.04)),
                                  //  SizedBox(width: minDim * 0.02),
                                    Text(
                                      'BUGÜNKÜ TURLAR',
                                      // RENGİ SİYAH YAPILDI
                                      style: GoogleFonts.outfit(fontSize: minDim * 0.028, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: minDim * 0.05),

                            timerProvider.laps.isEmpty
                                ? Padding(
                              padding: EdgeInsets.symmetric(vertical: minDim * 0.05),
                              // EĞER TUR YOKSA ÇIKAN YAZI DA SİYAH YAPILDI
                              child: Center(child: Text('Henüz tur yok, hadi başla!', style: GoogleFonts.outfit(color: textSoft, fontSize: minDim * 0.035))),
                            )
                                : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: timerProvider.laps.length,
                              itemBuilder: (context, index) {
                                final lap = timerProvider.laps[index];
                                return Container(
                                  margin: EdgeInsets.only(bottom: minDim * 0.02),
                                  padding: EdgeInsets.symmetric(horizontal: minDim * 0.04, vertical: minDim * 0.03),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(minDim * 0.03),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(minDim * 0.02),
                                        decoration: BoxDecoration(color: const Color(0xFFF5D0E3), borderRadius: BorderRadius.circular(minDim * 0.02)),
                                        child: Text('${index + 1}', style: GoogleFonts.outfit(fontSize: minDim * 0.025, fontWeight: FontWeight.bold, color: textMid)),
                                      ),
                                      SizedBox(width: minDim * 0.03),
                                      Text('${index + 1}. Tur ', style: GoogleFonts.outfit(fontWeight: FontWeight.w500, color: Colors.black, fontSize: minDim * 0.035)),
                                      const Spacer(),
                                      Text(
                                        _formatMainTime(Duration(seconds: lap.durationInSeconds)),
                                        style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: textDeep, fontSize: minDim * 0.04),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),

                            Divider(color: Colors.white, thickness: 1.5, height: minDim * 0.075),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // RENGİ SİYAH YAPILDI
                                Text('TOPLAM SÜRE', style: GoogleFonts.outfit(fontSize: minDim * 0.028, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black)),
                                Text(
                                  _formatMainTime(timerProvider.totalElapsed),
                                  style: GoogleFonts.outfit(fontSize: minDim * 0.04, fontWeight: FontWeight.w600, color: rose),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: minDim * 0.06),

                      // GÜNÜ BİTİR BUTONU
                      ElevatedButton.icon(
                        onPressed: timerProvider.laps.isEmpty && !isRunning
                            ? null
                            : () {
                          final totalTime = timerProvider.totalElapsed;
                          _showEndDayDialog(context, totalTime, timerProvider);
                        },
                        label: Text('Günü Bitir', style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: minDim * 0.04)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.7),
                          foregroundColor: textMid,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(horizontal: minDim * 0.075, vertical: minDim * 0.035),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(minDim * 0.075)),
                          side: const BorderSide(color: Colors.white),
                        ),
                      ),

                      // HAFTALIK GRAFİK
                      SizedBox(height: minDim * 0.08),
                      const WeeklyChart(),
                      SizedBox(height: minDim * 0.1),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // home_screen.dart dosyasının en altındaki fonksiyonu bununla değiştir
  Widget _buildGlassCard({required double minDim, required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(minDim * 0.07),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          // Padding'i artırdık (Eskiden 0.06 idi)
          padding: EdgeInsets.all(minDim * 0.08),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.55),
            borderRadius: BorderRadius.circular(minDim * 0.07),
            border: Border.all(color: Colors.white.withOpacity(0.8)),
            boxShadow: [
              BoxShadow(color: const Color(0xFF2D1B3D).withOpacity(0.05), blurRadius: 24, offset: Offset(0, minDim * 0.01))
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}