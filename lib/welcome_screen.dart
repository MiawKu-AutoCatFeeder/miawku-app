import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:myapp/add_cat_screen.dart';
import 'package:myapp/home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final DatabaseReference _catsRef = FirebaseDatabase.instance.ref('cats');

  Future<List<Map<String, dynamic>>> _getCats() async {
    final snapshot = await _catsRef.get();
    if (snapshot.exists && snapshot.value != null) {
      final data = snapshot.value as Map<dynamic, dynamic>;
      final List<Map<String, dynamic>> cats = [];
      data.forEach((key, value) {
        if (value is Map) {
          final catData = Map<String, dynamic>.from(value);
          catData['id'] = key.toString();
          cats.add(catData);
        }
      });
      return cats;
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pilih Kucingmu',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade700,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getCats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final cats = snapshot.data;

          if (cats == null || cats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum ada kucing terdaftar.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AddCatScreen()),
                      );
                    },
                    child: const Text('Daftarkan Kucing'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: cats.length,
            itemBuilder: (context, index) {
              final cat = cats[index];
              return ListTile(
                title: Text(cat['name'] ?? 'Nama tidak diketahui'),
                subtitle: Text('Jenis Kelamin: ${cat['gender'] ?? '-'}'),
                leading: const Icon(Icons.pets),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(catId: cat['id']),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddCatScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
