import 'package:flutter/material.dart';

import 'data/announcements_repository.dart';
import 'firebase/firebase_bootstrap.dart';
import 'screens/login_screen.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  // Same Firestore `announcements` collection as the admin web dashboard.
  LiveAnnouncements.instance.ensureListening();
  runApp(const SuperHealthCenterApp());
}

class SuperHealthCenterApp extends StatelessWidget {
  const SuperHealthCenterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Health Center',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.mintBackground,
        inputDecorationTheme: const InputDecorationTheme(
          border: InputBorder.none,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
