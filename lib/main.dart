import 'package:advisor_app/consttants.dart'; // Varsayılan olarak consttants.dart'tan renkleri alacak
import 'package:advisor_app/auth/screens/login_screen.dart';
import 'package:advisor_app/auth/screens/register_screen.dart';
import 'package:advisor_app/auth/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // Türkçe destek için

import 'dart:io'; // HttpOverrides için bu import'u ekleyin

// Ekran importları
import 'package:advisor_app/features/movie/screens/movie_home_screen.dart'; // MovieHomeScreen'i import et
import 'package:advisor_app/features/profile/screens/profile_screen.dart'; // ProfileScreen'i import et

const kBlackColor = Color(0xFF393939);
const kLightBlackColor = Color(0xFF8F8F8F);
const kIconColor = Color(0xFFF48A37);
const kProgressIndicator = Color(0xFFBE7066);

final kShadowColor = Color(0xFFD3D3D3).withOpacity(.84);


// Bu sınıf, HTTP istemcisinin kendinden imzalı (self-signed) sertifikaları kabul etmesini sağlar.
// SADECE GELİŞTİRME AMAÇLI KULLANILMALIDIR. Üretim ortamında KULLANMAYIN!
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true; // Tüm sertifikaları kabul et
  }
}

void main() {
  // Uygulama başlamadan önce HttpOverrides'ı global olarak ayarla
  HttpOverrides.global = MyHttpOverrides();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book App', // Başlığı 'Book App' olarak tuttum, isterseniz 'Advisor App' yapabilirsiniz.
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white, // Mevcut scaffoldBackgroundColor'ı korudum
        textTheme: Theme.of(context).textTheme.apply(
          displayColor: kBlackColor,
        ),
        // AppBar teması ekleyelim, MovieHomeScreen'e benzer olsun
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // Şeffaf AppBar
          elevation: 0, // Gölge yok
          iconTheme: IconThemeData(color: kBlackColor), // İkon rengi
          titleTextStyle: TextStyle(color: kBlackColor, fontSize: 20, fontWeight: FontWeight.bold), // Başlık rengi ve stili
        ),
      ),
      home: LoginScreen(), // Mevcut home screen'i korudum
      routes: {
        '/register': (context) => RegisterScreen(),
        '/welcome': (context) => WelcomeScreen(),
        // Yeni eklenen rotalar
        '/movie_home': (context) => const MovieHomeScreen(), // MovieHomeScreen için rota
        '/profile': (context) => const ProfileScreen(), // ProfileScreen için rota (parola güncelleme)
      },
      // Türkçe dil desteği
      supportedLocales: [
        const Locale('tr', 'TR'), // Türkçe
        const Locale('en', 'US'), // Yedek olarak İngilizce
      ],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}