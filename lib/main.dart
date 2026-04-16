import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // EKLENEN IMPORT

import 'providers/timer_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

void main() async { // async EKLENDİ
  // Flutter motorunun tam olarak başlatıldığından emin oluyoruz
  WidgetsFlutterBinding.ensureInitialized();

  // Uygulama ekrana çizilmeden önce Türkçe tarih formatını hazır hale getiriyoruz
  await initializeDateFormatting('tr_TR', null);

  runApp(const BloomApp());
}

class BloomApp extends StatelessWidget {
  const BloomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TimerProvider(),
      child: MaterialApp(
        title: 'Bloom',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        //home: const HomeScreen(),
        home: const SplashScreen(),
      ),
    );
  }
}