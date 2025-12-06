import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String catId;

  const ProfileScreen({super.key, required this.catId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final DatabaseReference _catRef;
  StreamSubscription<DatabaseEvent>? _catSubscription;
  Map<String, dynamic>? _catData;

  @override
  void initState() {
    super.initState();
    _catRef = FirebaseDatabase.instance.ref('cats/${widget.catId}');
    _catSubscription = _catRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        setState(() {
          _catData = Map<String, dynamic>.from(event.snapshot.value as Map);
        });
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
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text('Profil', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: _catData == null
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
                    label: Text('Logout', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
              child: user?.photoURL == null ? const Icon(Icons.person, size: 30) : null,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.displayName ?? 'User', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(user?.email ?? 'Email tidak tersedia', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Kucing',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green.shade800),
            ),
            const Divider(thickness: 1.5, height: 24),
            _buildInfoRow(Icons.pets, 'Nama', _catData?['name'] ?? 'N/A'),
            _buildInfoRow(Icons.category, 'Ras', _catData?['breed'] ?? 'N/A'),
            _buildInfoRow(Icons.cake, 'Umur', _calculateAge(_catData?['birthDate'])),
            _buildInfoRow(Icons.healing, 'Sterilisasi', _catData?['sterilizationStatus'] ?? 'N/A'),
            _buildInfoRow(Icons.directions_run, 'Tingkat Aktivitas', _catData?['activityLevel'] ?? 'N/A'),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Edit Profil'),
                onPressed: () {
                  // TODO: Implement edit cat profile functionality
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade500, size: 20),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 3,
            child: Text(value, style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _catSubscription?.cancel();
    super.dispose();
  }
}
