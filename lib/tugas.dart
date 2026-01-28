import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'entri_tugas.dart';
import 'cetak_tugas.dart';
import 'globals.dart';

class Tugas extends StatefulWidget {
  const Tugas({super.key});

  @override
  _TugasState createState() => _TugasState();
}

class _TugasState extends State<Tugas> {
  final String url = urlApi;

  Future<List<dynamic>> getData() async {
    final response = await http.post(Uri.parse(url), body: {"aksi": "tampil"});
    return json.decode(response.body);
  }

  void hapus(String id) async {
    await http.post(Uri.parse(url), body: {"aksi": "hapus", "id_tugas": id});
    setState(() {});
  }

  Color rowColor(int index) {
    List<Color> colors = [
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manajemen Tugas Mahasiswa"),
        actions: [
          IconButton(
            icon: Icon(Icons.print),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CetakTugas()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EntriTugas()),
          ).then((_) => setState(() {}));
        },
      ),
      body: FutureBuilder<List<dynamic>>(
        future: getData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Data belum tersedia"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var item = snapshot.data![index];

              return Container(
                color: rowColor(index),
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: Column(
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.white),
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
                            icon: Icon(Icons.delete, color: Colors.white),
                            onPressed: () => hapus(item["id_tugas"]),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      flex: 2,
                      child: Text(
                        item["mata_kuliah"],
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                    Expanded(
                      flex: 3,
                      child: Text(
                        item["judul_tugas"],
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                    Expanded(
                      flex: 2,
                      child: Text(
                        item["deadline"],
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                    Expanded(
                      flex: 2,
                      child: Text(
                        item["status"],
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
