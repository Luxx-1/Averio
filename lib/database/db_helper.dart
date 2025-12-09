import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('averio.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    await Directory(dbPath).create(recursive: true);
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3, // UBAH VERSI → agar upgrade berjalan
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // CREATE DATABASE (baru)
  Future _createDB(Database db, int version) async {
    // BUDGET
    await db.execute('''
      CREATE TABLE IF NOT EXISTS budget (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bulan TEXT,
        tahun INTEGER,
        jumlah_budget REAL,
        periode TEXT,
        created_at TEXT
      );
    ''');

    // PENGELUARAN
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori TEXT,
        nominal REAL,
        keterangan TEXT,
        tanggal TEXT,
        created_at TEXT
      );
    ''');

    // JADWAL
    await db.execute('''
      CREATE TABLE IF NOT EXISTS jadwal_pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori TEXT,
        nominal REAL,
        keterangan TEXT,
        tanggal TEXT,
        periode TEXT
      );
    ''');

    // USER TABLE (baru)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        password TEXT,
        email TEXT
      );
    ''');
  }

  // =================================
  // UPGRADE DB
  // =================================
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // versi lama tidak punya tabel user → tambahkan
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT UNIQUE,
          password TEXT,
          email TEXT
        );
      ''');
    }

    // Tambahkan kolom periode jika belum ada
    if (oldVersion < 2) {
      final res = await db.rawQuery("PRAGMA table_info(jadwal_pengeluaran)");
      final exists = res.any((c) => c['name'] == 'periode');

      if (!exists) {
        await db.execute(
          'ALTER TABLE jadwal_pengeluaran ADD COLUMN periode TEXT;',
        );
      }
    }
  }

  // =================================
  // DATA PENGELUARAN
  // =================================
  Future<List<Map<String, dynamic>>> getPengeluaran() async {
    final db = await instance.database;
    return await db.query('pengeluaran', orderBy: 'tanggal DESC');
  }

  // GET JADWAL
  Future<List<Map<String, dynamic>>> getJadwalPengeluaran() async {
    final db = await instance.database;

    final now = DateTime.now();
    final data = await db.query('jadwal_pengeluaran', orderBy: 'id DESC');

    for (var item in data) {
      final tanggalStr = item['tanggal'] as String?;
      if (tanggalStr == null) continue;

      final dibuat = DateTime.tryParse(tanggalStr);
      if (dibuat == null) continue;

      Duration durasi;
      switch (item['periode']) {
        case 'mingguan':
          durasi = Duration(days: 7);
          break;
        case 'bulanan':
          durasi = Duration(days: 30);
          break;
        case 'tahunan':
          durasi = Duration(days: 365);
          break;
        default:
          durasi = Duration(days: 7);
      }

      if (now.isAfter(dibuat.add(durasi))) {
        await db.delete(
          'jadwal_pengeluaran',
          where: "id = ?",
          whereArgs: [item['id']],
        );
        await db.delete('pengeluaran');
      }
    }

    return await db.query('jadwal_pengeluaran', orderBy: 'id DESC');
  }

  // INSERT JADWAL
  Future<void> insertJadwal(Map<String, dynamic> data) async {
    final db = await instance.database;
    await db.delete('jadwal_pengeluaran');
    await db.delete('pengeluaran');
    await db.insert('jadwal_pengeluaran', data);
  }

  // HAPUS JADWAL
  Future<void> deleteJadwalById(int id) async {
    final db = await instance.database;
    await db.delete('jadwal_pengeluaran', where: "id = ?", whereArgs: [id]);
    await db.delete('pengeluaran');
  }

  // Hapus DB
  Future<void> deleteDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'averio.db');
    if (await File(path).exists()) {
      await deleteDatabase(path);
    }
  }

  // =================================
  // USER CRUD
  // =================================

  Future<int> registerUser(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('users', data);
  }

  Future<Map<String, dynamic>?> loginUser(
    String username,
    String password,
  ) async {
    final db = await instance.database;
    final res = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<bool> usernameExists(String username) async {
    final db = await instance.database;
    final res = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return res.isNotEmpty;
  }
}
