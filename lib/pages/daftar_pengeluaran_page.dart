import 'package:flutter/material.dart';
import 'package:averio_v0/database/db_helper.dart';

class DaftarPengeluaranPage extends StatefulWidget {
  const DaftarPengeluaranPage({super.key});

  @override
  State<DaftarPengeluaranPage> createState() => _DaftarPengeluaranPageState();
}

class _DaftarPengeluaranPageState extends State<DaftarPengeluaranPage> {
  List<Map<String, dynamic>> _pengeluaranList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPengeluaran();
  }

  Future<void> _loadPengeluaran() async {
    final data = await DBHelper.instance.getPengeluaran();

    setState(() {
      _pengeluaranList = data;
      _isLoading = false;
    });
  }

  String formatTanggal(String tgl) {
    try {
      final date = DateTime.parse(tgl);
      return "${date.day.toString().padLeft(2, '0')}-"
          "${date.month.toString().padLeft(2, '0')}-"
          "${date.year}";
    } catch (_) {
      return tgl;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pengeluaran')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pengeluaranList.isEmpty
          ? const Center(
              child: Text(
                "Belum ada pengeluaran",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _pengeluaranList.length,
              itemBuilder: (context, index) {
                final item = _pengeluaranList[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    title: Text(
                      item['kategori'] ?? "-",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      "Tanggal: ${formatTanggal(item['tanggal'])}",
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: Text(
                      "Rp ${item['nominal'].toString().replaceAll(".0", "")}",
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
