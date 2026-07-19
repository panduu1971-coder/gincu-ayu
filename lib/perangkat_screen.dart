import 'package:flutter/material.dart';

class PerangkatScreen extends StatefulWidget {
  const PerangkatScreen({super.key});

  @override
  State<PerangkatScreen> createState() => _PerangkatScreenState();
}

class _PerangkatScreenState extends State<PerangkatScreen> {
  // Mode Sistem: true = Otomatis, false = Manual
  bool _isOtomatis = true;

  // Status Aktuator (Hanya bisa diubah manual jika _isOtomatis = false)
  bool _pompa1Aktif = false;
  bool _pompa2Aktif = false;
  bool _aeratorAktif = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kontrol & Mode Perangkat',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // KARTU PENGATURAN MODE (OTOMATIS / MANUAL)
            Card(
              elevation: 4,
              color: _isOtomatis ? Colors.blue.shade50 : Colors.orange.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isOtomatis ? 'Mode: Otomatis' : 'Mode: Manual (Override)',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isOtomatis 
                              ? 'Sistem otomatis mengontrol pompa berdasarkan sensor.' 
                              : 'Anda dapat mengontrol semua perangkat secara mandiri.',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    Switch(
                      value: _isOtomatis,
                      activeColor: Colors.blue,
                      onChanged: (value) {
                        setState(() {
                          _isOtomatis = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Daftar Perangkat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // DAFTAR AKTUATOR
            Expanded(
              child: ListView(
                children: [
                  _buildDeviceCard(
                    name: 'Pompa 1 (Kuras Air)',
                    isActive: _pompa1Aktif,
                    icon: Icons.local_activity,
                    color: Colors.red,
                    onChanged: _isOtomatis ? null : (val) => setState(() => _pompa1Aktif = val),
                  ),
                  _buildDeviceCard(
                    name: 'Pompa 2 (Tambah Air)',
                    isActive: _pompa2Aktif,
                    icon: Icons.water_drop,
                    color: Colors.blue,
                    onChanged: _isOtomatis ? null : (val) => setState(() => _pompa2Aktif = val),
                  ),
                  _buildDeviceCard(
                    name: 'Aerator Oksigen',
                    isActive: _aeratorAktif,
                    icon: Icons.air,
                    color: Colors.teal,
                    onChanged: _isOtomatis ? null : (val) => setState(() => _aeratorAktif = val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk baris perangkat
  Widget _buildDeviceCard({
    required String name,
    required bool isActive,
    required IconData icon,
    required Color color,
    required ValueChanged<bool>? onChanged,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive ? color.withOpacity(0.2) : Colors.grey.shade200,
          child: Icon(icon, color: isActive ? color : Colors.grey),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          isActive ? 'Status: AKTIF' : 'Status: MATI',
          style: TextStyle(
            color: isActive ? Colors.green : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Switch(
          value: isActive,
          activeColor: color,
          // Jika onChanged bernilai null (karena Mode Otomatis), switch akan otomatis disable/beku
          onChanged: onChanged, 
        ),
      ),
    );
  }
}