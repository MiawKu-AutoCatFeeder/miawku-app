import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/schedule_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String catId;

  const DashboardScreen({super.key, required this.catId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseReference _catRef = FirebaseDatabase.instance.ref();

  void _feedNow() {
    final historyRef = _catRef.child('cats/${widget.catId}/history').push();
    historyRef.set({
      'timestamp': DateTime.now().toIso8601String(),
      'foodAmount': 50, // Placeholder amount
      'catWeight': 5.2, // Placeholder weight
    });
  }

  void _navigateToSchedule() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ScheduleScreen(catId: widget.catId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: _catRef.child('cats/${widget.catId}').onValue,
        builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: Text('Gagal memuat data kucing.'));
          }

          final catData = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final catName = catData['name'] ?? 'Kucing';

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(
                  'Halo, $catName!',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                ),
                floating: true,
                snap: true,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFoodStockCard(),
                      const SizedBox(height: 16),
                      _buildWeightCard(catData),
                      const SizedBox(height: 16),
                      _buildNextFeedingCard(),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.fastfood, color: Colors.white),
                        label: Text('Beri Makan Sekarang', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                        onPressed: _feedNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFoodStockCard() {
    // Placeholder data for now
    double foodPercentage = 0.75; 

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stok Pakan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                  const SizedBox(height: 8),
                  Text('${(foodPercentage * 100).toStringAsFixed(0)}% Tersisa', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.green.shade900)),
                ],
              ),
            ),
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                value: foodPercentage,
                strokeWidth: 8,
                backgroundColor: Colors.green.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightCard(Map<String, dynamic> catData) {
    // Placeholder data for now
    String latestWeight = "5.2 kg";
    String weightStatus = "Normal";

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Berat Badan', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(latestWeight, style: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.w700)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(weightStatus, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.blue.shade800)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

   Widget _buildNextFeedingCard() {
    // Placeholder data for now
    String nextFeedingTime = "18:00";

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const Icon(Icons.timer, color: Colors.orange, size: 40),
        title: Text('Jadwal Makan Berikutnya', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        subtitle: Text(nextFeedingTime, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: _navigateToSchedule,
      ),
    );
  }
}
