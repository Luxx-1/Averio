class PengeluaranModel {
  int? id;
  String kategori;
  double nominal;
  String keterangan;
  String tanggal;
  String createdAt;

  PengeluaranModel({
    this.id,
    required this.kategori,
    required this.nominal,
    required this.keterangan,
    required this.tanggal,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kategori': kategori,
      'nominal': nominal,
      'keterangan': keterangan,
      'tanggal': tanggal,
      'created_at': createdAt,
    };
  }

  factory PengeluaranModel.fromMap(Map<String, dynamic> map) {
    return PengeluaranModel(
      id: map['id'],
      kategori: map['kategori'],
      nominal: map['nominal'],
      keterangan: map['keterangan'],
      tanggal: map['tanggal'],
      createdAt: map['created_at'],
    );
  }
}
