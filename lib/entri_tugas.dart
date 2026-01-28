import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'globals.dart';

class EntriTugas extends StatefulWidget {
  final Map? data;
  const EntriTugas({super.key, this.data});

  @override
  State<EntriTugas> createState() => _EntriTugasState();
}

class _EntriTugasState extends State<EntriTugas> {
  final _formKey = GlobalKey<FormState>();

  final mataKuliah = TextEditingController();
  final judul = TextEditingController();
  final deskripsi = TextEditingController();
  final deadline = TextEditingController();

  String status = "Belum Dikerjakan";
  Uint8List? imageBytes;
  String? imageName;
  bool edit = false;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      edit = true;
      mataKuliah.text = widget.data!["mata_kuliah"];
      judul.text = widget.data!["judul_tugas"];
      deskripsi.text = widget.data!["deskripsi"];
      deadline.text = widget.data!["deadline"];
      status = widget.data!["status"];
      imageName = widget.data!["gambar"];
    }
  }

  Future<void> pilihTanggal() async {
    DateTime initialDate = DateTime.now();

    if (deadline.text.isNotEmpty) {
      initialDate = DateTime.tryParse(deadline.text) ?? DateTime.now();
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      deadline.text =
          "${picked.year.toString().padLeft(4, '0')}-"
          "${picked.month.toString().padLeft(2, '0')}-"
          "${picked.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) {
      imageBytes = await img.readAsBytes();
      imageName = img.name;
      setState(() {});
    }
  }

  Future<void> simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final req = http.MultipartRequest("POST", Uri.parse(urlApi));

    req.fields.addAll({
      "aksi": edit ? "ubah" : "simpan",
      "mata_kuliah": mataKuliah.text,
      "judul_tugas": judul.text,
      "deskripsi": deskripsi.text,
      "deadline": deadline.text,
      "status": status,
      "tanggal_input": DateTime.now().toString().substring(0, 10),
    });

    if (edit) {
      req.fields["id_tugas"] = widget.data!["id_tugas"];
    }

    if (imageBytes != null && imageName != null) {
      req.files.add(
        http.MultipartFile.fromBytes(
          "gambar",
          imageBytes!,
          filename: imageName,
        ),
      );
    }

    await req.send();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          edit ? "Ubah Tugas" : "Tambah Tugas",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: GestureDetector(
                  onTap: pickImage,
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.grey[200],
                    backgroundImage:
                        imageBytes != null
                            ? MemoryImage(imageBytes!)
                            : (imageName != null && imageName!.isNotEmpty
                                    ? NetworkImage(
                                      "http://$ip/manajemen_tugas/cover.php?f=$imageName",
                                    )
                                    : null)
                                as ImageProvider?,
                    child:
                        imageBytes == null && imageName == null
                            ? const Icon(
                              Icons.camera_alt,
                              size: 30,
                              color: Colors.grey,
                            )
                            : null,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: mataKuliah,
                decoration: const InputDecoration(
                  labelText: "Mata Kuliah",
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (v) => v!.isEmpty ? "Mata kuliah wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: judul,
                decoration: const InputDecoration(
                  labelText: "Judul Tugas",
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => v!.isEmpty ? "Judul wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: deskripsi,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: deadline,
                readOnly: true,
                onTap: pilihTanggal,
                decoration: const InputDecoration(
                  labelText: "Deadline",
                  prefixIcon: Icon(Icons.calendar_today),
                  hintText: "Pilih tanggal",
                ),
                validator: (v) => v!.isEmpty ? "Deadline wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(
                  labelText: "Status",
                  prefixIcon: Icon(Icons.flag),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "Belum Dikerjakan",
                    child: Text("Belum Dikerjakan"),
                  ),
                  DropdownMenuItem(
                    value: "Sedang Dikerjakan",
                    child: Text("Sedang Dikerjakan"),
                  ),
                  DropdownMenuItem(value: "Selesai", child: Text("Selesai")),
                ],
                onChanged: (v) => setState(() => status = v!),
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    "Simpan Tugas",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: simpan,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
