import 'package:flutter/material.dart';
import 'home_page.dart'; // Mengimpor file halaman utama

void main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD Rest API Mahasiswa',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        scaffoldBackgroundColor: const Color(
          0xFFFFF8FA,
        ), // Warna soft pink sesuai "Screenshot 2026-06-05 165848.png"
      ),
      home: const HomePage(), // Mengarah ke kelas di home_page.dart
    );
  }
}
