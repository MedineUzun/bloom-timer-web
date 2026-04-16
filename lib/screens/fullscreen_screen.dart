import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/timer_provider.dart';

class FullscreenScreen extends StatefulWidget {
  const FullscreenScreen({super.key});

  @override
  State<FullscreenScreen> createState() => _FullscreenScreenState();
}

class _FullscreenScreenState extends State<FullscreenScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final timerProvider = Provider.of<TimerProvider>(context);
    final isRunning = timerProvider.isRunning;

    const Color rose = Color(0xFFE8A0BF);
    const Color lavender = Color(0xFFB8A9E0);
    const Color textDeep = Color(0xFF2D1B3D);
    const Color textSoft = Color(0xFFA88DC0);

    // EKRAN BOYUTLARINI ALIYORUZ (Responsive Sihri Burada Başlıyor)
    final size = MediaQuery.of(context).size;
    final minDim = size.shortestSide; // Ekranın en kısa kenarını baz alır ki yatay/dikey bozulmasın
    final screenHeight = size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFEFE5F5),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BackgroundPainter(),
            ),
          ),

          // Kapat Butonu - Ekranın kenarlarına göre dinamik yerleşim
          Positioned(
            top: screenHeight * 0.04,
            right: minDim * 0.075,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close, size: minDim * 0.04), // İkon boyutu orantılı
              label: Text('Küçült', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: minDim * 0.035)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.6),
                foregroundColor: textSoft,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                side: BorderSide(color: Colors.white.withOpacity(0.8)),
                padding: EdgeInsets.symmetric(horizontal: minDim * 0.04, vertical: minDim * 0.02),
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatMainTime(timerProvider.currentLapElapsed),
                  // Font boyutu ekranın genişliğine göre orantılı büyür (Eskiden sabitti: 90)
                  style: GoogleFonts.outfit(fontSize: minDim * 0.22, fontWeight: FontWeight.w100, color: textDeep, letterSpacing: -3),
                ),
                SizedBox(height: screenHeight * 0.07), // Butonla aradaki boşluk esnek

                !isRunning
                ? InkWell(
                    onTap: () => timerProvider.toggleTimer(),
                    borderRadius: BorderRadius.circular(40),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: minDim * 0.125, vertical: minDim * 0.05), // Buton kalınlığı esnek
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(minDim * 0.1),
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
                          Icon(Icons.play_arrow, color: Colors.white, size: minDim * 0.06),
                          SizedBox(width: minDim * 0.025),
                          Text(
                            'Başlat',
                            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: minDim * 0.045),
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
                        borderRadius: BorderRadius.circular(40),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: minDim * 0.08, vertical: minDim * 0.05),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(minDim * 0.1),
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
                              Icon(timerProvider.isPaused ? Icons.play_arrow : Icons.pause, color: Colors.white, size: minDim * 0.06),
                              SizedBox(width: minDim * 0.025),
                              Text(
                                timerProvider.isPaused ? 'Devam Et' : 'Duraklat',
                                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: minDim * 0.045),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: minDim * 0.04), // Aradaki boşluk
                      // Turu Bitir Butonu
                      InkWell(
                        onTap: () => timerProvider.finishLap(),
                        borderRadius: BorderRadius.circular(40),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: minDim * 0.08, vertical: minDim * 0.05),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(minDim * 0.1),
                              border: Border.all(color: rose.withOpacity(0.5), width: 1.5),
                              boxShadow: [
                                BoxShadow(color: rose.withOpacity(0.15), blurRadius: 20, offset: Offset(0, minDim * 0.02))
                              ]
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: minDim * 0.03,
                                height: minDim * 0.03,
                                decoration: BoxDecoration(
                                  color: rose,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              SizedBox(width: minDim * 0.025),
                              Text(
                                'Turu Bitir',
                                style: GoogleFonts.outfit(color: textDeep, fontWeight: FontWeight.w600, fontSize: minDim * 0.045),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final minDim = size.shortestSide; // Arka plandaki halkalar da tablete geçince devleşecek

    final paint = Paint()
      ..color = const Color(0xFFE8A0BF).withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, minDim * 0.4, paint);

    paint.color = const Color(0xFFB8A9E0).withOpacity(0.1);
    canvas.drawCircle(center, minDim * 0.525, paint);

    paint.color = const Color(0xFFB8A9E0).withOpacity(0.06);
    canvas.drawCircle(center, minDim * 0.65, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}