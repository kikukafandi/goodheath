import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
//import 'package:good_health/util/config.dart';
import 'package:http/http.dart' as http;
import 'package:goodhealth/util/session.dart';
import 'pasien.dart';
import 'dokter.dart';

class RegisPoli {
  final String idRegisPoli, tglBooking, poli;
  final Pasien idPasien;
  final Dokter idDokter;

  RegisPoli({
    required this.idRegisPoli,
    required this.idPasien,
    required this.idDokter,
    required this.tglBooking,
    required this.poli,
  });

  factory RegisPoli.fromJson(Map<String, dynamic> json) {
    return RegisPoli(
      // Tambahkan '?? ""' untuk memberi nilai default string kosong jika null
      idRegisPoli: json['id_regis_poli'] ?? '',
      tglBooking: json['tgl_booking'] ?? '',
      poli: json['poli'] ?? '',

      // Untuk object, kita perlu cek null sebelum mem-parsing
      // (Asumsi 'id_pasien' dan 'id_dokter' tidak mungkin null di database)
      // Jika mungkin null, kita perlu penanganan yang lebih kompleks
      idPasien: Pasien.fromJson(json['id_pasien']),
      idDokter: Dokter.fromJson(json['id_dokter']),
    );
  }
}

List<RegisPoli> regisPoliFromJson(jsonData) {
  List<RegisPoli> result = List<RegisPoli>.from(
    jsonData.map((item) => RegisPoli.fromJson(item)),
  );

  return result;
}

// index (GET)
Future<List<RegisPoli>> fetchRegisPolis() async {
  final prefs = await SharedPreferences.getInstance();
  String idPasien = prefs.getString(ID_PASIEN) ?? "";
  //String route = AppConfig.API_ENDPOINT + "reg_poli/index.php?id_pasien=$idPasien";
  final response = await http.get(
    Uri.parse(
      'http://10.0.2.2/goodhealth/reg_poli/index.php?id_pasien=$idPasien',
    ),
  );

  if (response.statusCode == 200) {
    var jsonResp = json.decode(response.body);
    return regisPoliFromJson(jsonResp);
  } else {
    throw Exception('Failed load, status : ${response.statusCode}');
  }
}

// create (POST)
Future regisPoliCreate(RegisPoli regisPoli) async {
  final prefs = await SharedPreferences.getInstance();
  //String route = AppConfig.API_ENDPOINT + "reg_poli/create.php";
  try {
    final response = await http.post(
      Uri.parse('http://10.0.2.2/goodhealth/reg_poli/create.php'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        'id_pasien': prefs.getString(ID_PASIEN),
        'id_dokter': regisPoli.idDokter.idDokter,
        'tgl_booking': regisPoli.tglBooking,
        'poli': regisPoli.poli,
      }),
    );

    return response;
  } catch (e) {
    print("Error : ${e.toString()}");
    return null;
  }
}

// delete (GET)
Future deleteRegisPoli(id) async {
  //String route = AppConfig.API_ENDPOINT + "regis-poli/delete.php?id=$id";
  final response = await http.get(
    Uri.parse('http://10.0.2.2/goodhealth/reg_poli/delete.php?id=$id'),
  );

  if (response.statusCode == 200) {
    var jsonResp = json.decode(response.body);
    return jsonResp['message'];
  } else {
    return response.body.toString();
  }
}
