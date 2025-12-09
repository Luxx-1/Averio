import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';
import 'home_content_page.dart';
import 'daftar_pengeluaran_page.dart';
import 'tambah_pengeluaran_page.dart';
import 'jadwal_pengeluaran_page.dart';
import 'akun_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeContentPage(),
    DaftarPengeluaranPage(),
    TambahPengeluaranPage(),
    JadwalPengeluaranPage(),
    AkunPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavAverio(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
