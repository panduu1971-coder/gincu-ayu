import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catfish-Peace',
      debugShowCheckedModeBanner: false, // Menghilangkan banner DEBUG
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Variabel data sensor
  double _suhu = 27.5;
  double _ph = 7.2;
  double _turbidity = 15.0;
  double _kadarGas = 0.05; // Representasi PPM Amonia

  // 1. Logika Status Suhu (Waspada dibuat sempit: 24.0-24.9 atau 30.1-31.0)
  Map<String, dynamic> _getSuhuStatus(double val) {
    if (val >= 25.0 && val <= 30.0) {
      return {'status': 'Aman', 'color': Colors.green};
    } else if ((val >= 24.0 && val < 25.0) || (val > 30.0 && val <= 31.0)) {
      return {'status': 'Waspada', 'color': Colors.orange};
    } else {
      return {'status': 'Bahaya', 'color': Colors.red};
    }
  }

  // 2. Logika Status pH (Waspada dibuat sempit: 6.0-6.4 atau 8.6-9.0)
  Map<String, dynamic> _getPhStatus(double val) {
    if (val >= 6.5 && val <= 8.5) {
      return {'status': 'Aman', 'color': Colors.green};
    } else if ((val >= 6.0 && val < 6.5) || (val > 8.5 && val <= 9.0)) {
      return {'status': 'Waspada', 'color': Colors.orange};
    } else {
      return {'status': 'Bahaya', 'color': Colors.red};
    }
  }

  // 3. Logika Status Turbiditas / Kekeruhan (Waspada dibuat sempit: 51-60 NTU)
  Map<String, dynamic> _getTurbidityStatus(double val) {
    if (val >= 0.0 && val <= 50.0) {
      return {'status': 'Aman', 'color': Colors.green};
    } else if (val > 50.0 && val <= 60.0) {
      return {'status': 'Waspada', 'color': Colors.orange};
    } else {
      return {'status': 'Bahaya', 'color': Colors.red};
    }
  }

  // 4. Logika Status Gas Amonia (Waspada dibuat mepet: 0.51-0.59 PPM)
  Map<String, dynamic> _getGasStatus(double val) {
    if (val <= 0.50) {
      return {'status': 'Aman', 'color': Colors.green};
    } else if (val > 0.50 && val < 0.60) {
      return {'status': 'Waspada', 'color': Colors.orange};
    } else {
      return {'status': 'Bahaya', 'color': Colors.red};
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil status kondisi real-time berdasarkan nilai variabel di atas
    var suhuInfo = _getSuhuStatus(_suhu);
    var phInfo = _getPhStatus(_ph);
    var turbidityInfo = _getTurbidityStatus(_turbidity);
    var gasInfo = _getGasStatus(_kadarGas);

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
                  _buildSensorCard(
                    title: 'Suhu (DS18B20)',
                    value: '${_suhu.toStringAsFixed(1)} °C',
                    status: suhuInfo['status'],
                    statusColor: suhuInfo['color'],
                    icon: Icons.thermostat,
                    color: Colors.orange,
                  ),
                  _buildSensorCard(
                    title: 'Gas Amonia (MQ-135)',
                    value: '${_kadarGas.toStringAsFixed(2)} PPM',
                    status: gasInfo['status'],
                    statusColor: gasInfo['color'],
                    icon: Icons.gas_meter,
                    color: Colors.redAccent,
                  ),
                  _buildSensorCard(
                    title: 'pH Air (pH-4502C)',
                    value: '${_ph.toStringAsFixed(1)} pH',
                    status: phInfo['status'],
                    statusColor: phInfo['color'],
                    icon: Icons.science,
                    color: Colors.green,
                  ),
                  _buildSensorCard(
                    title: 'Kekeruhan (Turbiditas)',
                    value: '${_turbidity.toStringAsFixed(1)} NTU',
                    status: turbidityInfo['status'],
                    statusColor: turbidityInfo['color'],
                    icon: Icons.opacity,
                    color: Colors.teal,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            // Simulasi data acak baru untuk menguji ambang batas (threshold) yang lebih ketat
            _suhu = 23.5 + (DateTime.now().second % 4) * 2.0;       // Menguji rentang dingin/hangat
            _ph = 5.8 + (DateTime.now().second % 5) * 0.7;          // Menguji rentang asam/basa
            _turbidity = 20.0 + (DateTime.now().second % 3) * 22.0; // Menguji rentang aman/waspada/bahaya
            _kadarGas = 0.45 + (DateTime.now().second % 3) * 0.08;  // Menguji rentang amonia yang sangat sensitif
          });
        },
        tooltip: 'Refresh Data',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildSensorCard({
    required String title,
    required String value,
    required String status,
    required Color statusColor,
    required IconData icon,
    required Color color,
  }) {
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
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}