import 'package:flutter/material.dart';
import 'package:averio_v0/database/db_helper.dart';
import 'package:averio_v0/services/session_manager.dart';

class AkunPage extends StatefulWidget {
  const AkunPage({super.key});

  @override
  State<AkunPage> createState() => _AkunPageState();
}

class _AkunPageState extends State<AkunPage> {
  String username = "";
  String email = "-";
  String password = "";

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final savedUsername = await SessionManager.getUsername();
    final savedPassword = await SessionManager.getPassword();

    if (savedUsername == null || savedPassword == null) return;

    // Ambil data lengkap user
    final user = await DBHelper.instance.loginUser(
      savedUsername,
      savedPassword,
    );

    if (user == null) return;

    setState(() {
      username = user["username"] ?? "";
      email = user["email"] ?? "-";
      password = user["password"] ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f5ff),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Avatar
            Center(
              child: Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  gradient: const LinearGradient(
                    colors: [Color(0xff4b6cff), Color(0xff0033cc)],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Card Profile
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 25),
              padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [Color(0xff6c8bff), Color(0xff002db3)],
                ),
              ),
              child: Column(
                children: [
                  Text(
                    username.isEmpty ? "NICKNAME" : username,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  infoItem("EMAIL", email),
                  const SizedBox(height: 8),
                  infoItem("PASSWORD", "*" * password.length),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                await SessionManager.logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, "/login");
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff2e4bff),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text("Logout"),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget infoItem(String title, String value) {
    return Row(
      children: [
        Text("$title : ", style: const TextStyle(color: Colors.white70)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
