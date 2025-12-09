class BudgetModel {
  int? id;
  String bulan;
  int tahun;
  double jumlahBudget;
  String createdAt;

  BudgetModel({
    this.id,
    required this.bulan,
    required this.tahun,
    required this.jumlahBudget,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bulan': bulan,
      'tahun': tahun,
      'jumlah_budget': jumlahBudget,
      'created_at': createdAt,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'],
      bulan: map['bulan'],
      tahun: map['tahun'],
      jumlahBudget: map['jumlah_budget'],
      createdAt: map['created_at'],
    );
  }
}
