import 'package:flutter/services.dart';

late String ip;

Future<void> initIp() async {
  ip = (await rootBundle.loadString("assets/ip.txt")).trim();
}

String get urlApi => "http://$ip/manajemen_tugas/tugas.php";
String get urlCover => "http://$ip/manajemen_tugas/cover.php?f=";
