import 'package:flutter/material.dart';
import 'perangkat_screen.dart';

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
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // Data Global Sensor (Disimpan di sini agar tidak ke-reset saat pindah tab)
  double _suhu = 27.5;
  double _ph = 7.2;
  double _turbidity = 15.0;
  double _kadarGas = 0.05;

  // Data Global Perangkat
  bool _isOtomatis = true;
  bool _pompa1Aktif = false; // Kuras
  bool _pompa2Aktif = false; // Tambah
  bool _aeratorAktif = true;

  // Fungsi Evaluasi Otomatisasi Berdasarkan Teori Batas Sensor
  void _jalankanOtomatisasiLokal() {
    if (!_isOtomatis) return; // Jika mode manual, skip fungsi ini

    setState(() {
      // 1. Logika Otomatisasi Suhu (< 24 atau > 31) & pH Air (< 6.0 atau > 9.0) & Gas Amonia (>= 0.6)
      // Jika salah satu kondisi ini kritis/bahaya, pompa 1 (kuras) dan pompa 2 (tambah) aktif otomatis
      if (_suhu < 24.0 || _suhu > 31.0 || _ph < 6.0 || _ph > 9.0 || _kadarGas >= 0.60) {
        _pompa1Aktif = true;
        _pompa2Aktif = true;
      } 
      // 2. Logika Otomatisasi Kekeruhan (> 60 NTU)
      else if (_turbidity > 60.0) {
        _pompa1Aktif = true;
        _pompa2Aktif = true;
      } 
      // Jika semua parameter di zona AMAN atau WASPADA, pompa otomatis mati
      else {
        _pompa1Aktif = false;
        _pompa2Aktif = false;
      }

      // Tambahan logika opsional untuk Aerator (misal amonia mulai waspada/bahaya)
      if (_kadarGas >= 0.51) {
        _aeratorAktif = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Menyusun daftar halaman dengan melempar data dan fungsi pengendali (callback)
    final List<Widget> screens = [
      MonitoringScreen(
        suhu: _suhu,
        ph: _ph,
        turbidity: _turbidity,
        kadarGas: _kadarGas,
        onRefresh: () {
          setState(() {
            // Pengacakan nilai simulasi sensor
            _suhu = 23.5 + (DateTime.now().second % 4) * 2.0;
            _ph = 5.8 + (DateTime.now().second % 5) * 0.7;
            _turbidity = 20.0 + (DateTime.now().second % 3) * 22.0;
            _kadarGas = 0.45 + (DateTime.now().second % 3) * 0.08;
            
            // Jalankan kalkulasi otomatisasi lokal tepat setelah data diacak
            _jalankanOtomatisasiLokal();
          });
        },
      ),
      PerangkatScreen(
        isOtomatis: _isOtomatis,
        pompa1Aktif: _pompa1Aktif,
        pompa2Aktif: _pompa2Aktif,
        aeratorAktif: _aeratorAktif,
        onModeChanged: (val) {
          setState(() {
            _isOtomatis = val;
            _jalankanOtomatisasiLokal(); // Evaluasi ulang saat mode berganti
          });
        },
        onPompa1Changed: (val) => setState(() => _pompa1Aktif = val),
        onPompa2Changed: (val) => setState(() => _pompa2Aktif = val),
        onAeratorChanged: (val) => setState(() => _aeratorAktif = val),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        title: const Row(
          children: [
            Icon(Icons.waves, color: Colors.blueAccent),
            SizedBox(width: 10),
            Text('Catfish-Peace', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Monitoring'),
          BottomNavigationBarItem(icon: Icon(Icons.developer_board), label: 'Perangkat'),
        ],
      ),
    );
  }
}

// HALAMAN MONITORING (Menerima data dari MainNavigation)
class MonitoringScreen extends StatelessWidget {
  final double suhu;
  final double ph;
  final double turbidity;
  final double kadarGas;
  final VoidCallback onRefresh;

  const MonitoringScreen({
    super.key,
    required this.suhu,
    required this.ph,
    required this.turbidity,
    required this.kadarGas,
    required this.onRefresh,
  });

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
    var suhuInfo = _getSuhuStatus(suhu);
    var phInfo = _getPhStatus(ph);
    var turbidityInfo = _getTurbidityStatus(turbidity);
    var gasInfo = _getGasStatus(kadarGas);

    // KENDALI RESPONSIF LAYAR
    double screenWidth = MediaQuery.of(context).size.width;
    
    // Jika layar lebar (>650 logical pixels seperti Web), pakai 4 kolom. Jika HP, tetap 2 kolom.
    int columnCount = screenWidth > 650 ? 4 : 2;
    
    // Mengatur rasio (Lebar : Tinggi). Di Web dibuat 1.4 agar agak persegi panjang mendatar (tidak raksasa)
    double aspectRatio = screenWidth > 650 ? 1.4 : 1.0;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Monitoring Kondisi Air', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: columnCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: aspectRatio,
                children: [
                  _buildSensorCard('Suhu (DS18B20)', '${suhu.toStringAsFixed(1)} °C', suhuInfo['status'], suhuInfo['color'], Icons.thermostat, Colors.orange),
                  _buildSensorCard('Gas Amonia (MQ-135)', '${kadarGas.toStringAsFixed(2)} PPM', gasInfo['status'], gasInfo['color'], Icons.gas_meter, Colors.redAccent),
                  _buildSensorCard('pH Air (pH-4502C)', '${ph.toStringAsFixed(1)} pH', phInfo['status'], phInfo['color'], Icons.science, Colors.green),
                  _buildSensorCard('Kekeruhan (Turbiditas)', '${turbidity.toStringAsFixed(1)} NTU', turbidityInfo['status'], turbidityInfo['color'], Icons.opacity, Colors.teal),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: onRefresh,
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