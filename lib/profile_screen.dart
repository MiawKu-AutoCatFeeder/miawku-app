import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:miawku/login_screen.dart';
import 'package:miawku/edit_cat_profile_screen.dart';
import 'package:miawku/utils/app_styles.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final DatabaseReference _userRef;
  StreamSubscription<DatabaseEvent>? _userSubscription;
  Map<String, dynamic>? _catData;
  bool _isDeleting = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _userRef = FirebaseDatabase.instance.ref('users/${widget.userId}/kucing');
    _userSubscription = _userRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        final newData = Map<String, dynamic>.from(event.snapshot.value as Map);
        if (_catData?.toString() != newData.toString()) {
          setState(() => _catData = newData);
        }
      }
    });
  }

  String _calculateAge(String? birthDateString) {
    if (birthDateString == null) return 'N/A';
    try {
      final birthDate = DateTime.parse(birthDateString);
      final today = DateTime.now();
      int years = today.year - birthDate.year;
      int months = today.month - birthDate.month;
      if (months < 0) {
        years--;
        months += 12;
      }
      return '$years tahun, $months bulan';
    } catch (e) {
      return 'N/A';
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  // ─── Delete Account: double verification ─────────────────────────────
  Future<void> _handleDeleteAccount() async {
    // === First confirmation dialog ===
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radius16),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppStyles.redText,
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Hapus Akun?', style: AppStyles.heading18Bold),
            ),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus akun ini?\n\n'
          'Semua data termasuk profil kucing, jadwal, dan riwayat pemberian makan akan dihapus secara permanen.',
          style: AppStyles.body14,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: AppStyles.body14.copyWith(color: AppStyles.greyText),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppStyles.redButton,
              shape: RoundedRectangleBorder(borderRadius: AppStyles.radius8),
            ),
            child: Text(
              'Ya, Lanjutkan',
              style: AppStyles.body14.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (firstConfirm != true || !mounted) return;

    // === Second confirmation dialog (final warning) ===
    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radius16),
        title: Row(
          children: [
            Icon(Icons.delete_forever, color: AppStyles.redDark, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Konfirmasi Terakhir',
                style: AppStyles.heading18Bold.copyWith(
                  color: AppStyles.redDark,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'PERINGATAN: Tindakan ini TIDAK DAPAT DIBATALKAN!\n\n'
          'Akun Anda beserta seluruh data di Firebase akan dihapus permanen. '
          'Anda harus membuat akun baru jika ingin menggunakan aplikasi ini kembali.\n\n'
          'Apakah Anda benar-benar yakin?',
          style: AppStyles.body14,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: AppStyles.body14.copyWith(color: AppStyles.greyText),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppStyles.redDark,
              shape: RoundedRectangleBorder(borderRadius: AppStyles.radius8),
            ),
            child: Text(
              'Hapus Permanen',
              style: AppStyles.body14.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (secondConfirm != true || !mounted) return;

    // === Proceed with deletion ===
    setState(() => _isDeleting = true);

    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // 1. Delete user data from Firebase RTDB
      final userRtdbRef = FirebaseDatabase.instance.ref(
        'users/${widget.userId}',
      );
      await userRtdbRef.remove();

      // 2. Re-authenticate with Google before deleting Firebase Auth account
      //    (required if the last sign-in was too long ago)
      try {
        final googleSignIn = GoogleSignIn();
        final googleUser = await googleSignIn.signIn();
        if (googleUser != null) {
          final googleAuth = await googleUser.authentication;
          final credential = GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          );
          await user.reauthenticateWithCredential(credential);
        }
      } catch (_) {
        // Re-auth may fail if session is still fresh — continue anyway
      }

      // 3. Delete the Firebase Auth account
      await user.delete();

      // 4. Sign out Google
      await GoogleSignIn().signOut();

      if (!mounted) return;

      // 5. Navigate to login
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus akun: ${e.message}'),
          backgroundColor: AppStyles.redButton,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: AppStyles.redButton,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final user = _auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text('Profil', style: AppStyles.heading18Bold),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isDeleting
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Menghapus akun...', style: AppStyles.body14),
                ],
              ),
            )
          : _catData == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildUserCard(user),
                  const SizedBox(height: 24),
                  _buildCatInfoCard(),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: Text(
                      'Logout',
                      style: AppStyles.heading16SemiBoldWhite,
                    ),
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppStyles.redButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppStyles.radius12,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildUserCard(User? user) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: AppStyles.radius15),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: user?.photoURL != null
                  ? NetworkImage(user!.photoURL!)
                  : null,
              child: user?.photoURL == null
                  ? const Icon(Icons.person, size: 30)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.displayName ?? 'User',
                    style: AppStyles.heading18Bold,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'Email tidak tersedia',
                    style: AppStyles.body14.copyWith(color: AppStyles.greyText),
                  ),
                ],
              ),
            ),
            // Delete account button
            IconButton(
              onPressed: _handleDeleteAccount,
              icon: Icon(Icons.delete_outline, color: AppStyles.redText),
              tooltip: 'Hapus Akun',
              style: IconButton.styleFrom(
                backgroundColor: AppStyles.redBg,
                shape: RoundedRectangleBorder(borderRadius: AppStyles.radius8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: AppStyles.radius15),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informasi Kucing',
                style: AppStyles.heading18Bold.copyWith(
                  color: AppStyles.greenDark,
                ),
              ),
              const Divider(thickness: 1.5, height: 24),
              _InfoRow(
                icon: Icons.pets,
                label: 'Nama',
                value: _catData?['nama'] ?? 'N/A',
              ),
              _InfoRow(
                icon: Icons.category,
                label: 'Ras',
                value: _catData?['breed'] ?? 'N/A',
              ),
              _InfoRow(
                icon: Icons.male,
                label: 'Jenis Kelamin',
                value: _catData?['gender'] ?? 'N/A',
              ),
              _InfoRow(
                icon: Icons.cake,
                label: 'Umur',
                value: _calculateAge(_catData?['birthDate']),
              ),
              _InfoRow(
                icon: Icons.healing,
                label: 'Sterilisasi',
                value: _catData?['sterilizationStatus'] ?? 'N/A',
              ),
              _InfoRow(
                icon: Icons.directions_run,
                label: 'Tingkat Aktivitas',
                value: _catData?['activityLevel'] ?? 'N/A',
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit Profil'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditCatProfileScreen(
                          userId: widget.userId,
                          catData: _catData!,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}

/// Extracted as a separate widget to avoid rebuilding on parent setState.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppStyles.greyMedium, size: 20),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(label, style: AppStyles.body14SemiBold),
          ),
          Expanded(flex: 3, child: Text(value, style: AppStyles.body14)),
        ],
      ),
    );
  }
}
