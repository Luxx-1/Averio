import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'tambah_jadwal_pengeluaran_page.dart';

class JadwalPengeluaranPage extends StatefulWidget {
  const JadwalPengeluaranPage({super.key});

  @override
  State<JadwalPengeluaranPage> createState() => _JadwalPengeluaranPageState();
}

class _JadwalPengeluaranPageState extends State<JadwalPengeluaranPage> {
  Future<List<Map<String, dynamic>>>? futureJadwal;

  @override
  void initState() {
    super.initState();
    cleanExpiredJadwal().then((_) => loadData());
  }

  DateTime hitungTanggalAkhir(String tanggal, String periode) {
    DateTime tgl = DateTime.parse(tanggal);

    switch (periode) {
      case 'mingguan':
        return tgl.add(const Duration(days: 7));
      case 'bulanan':
        return tgl.add(const Duration(days: 30));
      case 'tahunan':
        return tgl.add(const Duration(days: 365));
      default:
        return tgl;
    }
  }

  Future<void> cleanExpiredJadwal() async {
    final db = await DBHelper.instance.database;
    final all = await db.query('jadwal_pengeluaran');

    DateTime now = DateTime.now();

    for (var item in all) {
      final String tanggal = (item['tanggal'] ?? "") as String;
      final String periode = (item['periode'] ?? "mingguan") as String;

      DateTime expired = hitungTanggalAkhir(tanggal, periode);

      if (expired.isBefore(now)) {
        await db.delete(
          'jadwal_pengeluaran',
          where: 'id = ?',
          whereArgs: [item['id']],
        );
      }
    }
  }

  Future<List<Map<String, dynamic>>> loadJadwal() async {
    final db = await DBHelper.instance.database;
    return await db.query('jadwal_pengeluaran', orderBy: 'tanggal ASC');
  }

  void loadData() {
    setState(() {
      futureJadwal = loadJadwal();
    });
  }

  Future<void> deleteAllRelated() async {
    final db = await DBHelper.instance.database;

    await db.delete('jadwal_pengeluaran');
    await db.delete('pengeluaran');
    await db.delete('budget');
  }

  Future<void> deleteJadwal(int id) async {
    await deleteAllRelated();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Semua jadwal pengeluaran terhapus")),
    );

    loadData();
  }

  void showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Hapus Semua Jadwal"),
          content: const Text(
            "Yakin ingin menghapus semua jadwal pengeluaran?",
          ),
          actions: [
            TextButton(
              child: const Text("Batal"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: const Text("Hapus", style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.pop(context);
                deleteJadwal(id);
              },
            ),
          ],
        );
      },
    );
  }

  void editJadwal(Map<String, dynamic> data) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TambahJadwalPengeluaranPage(isEdit: true, data: data),
      ),
    );

    if (result == true) {
      loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Jadwal berhasil diperbarui")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Pengeluaran')),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: futureJadwal,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;

          if (data.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Belum ada jadwal pengeluaran",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),

                  // ======== TOMBOL KAYA DI PAGE TAMBAH PENGELUARAN =========
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      "Tambah Jadwal",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 12,
                      ),
                      backgroundColor: const Color(0xff0039e7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 3,
                    ),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TambahJadwalPengeluaranPage(),
                        ),
                      );
                      if (result == true) loadData();
                    },
                  ),
                ],
              ),
            );
          }

          // LIST JADWAL
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text("${item['kategori']} • Rp ${item['nominal']}"),
                  subtitle: Text(
                    "${item['tanggal']} • ${item['keterangan'] ?? ''} (${item['periode']})",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => editJadwal(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => showDeleteDialog(item['id']),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
