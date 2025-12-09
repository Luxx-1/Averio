import 'package:flutter/material.dart';
import 'package:averio_v0/database/db_helper.dart';

class TambahPengeluaranPage extends StatefulWidget {
  const TambahPengeluaranPage({super.key});

  @override
  State<TambahPengeluaranPage> createState() => _TambahPengeluaranPageState();
}

class _TambahPengeluaranPageState extends State<TambahPengeluaranPage> {
  final _formKey = GlobalKey<FormState>();

  String? _kategori;
  final TextEditingController _nominalController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  final List<String> _kategoriList = [
    'Makanan',
    'Transport',
    'Belanja',
    'Hiburan',
    'Lainnya',
  ];

  // ================= SUBMIT =================
  Future<void> _submitPengeluaran() async {
    if (_formKey.currentState == null) return;
    if (!_formKey.currentState!.validate()) return;

    if (_kategori == null || _kategori!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Kategori wajib dipilih")));
      return;
    }

    try {
      final db = await DBHelper.instance.database;

      await db.insert('pengeluaran', {
        'kategori': _kategori!,
        'nominal': double.tryParse(_nominalController.text) ?? 0,
        'tanggal':
            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
        'created_at': DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengeluaran berhasil ditambahkan')),
      );

      _formKey.currentState!.reset();
      setState(() {
        _kategori = null;
        _nominalController.clear();
        _selectedDate = DateTime.now();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan data: $e')));
    }
  }

  // ================= PICK DATE =================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // ================= INPUT DECORATION =================
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Colors.black45),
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
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const SizedBox(height: 20),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Tambahkan Pengeluaran",
                        style: TextStyle(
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
                          value: _kategori,
                          decoration: _inputDecoration("Kategori"),
                          items: _kategoriList
                              .map(
                                (k) =>
                                    DropdownMenuItem(value: k, child: Text(k)),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _kategori = v),
                          validator: (v) =>
                              v == null ? "Kategori wajib dipilih" : null,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // NOMINAL
                      SizedBox(
                        height: 50,
                        child: TextFormField(
                          controller: _nominalController,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration("Nominal"),
                          validator: (v) => v == null || v.isEmpty
                              ? "Nominal wajib diisi"
                              : null,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // TANGGAL
                      SizedBox(
                        height: 50,
                        child: InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(30),
                          child: InputDecorator(
                            decoration: _inputDecoration("Tanggal"),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}',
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
                      const SizedBox(height: 25),

                      // BUTTON TAMBAH
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: _submitPengeluaran,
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
                          child: const Text(
                            "Tambah",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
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
