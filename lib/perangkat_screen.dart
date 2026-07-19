import 'package:flutter/material.dart';

class PerangkatScreen extends StatelessWidget {
  final bool isOtomatis;
  final bool pompa1Aktif;
  final bool pompa2Aktif;
  final bool aeratorAktif;
  
  // Fungsi penampung perubahan state dari user
  final ValueChanged<bool> onModeChanged;
  final ValueChanged<bool> onPompa1Changed;
  final ValueChanged<bool> onPompa2Changed;
  final ValueChanged<bool> onAeratorChanged;

  const PerangkatScreen({
    super.key,
    required this.isOtomatis,
    required this.pompa1Aktif,
    required this.pompa2Aktif,
    required this.aeratorAktif,
    required this.onModeChanged,
    required this.onPompa1Changed,
    required this.onPompa2Changed,
    required this.onAeratorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kontrol & Mode Perangkat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // KARTU INDIKATOR MODE
            Card(
              elevation: 4,
              color: isOtomatis ? Colors.blue.shade50 : Colors.orange.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOtomatis ? 'Mode: Otomatis' : 'Mode: Manual (Override)',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isOtomatis 
                                ? 'Sistem otomatis mengontrol pompa berdasarkan sensor.' 
                                : 'Anda dapat mengontrol semua perangkat secara mandiri.',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isOtomatis,
                      activeColor: Colors.blue,
                      onChanged: onModeChanged,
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

            // DAFTAR PERANGKAT
            Expanded(
              child: ListView(
                children: [
                  _buildDeviceCard(
                    name: 'Pompa 1 (Kuras Air)',
                    isActive: pompa1Aktif,
                    icon: Icons.local_activity,
                    color: Colors.red,
                    onChanged: isOtomatis ? null : onPompa1Changed,
                  ),
                  _buildDeviceCard(
                    name: 'Pompa 2 (Tambah Air)',
                    isActive: pompa2Aktif,
                    icon: Icons.water_drop,
                    color: Colors.blue,
                    onChanged: isOtomatis ? null : onPompa2Changed,
                  ),
                  _buildDeviceCard(
                    name: 'Aerator Oksigen',
                    isActive: aeratorAktif,
                    icon: Icons.air,
                    color: Colors.teal,
                    onChanged: isOtomatis ? null : onAeratorChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
          onChanged: onChanged, 
        ),
      ),
    );
  }
}