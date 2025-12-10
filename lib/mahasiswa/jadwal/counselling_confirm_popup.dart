import 'package:flutter/material.dart';

class CounsellingConfirmPopup extends StatefulWidget {
  const CounsellingConfirmPopup({super.key});

  @override
  State<CounsellingConfirmPopup> createState() =>
      _CounsellingConfirmPopupState();
}

class _CounsellingConfirmPopupState extends State<CounsellingConfirmPopup> {
  String? _status; // "hadir" atau "tidak_hadir"
  final TextEditingController _reasonController = TextEditingController();

  void _confirmSelection() {
    if (_status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan pilih status kehadiran terlebih dahulu."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_status == "tidak_hadir" && _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Harap isi alasan ketidakhadiran."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _status == "hadir"
              ? "Kehadiran dikonfirmasi ✅"
              : "Ketidakhadiran dikonfirmasi ❌ (Alasan: ${_reasonController.text})",
        ),
        backgroundColor: const Color(0xff2E3A87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth < 600 ? 24 : 100,
      ),
      child: Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xff64C9EE),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: Colors.black,
                size: 60,
              ),
              const SizedBox(height: 12),
              const Text(
                "Konfirmasi Kehadiran",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Silakan pilih status kehadiran bimbingan Anda.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black87, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Pilihan hadir / tidak hadir
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ChoiceChip(
                    label: const Text("✅ Hadir"),
                    selected: _status == "hadir",
                    onSelected: (selected) {
                      setState(() => _status = "hadir");
                    },
                    selectedColor: Colors.green.shade300,
                  ),
                  ChoiceChip(
                    label: const Text("❌ Tidak Hadir"),
                    selected: _status == "tidak_hadir",
                    onSelected: (selected) {
                      setState(() => _status = "tidak_hadir");
                    },
                    selectedColor: Colors.red.shade300,
                  ),
                ],
              ),

              // TextField alasan hanya muncul kalau pilih "Tidak Hadir"
              if (_status == "tidak_hadir") ...[
                const SizedBox(height: 25),
                TextField(
                  controller: _reasonController,
                  decoration: InputDecoration(
                    labelText: "Alasan ketidakhadiran",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  maxLines: 2,
                ),
              ],

              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.7),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Kembali",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _confirmSelection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff2E3A87),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Konfirmasi",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
