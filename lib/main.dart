import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // 1. Import dotenv
import 'theme/app_theme.dart';
import 'routes/app_routes.dart';

void main() async {
  // 2. Ubah main jadi async
  WidgetsFlutterBinding.ensureInitialized(); // 3. Wajib ada sebelum load sistem eksternal
  await dotenv.load(fileName: ".env"); // 4. Load rahasia dari file .env

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dapur Bisnis', // 5. Ubah title aplikasi
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.hppCalculator,
      routes: AppRoutes.routes,
    );
  }
}
