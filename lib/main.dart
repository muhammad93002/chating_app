import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// GPA App Imports
import 'gpa_app/screens/gpa_home_screen.dart';
import 'gpa_app/services/gpa_calculator_service.dart';
import 'gpa_app/utils/gpa_theme.dart';
import 'gpa_app/services/gpa_notification_service.dart';

// Note: Chat App screens are kept in lib/screens/ and lib/services/ 
// but are not used here to keep the GPA app fully independent.
import 'screens/login_screen.dart'; // Reusing your existing login screen

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize GPA Notifications
  await GPANotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GPACalculatorService()),
      ],
      child: const GPAFinalApp(),
    ),
  );
}

class GPAFinalApp extends StatelessWidget {
  const GPAFinalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GPA Pro Calculator',
      theme: GPAAppTheme.lightTheme,
      home: const GPAAuthWrapper(),
    );
  }
}

class GPAAuthWrapper extends StatelessWidget {
  const GPAAuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        // If logged in, show GPA Home, otherwise show Login
        if (snapshot.hasData) {
          return const GPAHomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
