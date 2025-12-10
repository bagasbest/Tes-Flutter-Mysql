import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'request_supervisor_pending.dart';

class RequestSupervisorPage extends StatefulWidget {
  const RequestSupervisorPage({super.key});

  @override
  State<RequestSupervisorPage> createState() => _RequestSupervisorPageState();
}

class _RequestSupervisorPageState extends State<RequestSupervisorPage> {
  final TextEditingController searchController = TextEditingController();

  String? selectedMajor;
  String? selectedProgram;
  String? selectedExpertise;

  List<Map<String, dynamic>> supervisors = [];
  List<Map<String, dynamic>> allSupervisors = [];
  List<String> majorOptions = [];
  List<String> programOptions = [];
  List<String> expertiseOptions = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ApiService.fetchSupervisors();

    if (!mounted) return;
    if (result['success'] == true && result['data'] is List) {
      final List<Map<String, dynamic>> raw = List<Map<String, dynamic>>.from(
        result['data'] as List,
      );

      final Set<String> majors = {};
      final Set<String> programs = {};
      final Set<String> expertises = {};
      for (final m in raw) {
        final mj = (m['jurusan'] ?? '').toString();
        final sp = (m['prodi'] ?? '').toString();
        final ex = (m['expertise'] ?? '').toString();
        if (mj.isNotEmpty) majors.add(mj);
        if (sp.isNotEmpty) programs.add(sp);
        if (ex.isNotEmpty) expertises.add(ex);
      }

      setState(() {
        allSupervisors = raw;
        majorOptions = majors.toList()..sort();
        programOptions = programs.toList()..sort();
        expertiseOptions = expertises.toList()..sort();
        _isLoading = false;
      });
      _applyFilters();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = (result['message'] ?? 'Gagal memuat data').toString();
      });
    }
  }

  void _applyFilters() {
    final String q = searchController.text.trim().toLowerCase();
    List<Map<String, dynamic>> filtered = List.from(allSupervisors);

    if (q.isNotEmpty) {
      filtered = filtered.where((m) {
        final name = (m['name'] ?? '').toString().toLowerCase();
        final nik = (m['nik'] ?? '').toString().toLowerCase();
        return name.contains(q) || nik.contains(q);
      }).toList();
    }

    if (selectedMajor != null && selectedMajor!.isNotEmpty) {
      filtered = filtered
          .where((m) => (m['jurusan'] ?? '') == selectedMajor)
          .toList();
    }
    if (selectedProgram != null && selectedProgram!.isNotEmpty) {
      filtered = filtered
          .where((m) => (m['prodi'] ?? '') == selectedProgram)
          .toList();
    }
    if (selectedExpertise != null && selectedExpertise!.isNotEmpty) {
      filtered = filtered
          .where((m) => (m['expertise'] ?? '') == selectedExpertise)
          .toList();
    }

    setState(() {
      supervisors = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul halaman
              const Text(
                'Pemilihan Dosen Pembimbing',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF2E3A87),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 6),

              // Garis panjang di bawah judul
              Container(
                height: 2,
                width: double.infinity,
                color: const Color(0xFF2E3A87),
              ),
              const SizedBox(height: 16),

              // Search bar
              TextField(
                controller: searchController,
                onChanged: (value) {
                  _applyFilters();
                },
                decoration: InputDecoration(
                  hintText: 'Cari berdasarkan Nama atau NIK',
                  prefixIcon: const Icon(Icons.search),
                  fillColor: Colors.white,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Dropdown filters
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDropdown(
                    hint: 'Major',
                    value: selectedMajor,
                    items: majorOptions,
                    onChanged: (val) {
                      setState(() => selectedMajor = val);
                      _applyFilters();
                    },
                  ),
                  _buildDropdown(
                    hint: 'Study Program',
                    value: selectedProgram,
                    items: programOptions,
                    onChanged: (val) {
                      setState(() => selectedProgram = val);
                      _applyFilters();
                    },
                  ),
                  _buildDropdown(
                    hint: 'Expertise',
                    value: selectedExpertise,
                    items: expertiseOptions,
                    onChanged: (val) {
                      setState(() => selectedExpertise = val);
                      _applyFilters();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_errorMessage != null)
                Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              else ...[
                if (supervisors.isEmpty)
                  const Center(child: Text('Data tidak ditemukan'))
                else
                  Column(
                    children: supervisors
                        .map((sup) => _buildSupervisorCard(sup))
                        .toList(),
                  ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        selectedMajor = null;
                        selectedProgram = null;
                        selectedExpertise = null;
                        searchController.clear();
                      });
                      _applyFilters();
                    },
                    child: const Text('Reset filter'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Dropdown Widget
  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      width: 120,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: items
              .map(
                (e) => DropdownMenuItem<String>(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // Widget card dosen
  Widget _buildSupervisorCard(Map<String, dynamic> sup) {
    final String name = (sup['name'] ?? '-').toString();
    final String nik = (sup['nik'] ?? '-').toString();
    final String jurusan = (sup['jurusan'] ?? '-').toString();
    final String prodi = (sup['prodi'] ?? '-').toString();
    final String expertise = (sup['expertise'] ?? '-').toString();
    final int students = (sup['students'] is int)
        ? sup['students'] as int
        : int.tryParse('${sup['students'] ?? 0}') ?? 0;
    final int max = (sup['max'] is int)
        ? sup['max'] as int
        : int.tryParse('${sup['max'] ?? 0}') ?? 0;
    final String imagePath = (sup['image'] ?? 'assets/images/profile.png')
        .toString();

    bool isFull = students >= max && max > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2E3A87), // warna card utama
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isFull ? Colors.black.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto profil bulat
            CircleAvatar(
              radius: 34,
              backgroundImage: AssetImage(imagePath),
              backgroundColor: Colors.white,
            ),
            const SizedBox(width: 16),

            // Informasi utama di kiri
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    jurusan,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    expertise,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "$students/$max mahasiswa",
                    style: TextStyle(
                      color: isFull
                          ? Colors.redAccent
                          : const Color.fromARGB(255, 110, 246, 144),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Kolom kanan: NIK, Prodi, dan tombol
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    nik,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prodi,
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: isFull
                        ? null
                        : () => _showConfirmationPopup(context, sup),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6ECFF6),
                      disabledBackgroundColor: Colors.grey.shade500,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(65, 32),
                    ),
                    child: const Text(
                      "Pilih",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmationPopup(BuildContext context, Map<String, dynamic> sup) {
    final TextEditingController titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF6ECFF6), // Warna biru muda
              borderRadius: BorderRadius.circular(12),
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.person, size: 60, color: Colors.black),
                      Positioned(
                        bottom: 8,
                        right: 0,
                        child: Icon(
                          Icons.check_circle,
                          size: 22,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Konfirmasi Pilihan',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Apakah Anda yakin dengan pilihan dosen pembimbing anda? '
                    'Masukkan judul Tugas Akhir anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  // 🔹 Input Judul Tugas Akhir
                  TextFormField(
                    controller: titleController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Judul Tugas Akhir wajib diisi';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'Input judul Tugas Akhir',
                      fillColor: Colors.white,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 25,
                  ), // 🔼 Jarak lebih tinggi sebelum tombol
                  // 🔹 Tombol Aksi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Tombol Kembali
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context); // Tutup pop-up
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ), // 🔼 Tinggi tombol
                          ),
                          child: const Text(
                            'Kembali',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Tombol Konfirmasi
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.pop(context); // Tutup pop-up
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PendingSupervisorPage(
                                    selectedSupervisor: (sup['name'] ?? '-')
                                        .toString(),
                                    thesisTitle: titleController.text.trim(),
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E3A87),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ), // 🔼 Tinggi tombol
                          ),
                          child: const Text(
                            'Konfirmasi',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
