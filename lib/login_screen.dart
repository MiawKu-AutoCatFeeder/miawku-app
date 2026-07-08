import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:miawku/services/auth_service.dart';
import 'package:miawku/cat_onboarding_screen.dart';
import 'package:miawku/home_screen.dart';
import 'package:miawku/utils/app_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userCredential = await _authService.signInWithGoogle();

      if (userCredential != null && mounted) {
        // Check if user has completed onboarding
        final userId = userCredential.user!.uid;
        final database = FirebaseDatabase.instance.ref();

        final onboardingSnapshot = await database
            .child('users/$userId/onboardingComplete')
            .get();

        if (onboardingSnapshot.exists && onboardingSnapshot.value == true) {
          // User has completed onboarding, go to home with userId
          if (mounted) {
            // Show welcome back message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Selamat datang kembali! 👋'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScreen(userId: userId),
              ),
            );
          }
        } else {
          // New user, go to onboarding
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const CatOnboardingScreen(),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Gagal masuk. Silakan coba lagi.';

        // Provide more specific error messages
        String errorString = e.toString();
        if (errorString.contains('network') ||
            errorString.contains('Network')) {
          errorMessage = 'Tidak ada koneksi internet. Periksa koneksi Anda.';
        } else if (errorString.contains('cancelled') ||
            errorString.contains('cancel')) {
          errorMessage = 'Login dibatalkan.';
        } else if (errorString.contains('sign_in_failed')) {
          errorMessage =
              'Gagal masuk dengan Google. Pastikan Google Play Services terinstal.';
        } else if (errorString.contains('Missing Google Auth Token')) {
          errorMessage = 'Token Google tidak tersedia. Coba lagi.';
        } else if (errorString.contains('PlatformException')) {
          errorMessage =
              'Error platform. Pastikan aplikasi dikonfigurasi dengan benar.';
        } else if (errorString.contains('Akun sudah ada') ||
            errorString.contains('Kredensial') ||
            errorString.contains('Error Firebase')) {
          // Use the specific error message thrown by AuthService
          errorMessage = errorString.replaceAll('Exception: ', '');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Tutup',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppStyles.greenGradient),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo/Icon
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppStyles.iconShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Icon(
                        Icons.pets,
                        size: 80,
                        color: AppStyles.greenPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // App Name
                  Text(
                    'MiawKu',
                    style: AppStyles.title42Bold.copyWith(
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tagline
                  Text(
                    'Aplikasi Perawatan Kucing Kesayanganmu',
                    textAlign: TextAlign.center,
                    style: AppStyles.body16.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 60),

                  // Google Sign In Button
                  _isLoading
                      ? Column(
                          children: [
                            const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Sedang masuk...',
                              style: AppStyles.body14White,
                            ),
                          ],
                        )
                      : ElevatedButton(
                          onPressed: _signInWithGoogle,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppStyles.radius30,
                            ),
                            elevation: 5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/icon/google_logo.png',
                                width: 24,
                                height: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Masuk dengan Google',
                                style: AppStyles.body16Medium,
                              ),
                            ],
                          ),
                        ),
                  const SizedBox(height: 40),

                  // Footer text
                  Text(
                    'Dengan masuk, kamu menyetujui\nSyarat & Ketentuan kami',
                    textAlign: TextAlign.center,
                    style: AppStyles.body12.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
