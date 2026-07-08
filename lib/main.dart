import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:miawku/login_screen.dart';
import 'package:miawku/home_screen.dart';
import 'package:miawku/cat_onboarding_screen.dart';
import 'package:miawku/utils/app_styles.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'package:miawku/utils/latency_tester.dart';
import 'package:miawku/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Run independent initializations in parallel for faster startup
    await Future.wait([
      Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Firebase initialization timeout');
        },
      ),
      initializeDateFormatting('id_ID', null),
      AppStyles.preload(), // Preload Google Fonts to avoid first-frame jank
      NotificationService.instance.initialize(),
    ]);

    // Start latency test listener (runs in background globally)
    startLatencyTest();
  } catch (e) {
    debugPrint('Initialization error: $e');
  }

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiawKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: false, // Better performance on older devices
      ),
      home: const AuthWrapper(),
      // Performance optimizations
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(
              1.0,
            ), // Prevent excessive scaling
          ),
          child: child!,
        );
      },
      // Additional performance optimizations
      showPerformanceOverlay: false,
      checkerboardRasterCacheImages: false,
      checkerboardOffscreenLayers: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show error if stream has error
        if (snapshot.hasError) {
          debugPrint('Auth stream error: ${snapshot.error}');
          return const LoginScreen();
        }

        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat...'),
                ],
              ),
            ),
          );
        }

        // User is logged in - check onboarding status
        if (snapshot.hasData && snapshot.data != null) {
          return _AuthenticatedUserRouter(user: snapshot.data!);
        }

        // User is not logged in
        return const LoginScreen();
      },
    );
  }
}

class _AuthenticatedUserRouter extends StatelessWidget {
  final User user;

  const _AuthenticatedUserRouter({required this.user});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DataSnapshot>(
      future: FirebaseDatabase.instance
          .ref('users/${user.uid}/onboardingComplete')
          .get()
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Database timeout');
            },
          ),
      builder: (context, snapshot) {
        // Show error state
        if (snapshot.hasError) {
          debugPrint('Onboarding check error: ${snapshot.error}');
          // On error, go to onboarding to be safe
          return const CatOnboardingScreen();
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memeriksa akun...'),
                ],
              ),
            ),
          );
        }

        // Check if onboarding is complete
        if (snapshot.hasData &&
            snapshot.data!.exists &&
            snapshot.data!.value == true) {
          return HomeScreen(userId: user.uid);
        }

        // Onboarding not complete, go to onboarding
        return const CatOnboardingScreen();
      },
    );
  }
}
