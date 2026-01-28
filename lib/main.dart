import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'entri_tugas.dart';
import 'cetak_tugas.dart';
import 'globals.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initIp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DashboardTugas(),
    );
  }
}

class DashboardTugas extends StatefulWidget {
  const DashboardTugas({super.key});

  @override
  State<DashboardTugas> createState() => _DashboardTugasState();
}

class _DashboardTugasState extends State<DashboardTugas> {
  final String url = urlApi;

  Future<List<dynamic>> getData() async {
    final res = await http.post(Uri.parse(url), body: {"aksi": "tampil"});
    List<dynamic> data = json.decode(res.body);

    data.sort((a, b) {
      DateTime da = DateTime.parse(a["deadline"]);
      DateTime db = DateTime.parse(b["deadline"]);
      return da.compareTo(db);
    });

    return data;
  }

  void hapus(String id) async {
    await http.post(Uri.parse(url), body: {"aksi": "hapus", "id_tugas": id});
    setState(() {});
  }

  Color statusColor(String status) {
    switch (status) {
      case "Selesai":
        return Colors.green;
      case "Sedang Dikerjakan":
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  IconData statusIcon(String status) {
    switch (status) {
      case "Selesai":
        return Icons.check_circle;
      case "Sedang Dikerjakan":
        return Icons.timelapse;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        title: const Text(
          "Manajemen Tugas Mahasiswa",
          style: TextStyle(color: Colors.white),
        ),

        backgroundColor: Colors.indigo.shade700,
        actions: [
          IconButton(
            tooltip: "Cetak Laporan",
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CetakTugas()),
              );
            },
          ),
          IconButton(
            tooltip: "Tambah Tugas",
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EntriTugas()),
              ).then((_) => setState(() {}));
            },
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: getData(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snap.hasData || snap.data!.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada tugas yang ditambahkan",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snap.data!.length,
            itemBuilder: (context, i) {
              final item = snap.data![i];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child:
                            item["gambar"] != null &&
                                    item["gambar"].toString().isNotEmpty
                                ? Image.network(
                                  "http://$ip/manajemen_tugas/cover.php?f=${item["gambar"]}",
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                                : Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.image),
                                ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item["judul_tugas"],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              item["mata_kuliah"],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Deadline: ${item["deadline"]}",
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(
                                  item["status"],
                                ).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    statusIcon(item["status"]),
                                    size: 14,
                                    color: statusColor(item["status"]),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    item["status"],
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor(item["status"]),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            color: Colors.indigo,
                            tooltip: "Edit",
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EntriTugas(data: item),
                                ),
                              ).then((_) => setState(() {}));
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            tooltip: "Hapus",
                            onPressed: () => hapus(item["id_tugas"]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
