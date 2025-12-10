import 'package:flutter/material.dart';
import 'mahasiswa/login_screen.dart';
import 'mahasiswa/forgot_password.dart';
import 'mahasiswa/supervisor/request_supervisor_screen.dart';
import 'mahasiswa/supervisor/request_supervisor_popup.dart';
import 'mahasiswa/dashboard_screen.dart';
import 'mahasiswa/jadwal/counselling_schedule_screen.dart';
import 'mahasiswa/dokumen/document_screen.dart';
import 'mahasiswa/kanban/kanban_screen.dart';
import 'mahasiswa/akun/profile_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIGMA - Polibatam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 🎨 Warna utama aplikasi
        primaryColor: const Color(0xFF2E3A87),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),

        // 🧩 Font global: Poppins
        fontFamily: 'Poppins',

        // 🔹 Gaya teks global
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontFamily: 'Poppins'),
          bodyMedium: TextStyle(fontFamily: 'Poppins'),
          titleLarge: TextStyle(fontFamily: 'Poppins'),
          titleMedium: TextStyle(fontFamily: 'Poppins'),
        ),

        // ✏️ Gaya Input (TextField)
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),

        // 🔘 Gaya Tombol
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E3A87),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),

      // ⏩ Halaman pertama saat aplikasi dijalankan
      initialRoute: '/',

      // 📄 Daftar semua halaman
      routes: {
        '/': (context) => const LoginPage(),
        '/forgot': (context) => const ForgotPasswordPage(),
        '/supervisor': (context) => const RequestSupervisorPage(),
        // route ini tidak digunakan karena halaman menuntut argumen wajib
        '/supervisor_popup': (context) => const RequestSupervisorPopup(),
        '/dashboard': (context) => const DashboardPage(),
        '/counselling_schedule': (context) => const CounsellingScheduleScreen(),
        '/document_screen': (context) => const DocumentPage(),
        '/kanban_screen': (context) => const KanbanScreen(),
        '/profile_screen': (context) => const ProfileScreen(),
      },
    );
  }
}
