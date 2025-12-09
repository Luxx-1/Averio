class JadwalPengeluaranModel {
  int? id;
  String kategori;
  String keterangan; // nama jadwal
  String tanggal;

  JadwalPengeluaranModel({
    this.id,
    required this.kategori,
    required this.keterangan,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kategori': kategori,
      'keterangan': keterangan,
      'tanggal': tanggal,
      'nominal': 0, // default, tidak digunakan
    };
  }

  factory JadwalPengeluaranModel.fromMap(Map<String, dynamic> map) {
    return JadwalPengeluaranModel(
      id: map['id'],
      kategori: map['kategori'],
      keterangan: map['keterangan'],
      tanggal: map['tanggal'],
    );
  }
}
