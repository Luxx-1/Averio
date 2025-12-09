import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class TambahJadwalPengeluaranPage extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? data;

  const TambahJadwalPengeluaranPage({
    super.key,
    this.isEdit = false,
    this.data,
  });

  @override
  State<TambahJadwalPengeluaranPage> createState() =>
      _TambahJadwalPengeluaranPageState();
}

class _TambahJadwalPengeluaranPageState
    extends State<TambahJadwalPengeluaranPage> {
  final Map<String, String> kategoriMap = {
    "Mingguan": "mingguan",
    "Bulanan": "bulanan",
    "Tahunan": "tahunan",
  };

  String? selectedKategori;

  final TextEditingController nominalController = TextEditingController();
  final TextEditingController tanggalController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.data != null) {
      final d = widget.data!;
      nominalController.text = d['nominal'].toString();
      tanggalController.text = d['tanggal'];
      keteranganController.text = d['keterangan'] ?? "";

      selectedKategori = kategoriMap.keys.firstWhere(
        (key) => kategoriMap[key] == d['kategori'],
        orElse: () => "Mingguan",
      );
    } else {
      selectedKategori = "Mingguan";
    }
  }

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: widget.isEdit && widget.data != null
          ? DateTime.parse(widget.data!['tanggal'])
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (hasil != null) {
      setState(() {
        tanggalController.text =
            "${hasil.year}-${hasil.month.toString().padLeft(2, '0')}-${hasil.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> simpanData() async {
    if (nominalController.text.isEmpty ||
        tanggalController.text.isEmpty ||
        selectedKategori == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Isi semua field wajib!")));
      return;
    }

    final nominal = int.tryParse(nominalController.text);
    if (nominal == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Nominal tidak valid")));
      return;
    }

    final db = await DBHelper.instance.database;

    final payload = {
      'kategori': kategoriMap[selectedKategori],
      'nominal': nominal,
      'tanggal': tanggalController.text,
      'keterangan': keteranganController.text,
      'periode': kategoriMap[selectedKategori],
    };

    if (widget.isEdit) {
      await db.update(
        'jadwal_pengeluaran',
        payload,
        where: 'id = ?',
        whereArgs: [widget.data!['id']],
      );
    } else {
      await db.insert('jadwal_pengeluaran', payload);
    }

    Navigator.pop(context, true);
  }

  InputDecoration _inputDecoration(String placeholder) {
    return InputDecoration(
      hintText: placeholder, // placeholder hilang saat field ada isi
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Colors.black54),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f5ff),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: ListView(
            children: [
              const SizedBox(height: 20),

              // CARD GRADIENT
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xff6a85ff), Color(0xff0039e7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isEdit
                          ? "Edit Jadwal Pengeluaran"
                          : "Tambah Jadwal Pengeluaran",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // KATEGORI
                    SizedBox(
                      height: 50,
                      child: DropdownButtonFormField<String>(
                        value: selectedKategori,
                        decoration: _inputDecoration("Pilih Kategori"),
                        items: kategoriMap.keys
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => selectedKategori = v),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // NOMINAL
                    SizedBox(
                      height: 50,
                      child: TextFormField(
                        controller: nominalController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration("Nominal"),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // TANGGAL
                    SizedBox(
                      height: 50,
                      child: InkWell(
                        onTap: pilihTanggal,
                        borderRadius: BorderRadius.circular(30),
                        child: InputDecorator(
                          decoration: _inputDecoration("Pilih Tanggal"),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                tanggalController.text.isEmpty
                                    ? ""
                                    : tanggalController.text,
                                style: const TextStyle(color: Colors.black87),
                              ),
                              const Icon(
                                Icons.calendar_month,
                                color: Colors.black54,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // KETERANGAN
                    SizedBox(
                      height: 50,
                      child: TextFormField(
                        controller: keteranganController,
                        decoration: _inputDecoration("Keterangan (opsional)"),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // BUTTON SIMPAN
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: simpanData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xff0039e7),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          widget.isEdit ? "Simpan Perubahan" : "Simpan",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
