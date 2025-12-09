// import 'package:averio_v0/database/db_helper.dart';

// class DBDummy {
//   static Future<void> insertDummyData() async {
//     final db = await DBHelper.instance.database;

//     // Hapus data lama
//     await db.delete('pengeluaran');
//     await db.delete('budget');
//     await db.delete('jadwal_pengeluaran'); // <-- INI WAJIB

//     // ======= Budget =======
//     await db.insert('budget', {
//       'bulan': 'Desember',
//       'tahun': 2025,
//       'jumlah_budget': 1000000,
//       'periode': 'mingguan', // mingguan, bulanan, tahunan
//       'created_at': DateTime.now().toString(),
//     });

//     // ======= Pengeluaran =======
//     await db.insert('pengeluaran', {
//       'kategori': 'Makan',
//       'nominal': 25000,
//       'keterangan': 'Ayam geprek',
//       'tanggal': '2025-12-06',
//       'created_at': DateTime.now().toString(),
//     });

//     await db.insert('pengeluaran', {
//       'kategori': 'Makan',
//       'nominal': 50000,
//       'keterangan': 'Ayam geprek',
//       'tanggal': '2025-12-06',
//       'created_at': DateTime.now().toString(),
//     });

//     await db.insert('pengeluaran', {
//       'kategori': 'Transport',
//       'nominal': 15000,
//       'keterangan': 'Ojek online',
//       'tanggal': '2025-12-06',
//       'created_at': DateTime.now().toString(),
//     });

//     await db.insert('pengeluaran', {
//       'kategori': 'Belanja',
//       'nominal': 100000,
//       'keterangan': 'Bahan makanan',
//       'tanggal': '2025-12-05',
//       'created_at': DateTime.now().toString(),
//     });

//     await db.insert('pengeluaran', {
//       'kategori': 'Belanja',
//       'nominal': 50000,
//       'keterangan': 'Bahan makanan',
//       'tanggal': '2025-12-05',
//       'created_at': DateTime.now().toString(),
//     });

//     // ======= Jadwal Pengeluaran (INI YANG KURANG) =======
//     await db.insert('jadwal_pengeluaran', {
//       'kategori': 'Langganan Spotify',
//       'nominal': 54000,
//       'tanggal': '2025-12-10',
//       'keterangan': 'Pembayaran bulanan',
//     });

//     await db.insert('jadwal_pengeluaran', {
//       'kategori': 'Cicilan HP',
//       'nominal': 350000,
//       'tanggal': '2025-12-15',
//       'keterangan': 'Cicilan ke-5',
//     });

//     await db.insert('jadwal_pengeluaran', {
//       'kategori': 'Wifi Rumah',
//       'nominal': 280000,
//       'tanggal': '2025-12-20',
//       'keterangan': 'Tagihan Indihome',
//     });

//     print('Data dummy berhasil ditambahkan!');
//   }
// }
