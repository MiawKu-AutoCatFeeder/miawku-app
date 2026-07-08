import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    // Web Client ID from Firebase Console - required for Android
    serverClientId:
        '40965381390-l04ua1oeevusoplb0sg7uf353pv9k4ei.apps.googleusercontent.com',
  );

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Sign out first to force account selection
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Validate that we have the necessary tokens
      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        throw Exception('Missing Google Auth Token');
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the credential
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase errors
      switch (e.code) {
        case 'account-exists-with-different-credential':
          throw Exception('Akun sudah ada dengan metode login berbeda');
        case 'invalid-credential':
          throw Exception('Kredensial tidak valid');
        case 'operation-not-allowed':
          throw Exception('Operasi tidak diizinkan');
        case 'user-disabled':
          throw Exception('Akun pengguna telah dinonaktifkan');
        case 'user-not-found':
          throw Exception('Pengguna tidak ditemukan');
        case 'wrong-password':
          throw Exception('Password salah');
        case 'invalid-verification-code':
          throw Exception('Kode verifikasi tidak valid');
        case 'invalid-verification-id':
          throw Exception('ID verifikasi tidak valid');
        default:
          throw Exception('Error Firebase: ${e.message}');
      }
    } catch (e) {
      // Error is handled by the caller
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
