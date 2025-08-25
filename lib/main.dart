import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '/screens/home_page.dart';
import '/screens/dishes_page.dart';
import '/screens/info_page.dart';
import '/screens/signup.dart';
import 'screens/login.dart';
import 'screens/profile.dart'; // <-- Import the profile page

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- Initialize sqflite for Windows, Linux, and macOS ---
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS)) {
    
    databaseFactory = databaseFactoryFfi;
    sqfliteFfiInit();
  }

  runApp(const RestaurantApp());
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dine Dash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepOrange, fontFamily: 'Arial'),
      initialRoute: '/',
      routes: {
        '/': (context) => HomePage(),
        '/dishes': (context) => DishesPage(),
        '/info': (context) => InfoPage(),
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignUpPage(),
        '/profile': (context) => const ProfilePage(), // <-- Add this line
      },
    );
  }
}
