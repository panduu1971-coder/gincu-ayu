import 'package:flutter/material.dart';
import 'perangkat_screen.dart'; // MENGIMPOR FILE BARU YANG TADI BUAT

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catfish-Peace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainNavigation(), // Menggunakan wrapper navigasi sebagai halaman utama
    );
  }
}

// Wrapper untuk Navigasi Utama Aplikasi
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0; // Index halaman yang aktif

  // Daftar halaman navigasi
  final List<Widget> _screens = [
    const MonitoringScreen(), // Halaman ke-0 (Sensor)
    const PerangkatScreen(),  // Halaman ke-1 (Perangkat dari file sebelah)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        title: const Row(
          children: [
            Icon(Icons.waves, color: Colors.blueAccent),
            SizedBox(width: 10),
            Text(
              'Catfish-Peace',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: _screens[_selectedIndex], // Menampilkan halaman sesuai index tombol bawah
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index; // Pindah halaman saat ikon ditekan
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Monitoring',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.developer_board),
            label: 'Perangkat',
          ),
        ],
      ),
    );
  }
}

// HALAMAN 1: MONITORING SENSOR (Pindahan dari kode lama)
class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  double _suhu = 27.5;
  double _ph = 7.2;
  double _turbidity = 15.0;
  double _kadarGas = 0.05;

  Map<String, dynamic> _getSuhuStatus(double val) {
    if (val >= 25.0 && val <= 30.0) return {'status': 'Aman', 'color': Colors.green};
    if ((val >= 24.0 && val < 25.0) || (val > 30.0 && val <= 31.0)) return {'status': 'Waspada', 'color': Colors.orange};
    return {'status': 'Bahaya', 'color': Colors.red};
  }

  Map<String, dynamic> _getPhStatus(double val) {
    if (val >= 6.5 && val <= 8.5) return {'status': 'Aman', 'color': Colors.green};
    if ((val >= 6.0 && val < 6.5) || (val > 8.5 && val <= 9.0)) return {'status': 'Waspada', 'color': Colors.orange};
    return {'status': 'Bahaya', 'color': Colors.red};
  }

  Map<String, dynamic> _getTurbidityStatus(double val) {
    if (val >= 0.0 && val <= 50.0) return {'status': 'Aman', 'color': Colors.green};
    if (val > 50.0 && val <= 60.0) return {'status': 'Waspada', 'color': Colors.orange};
    return {'status': 'Bahaya', 'color': Colors.red};
  }

  Map<String, dynamic> _getGasStatus(double val) {
    if (val <= 0.50) return {'status': 'Aman', 'color': Colors.green};
    if (val > 0.50 && val < 0.60) return {'status': 'Waspada', 'color': Colors.orange};
    return {'status': 'Bahaya', 'color': Colors.red};
  }

  @override
  Widget build(BuildContext context) {
    var suhuInfo = _getSuhuStatus(_suhu);
    var phInfo = _getPhStatus(_ph);
    var turbidityInfo = _getTurbidityStatus(_turbidity);
    var gasInfo = _getGasStatus(_kadarGas);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monitoring Kondisi Air',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildSensorCard('Suhu (DS18B20)', '${_suhu.toStringAsFixed(1)} °C', suhuInfo['status'], suhuInfo['color'], Icons.thermostat, Colors.orange),
                  _buildSensorCard('Gas Amonia (MQ-135)', '${_kadarGas.toStringAsFixed(2)} PPM', gasInfo['status'], gasInfo['color'], Icons.gas_meter, Colors.redAccent),
                  _buildSensorCard('pH Air (pH-4502C)', '${_ph.toStringAsFixed(1)} pH', phInfo['status'], phInfo['color'], Icons.science, Colors.green),
                  _buildSensorCard('Kekeruhan (Turbiditas)', '${_turbidity.toStringAsFixed(1)} NTU', turbidityInfo['status'], turbidityInfo['color'], Icons.opacity, Colors.teal),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _suhu = 23.5 + (DateTime.now().second % 4) * 2.0;
            _ph = 5.8 + (DateTime.now().second % 5) * 0.7;
            _turbidity = 20.0 + (DateTime.now().second % 3) * 22.0;
            _kadarGas = 0.45 + (DateTime.now().second % 3) * 0.08;
          });
        },
        tooltip: 'Refresh Data',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildSensorCard(String title, String value, String status, Color statusColor, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
              child: Text(status, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: statusColor)),
            ),
          ],
        ),
      ),
    );
  }
}