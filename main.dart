import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const AbsensiApp());
}

class AbsensiApp extends StatelessWidget {
  const AbsensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AbsensiFormPage(),
    );
  }
}

class AbsensiFormPage extends StatefulWidget {
  const AbsensiFormPage({super.key});

  @override
  State<AbsensiFormPage> createState() => _AbsensiFormPageState();
}

class _AbsensiFormPageState extends State<AbsensiFormPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController namaController = TextEditingController();
  final TextEditingController kelasController = TextEditingController();
  final TextEditingController nimController = TextEditingController();
  final TextEditingController deviceController = TextEditingController();

  String? jenisKelamin;

  Future<void> submitAbsensi() async {
    if (!_formKey.currentState!.validate()) return;

    final url = Uri.parse(
        "https://absensi-mobile.primakarauniversity.ac.id/api/absensi");

    final data = {
      "nama": namaController.text,
      "kelas": kelasController.text,
      "nim": nimController.text,
      "jenis_kelamin": jenisKelamin,
      "device": deviceController.text,
    };

    // =============== CETAK CURL KE TERMINAL ===================
    print("============== CURL REQUEST ==============");
    print("""
curl -X POST $url \\
-H "Content-Type: application/json" \\
-d '${jsonEncode(data)}'
""");
    print("==========================================");
    // ==========================================================

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      print("======== API RESPONSE ========");
      print("STATUS CODE : ${response.statusCode}");
      print("RESPONSE BODY : ${response.body}");
      print("================================");

      final json = jsonDecode(response.body);

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(json["status"] == "success" ? "Berhasil" : "Gagal"),
          content: Text(json["message"].toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );
    } catch (e) {
      print("======== ERROR SAAT KIRIM ========");
      print("Error: $e");
      print("==================================");
    }
  }

  InputDecoration fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade200,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color.fromARGB(255, 15, 56, 90)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color.fromARGB(255, 33, 62, 141), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text(
                  "Silahkan lakukan absensi",
                  style: TextStyle(fontSize: 14),
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: namaController,
                  decoration: fieldDecoration("🧑‍🎓 Nama"),
                  validator: (value) =>
                      value!.isEmpty ? "Nama wajib diisi!" : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: kelasController,
                  decoration: fieldDecoration("🏫 Kelas"),
                  validator: (value) =>
                      value!.isEmpty ? "Kelas wajib diisi!" : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: nimController,
                  decoration: fieldDecoration("🆔 NIM"),
                  validator: (value) =>
                      value!.isEmpty ? "NIM wajib diisi!" : null,
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  decoration: fieldDecoration("⚧️ Jenis Kelamin"),
                  value: jenisKelamin,
                  items: const [
                    DropdownMenuItem(
                        value: "Laki-Laki", child: Text("👨 Laki-Laki")),
                    DropdownMenuItem(
                        value: "Perempuan", child: Text("👩 Perempuan")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      jenisKelamin = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? "Pilih jenis kelamin!" : null,
                  icon: const Icon(Icons.arrow_drop_down),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: deviceController,
                  decoration: fieldDecoration("📱 Device"),
                  validator: (value) =>
                      value!.isEmpty ? "Device wajib diisi!" : null,
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitAbsensi,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      "Submit",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
