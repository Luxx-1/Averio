import 'package:flutter/material.dart';

class BottomNavAverio extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavAverio({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xff3D5AFE), Color(0xff1A237E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home, 0),
          _navItem(Icons.list_alt, 1),
          _navItem(Icons.add_circle, 2),
          _navItem(Icons.calendar_month, 3),
          _navItem(Icons.person, 4),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, int index) {
    return GestureDetector(
      onTap: () => onTap(index),
      child: Icon(
        icon,
        size: index == 2 ? 40 : 28,
        color: currentIndex == index ? Colors.white : Colors.white70,
      ),
    );
  }
}
