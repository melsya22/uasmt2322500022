import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:file_picker/file_picker.dart';
import 'globals.dart';

class CetakTugas extends StatefulWidget {
  const CetakTugas({super.key});

  @override
  State<CetakTugas> createState() => _CetakTugasState();
}

class _CetakTugasState extends State<CetakTugas> {
  final String url = urlApi;

  List<dynamic> semuaData = [];
  String filterStatus = "Semua";

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  Future<void> ambilData() async {
    final res = await http.post(Uri.parse(url), body: {"aksi": "tampil"});
    semuaData = json.decode(res.body);
    setState(() {});
  }

  List<dynamic> get dataTampil {
    if (filterStatus == "Semua") return semuaData;
    return semuaData.where((e) => e["status"] == filterStatus).toList();
  }

  
  Future<void> cetakPdf() async {
    final pdf = pw.Document();
    final tgl = DateTime.now().toString().substring(0, 10);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build:
            (context) => [
              pw.Text(
                "LAPORAN TUGAS MAHASISWA",
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text("Status: $filterStatus"),
              pw.Text("Tanggal Cetak: $tgl"),
              pw.SizedBox(height: 16),
              pw.Table.fromTextArray(
                border: pw.TableBorder.all(color: PdfColors.grey),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellStyle: const pw.TextStyle(fontSize: 10),
                headers: const [
                  "No",
                  "Mata Kuliah",
                  "Judul",
                  "Deadline",
                  "Status",
                ],
                data: List.generate(
                  dataTampil.length,
                  (i) => [
                    "${i + 1}",
                    dataTampil[i]["mata_kuliah"],
                    dataTampil[i]["judul_tugas"],
                    dataTampil[i]["deadline"],
                    dataTampil[i]["status"],
                  ],
                ),
              ),
            ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  Future<void> eksporCsv() async {
  final buffer = StringBuffer();
  buffer.writeln("No,Mata Kuliah,Judul,Deadline,Status");

  for (int i = 0; i < dataTampil.length; i++) {
    buffer.writeln(
      "${i + 1},"
      "${dataTampil[i]["mata_kuliah"]},"
      "${dataTampil[i]["judul_tugas"]},"
      "${dataTampil[i]["deadline"]},"
      "${dataTampil[i]["status"]}",
    );
  }

  final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));

  await Printing.sharePdf(
    bytes: bytes,
    filename: "laporan_tugas.csv",
  );
}


  Color warnaStatus(String status) {
    switch (status) {
      case "Selesai":
        return Colors.green;
      case "Sedang Dikerjakan":
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        title: const Text(
          "Laporan Tugas",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: filterStatus,
                        decoration: const InputDecoration(
                          labelText: "Filter Status",
                          prefixIcon: Icon(Icons.filter_alt),
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: "Semua",
                            child: Text("Semua"),
                          ),
                          DropdownMenuItem(
                            value: "Belum Dikerjakan",
                            child: Text("Belum Dikerjakan"),
                          ),
                          DropdownMenuItem(
                            value: "Sedang Dikerjakan",
                            child: Text("Sedang Dikerjakan"),
                          ),
                          DropdownMenuItem(
                            value: "Selesai",
                            child: Text("Selesai"),
                          ),
                        ],
                        onChanged: (v) => setState(() => filterStatus = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("PDF"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: cetakPdf,
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.table_chart),
                      label: const Text("CSV"),
                      onPressed: eksporCsv,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            
            Expanded(
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
                        child: DataTable(
                          headingRowColor: MaterialStateProperty.all(
                            Colors.grey.shade200,
                          ),

                          columnSpacing: 28,
                          columns: const [
                            DataColumn(label: Text("No")),
                            DataColumn(label: Text("Mata Kuliah")),
                            DataColumn(label: Text("Judul")),
                            DataColumn(label: Text("Deadline")),
                            DataColumn(label: Text("Status")),
                          ],
                          rows: List.generate(dataTampil.length, (i) {
                            final d = dataTampil[i];
                            return DataRow(
                              cells: [
                                DataCell(Text("${i + 1}")),
                                DataCell(Text(d["mata_kuliah"])),
                                DataCell(Text(d["judul_tugas"])),
                                DataCell(Text(d["deadline"])),
                                DataCell(
                                  Chip(
                                    label: Text(
                                      d["status"],
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    backgroundColor: warnaStatus(d["status"]),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
