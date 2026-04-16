import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// SingleTickerProviderStateMixin'i animasyonlar için ekledik
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  // Büyüme (Scale) animasyonu değişkeni - Sadece logo için
  late Animation<double> _scaleAnimation;
  // Şeffaflık (Opacity) animasyonu değişkeni - Sadece logo için
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Animasyon Kontrolcüsünü Ayarla (Toplam süre 2 saniye - Odaklanmış ve akıcı)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // 2. Büyüme Animasyonunu Tanımla (0.5 yarı boyuttan başla, 1.0 tam boyuta gel)
    // Curves.easeOutQuart ile başlangıç yumuşak, bitiş decisive ve profesyonel olur.
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );

    // 3. Şeffaflık Animasyonunu Tanımla (0.0 şeffaf başla, 1.0 tam görünür)
    // Logonun "açılma" efektini sağlar
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // 4. Animasyonu Başlat
    _controller.forward();

    // 5. Animasyon bittikten biraz sonra (Toplam 3 saniye) Ana Ekrana geç
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    // Animasyon kontrolcüsünü hafızadan temizle
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // EKRAN BOYUTLARINI ALIYORUZ
    final size = MediaQuery.of(context).size;
    final double minDim = size.shortestSide > 600 ? 600 : size.shortestSide;

    return Scaffold(
      backgroundColor: const Color(0xFFEFE5F5), // Temiz, sabit lila arkaplan
      body: Center( // Her şeyi merkeze hizala
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // --- İŞTE O SİHİRLİ DOKUNUŞ: SADECE LOGO BÜYÜYÜP AÇILIYOR ---
            // Hem Büyüme (Scale) hem de Şeffaflık (Opacity) animasyonlarını SADECE logoya uyguladık.
            ScaleTransition(
              scale: _scaleAnimation, // Büyüme animasyonuna bağlı
              child: FadeTransition(
                opacity: _opacityAnimation, // Şeffaflık animasyonuna bağlı
                child: Image.asset(
                  'assets/logo.png', // SADECE senin ana 'Çiçekli Kız' logon
                  width: minDim * 0.75, // Profesyonel ve belirgin bir boyut
                  height: minDim * 0.75,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: minDim * 0.02), // Boşluk

            // "bloom." yazısı (Sabit kalır, büyümez)
            Text(
              'bloom.',
              style: GoogleFonts.cormorantGaramond(
                fontSize: minDim * 0.135,
                fontStyle: FontStyle.italic,
                color: const Color(0xFFE8A0BF),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: minDim * 0.02),

            // Alt yazı (Sabit kalır, büyümez)
            Text(
              'water today, bloom tomorrow',
              style: GoogleFonts.outfit(
                fontSize: minDim * 0.06,
                fontStyle: FontStyle.italic,
                color: const Color(0xFFA88DC0),
                letterSpacing: 2.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}