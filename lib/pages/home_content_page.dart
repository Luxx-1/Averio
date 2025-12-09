import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../services/session_manager.dart'; // <-- DITAMBAHKAN
import 'jadwal_pengeluaran_page.dart';
import 'daftar_pengeluaran_page.dart';

class HomeContentPage extends StatefulWidget {
  const HomeContentPage({super.key});

  @override
  State<HomeContentPage> createState() => _HomeContentPageState();
}

class _HomeContentPageState extends State<HomeContentPage> {
  Future<Map<String, dynamic>>? futureData;

  String username = ""; // <-- DITAMBAHKAN

  @override
  void initState() {
    super.initState();
    futureData = loadData();
    loadUsername(); // <-- DITAMBAHKAN
  }

  // ===========================
  // AMBIL USERNAME
  // ===========================
  Future<void> loadUsername() async {
    final name = await SessionManager.getUsername();
    setState(() {
      username = name ?? "User";
    });
  }

  Future<Map<String, dynamic>> loadData() async {
    final db = await DBHelper.instance.database;

    final jadwalResult = await DBHelper.instance.getJadwalPengeluaran();

    double budgetPerHari = 0.0;
    double totalBudget = 0.0;
    double totalPengeluaranHariIni = 0.0;
    double totalPengeluaranKeseluruhan = 0.0;
    double persenPengeluaranHariIni = 0.0;
    List<Map<String, dynamic>> riwayat = [];

    if (jadwalResult.isNotEmpty) {
      final jadwal = jadwalResult.first;
      totalBudget = (jadwal['nominal'] as num).toDouble();

      final String periode = jadwal['periode']?.toString() ?? 'mingguan';

      int pembagi = periode == 'mingguan'
          ? 7
          : periode == 'bulanan'
          ? 30
          : periode == 'tahunan'
          ? 365
          : 7;

      budgetPerHari = totalBudget / pembagi;

      final today = DateTime.now();
      final tanggalHariIni =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final pengeluaranHariIniResult = await db.rawQuery(
        'SELECT SUM(nominal) as total FROM pengeluaran WHERE tanggal = ?',
        [tanggalHariIni],
      );

      totalPengeluaranHariIni = pengeluaranHariIniResult.first['total'] != null
          ? (pengeluaranHariIniResult.first['total'] as num).toDouble()
          : 0.0;

      persenPengeluaranHariIni = budgetPerHari > 0
          ? totalPengeluaranHariIni / budgetPerHari
          : 0.0;

      final totalPengeluaranResult = await db.rawQuery(
        'SELECT SUM(nominal) as total FROM pengeluaran',
      );

      totalPengeluaranKeseluruhan =
          totalPengeluaranResult.first['total'] != null
          ? (totalPengeluaranResult.first['total'] as num).toDouble()
          : 0.0;

      final riwayatResult = await db.query(
        'pengeluaran',
        orderBy: 'id DESC',
        limit: 3,
      );

      riwayat = riwayatResult
          .map(
            (e) => {
              'kategori': e['kategori'],
              'jumlah': (e['nominal'] as num).toDouble(),
              'tanggal': e['tanggal'],
            },
          )
          .toList();
    }

    return {
      'budgetPerHari': budgetPerHari,
      'totalBudget': totalBudget,
      'totalPengeluaranHariIni': totalPengeluaranHariIni,
      'totalPengeluaranKeseluruhan': totalPengeluaranKeseluruhan,
      'persenPengeluaranHariIni': persenPengeluaranHariIni,
      'riwayatList': riwayat,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: futureData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final data = snapshot.data!;

        bool hasJadwal = data['totalBudget'] > 0;

        double totalBudget = hasJadwal ? data['totalBudget'] : 0;
        double totalPengeluaranHariIni = hasJadwal
            ? data['totalPengeluaranHariIni']
            : 0;
        double totalPengeluaranKeseluruhan = hasJadwal
            ? data['totalPengeluaranKeseluruhan']
            : 0;
        double persenPengeluaranHariIni = hasJadwal
            ? data['persenPengeluaranHariIni']
            : 0;

        List<Map<String, dynamic>> riwayatList = hasJadwal
            ? List<Map<String, dynamic>>.from(data['riwayatList'])
            : [];

        double sisaBudgetKeseluruhan =
            totalBudget - totalPengeluaranKeseluruhan;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),

                // =====================================
                // UBAH NICKNAME MENJADI USERNAME ASLI
                // =====================================
                Text(
                  "Selamat datang, $username",
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  "Sisa budget kamu Rp ${sisaBudgetKeseluruhan.toStringAsFixed(0)}",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xff3D5AFE),
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xff3D5AFE), Color(0xff1A237E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total pengeluaranmu hari ini",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Rp ${totalPengeluaranHariIni.toStringAsFixed(0)} (${(persenPengeluaranHariIni * 100).toStringAsFixed(0)}%)",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: persenPengeluaranHariIni > 1
                              ? 1
                              : persenPengeluaranHariIni,
                          backgroundColor: Colors.white24,
                          color: Colors.white,
                          minHeight: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        height: 160,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xff3D5AFE), Color(0xff1A237E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Riwayat pengeluaran",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),

                            if (riwayatList.isEmpty)
                              const Text(
                                "Belum ada data",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),

                            ...riwayatList.map((item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  "${item['tanggal']} • ${item['kategori']} • Rp ${item['jumlah'].toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            }),

                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const DaftarPengeluaranPage(),
                                  ),
                                );
                              },
                              child: const Text(
                                "selengkapnya →",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const JadwalPengeluaranPage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 55,
                        width: 55,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.add,
                            size: 32,
                            color: Color(0xff3D5AFE),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}
