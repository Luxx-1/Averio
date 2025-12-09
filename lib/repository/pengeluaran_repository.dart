import 'package:averio_v0/database/db_helper.dart';
import 'package:averio_v0/models/pengeluaran_model.dart';

class PengeluaranRepository {
  final db = DBHelper.instance;

  // ============================================
  // INSERT
  // ============================================
  Future<int> insertPengeluaran(PengeluaranModel model) async {
    final database = await db.database;
    return await database.insert('pengeluaran', model.toMap());
  }

  // ============================================
  // GET ALL
  // ============================================
  Future<List<PengeluaranModel>> getAllPengeluaran() async {
    final database = await db.database;
    final result = await database.query('pengeluaran', orderBy: 'id DESC');

    return result.map((e) => PengeluaranModel.fromMap(e)).toList();
  }

  // ============================================
  // GET TOTAL (FIXED agar aman untuk `null`)
  // ============================================
  Future<double> getTotalPengeluaran() async {
    final database = await db.database;
    final result = await database.rawQuery(
      'SELECT SUM(nominal) AS total FROM pengeluaran',
    );

    if (result.first['total'] == null) return 0;

    // SQLite bisa return int, double, atau String
    final value = result.first['total'];

    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0;

    return 0;
  }

  // ============================================
  // GET by ID (optional tetapi penting untuk edit)
  // ============================================
  Future<PengeluaranModel?> getById(int id) async {
    final database = await db.database;

    final result = await database.query(
      'pengeluaran',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return null;
    return PengeluaranModel.fromMap(result.first);
  }

  // ============================================
  // UPDATE (kalau nanti kamu perlu edit)
  // ============================================
  Future<int> updatePengeluaran(PengeluaranModel model) async {
    final database = await db.database;

    return await database.update(
      'pengeluaran',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
  }

  // ============================================
  // DELETE
  // ============================================
  Future<int> deletePengeluaran(int id) async {
    final database = await db.database;

    return await database.delete(
      'pengeluaran',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
