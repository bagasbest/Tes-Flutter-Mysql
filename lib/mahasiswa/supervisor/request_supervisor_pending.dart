import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class PendingSupervisorPage extends StatelessWidget {
  final String selectedSupervisor;
  final String thesisTitle;

  const PendingSupervisorPage({
    super.key,
    required this.selectedSupervisor,
    required this.thesisTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg_polibatam.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Overlay warna #6ECFF6 dengan opacity 50%
          Container(color: const Color.fromARGB(45, 110, 208, 246)),

          // Konten utama
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),

                  // Logo Polibatam + Judul
                  Center(
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/logo_polibatam.png',
                          width: 120,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'SIGMA',
                          style: TextStyle(
                            color: const Color(0xFF2E3A87),
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Sistem Informasi Guidance\nfor Mahasiswa Akhir',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),

                  // Container utama (card)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.hourglass_empty,
                          size: 48,
                          color: Color(0xFF2E3A87),
                        ),
                        const SizedBox(height: 10),

                        const Text(
                          'Menunggu Persetujuan',
                          style: TextStyle(
                            color: Color(0xFF2E3A87),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),

                        const Text(
                          'Jika disetujui anda akan dialihkan ke Dashboard, '
                          'jika ditolak atau 7 hari tanpa respon, '
                          'silahkan ajukan kembali.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Placeholder dosen pembimbing
                        const Text(
                          'Dosen Pembimbing yang Dipilih:',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),

                        TextField(
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: selectedSupervisor,
                            hintStyle: const TextStyle(color: Colors.black),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Tombol logout
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Konfirmasi'),
                                  content: const Text(
                                    'Kirim pengajuan dan logout sekarang?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: const Text('Batal'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Ya'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirmed != true) return;

                              final user = ApiService.currentUser;
                              if (user == null || user['id'] == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'User tidak ditemukan. Silakan login ulang.',
                                    ),
                                  ),
                                );
                                return;
                              }

                              final res = await ApiService.insertStudent(
                                userId: (user['id'] as num).toInt(),
                                thesis: thesisTitle,
                                approved: true,
                              );

                              if (res['success'] == true) {
                                ApiService.logout();
                                // kembali ke halaman login
                                // hapus semua route
                                // ignore: use_build_context_synchronously
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/',
                                  (route) => false,
                                );
                              } else {
                                // ignore: use_build_context_synchronously
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      (res['message'] ?? 'Gagal menyimpan')
                                          .toString(),
                                    ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E3A87),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Logout & Kirim',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
