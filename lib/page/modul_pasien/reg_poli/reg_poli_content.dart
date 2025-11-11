import 'package:flutter/material.dart';
import 'package:goodhealth/model/reg_poli.dart';
import 'package:goodhealth/page/list_widget/reg_poli.dart';
import 'package:goodhealth/page/modul_pasien/reg_poli/create.dart'
    as RegisPoliCreate;
import 'package:goodhealth/util/util.dart';

class RegisPoliContent extends StatefulWidget {
  static String title = "Registrasi Poli";

  @override
  _RegisPoliContentState createState() => _RegisPoliContentState();
}

class _RegisPoliContentState extends State<RegisPoliContent> {
  late Future<List<RegisPoli>> regisPolis;

  @override
  void initState() {
    super.initState();
    regisPolis = fetchRegisPolis();
  }

  // Fungsi untuk me-refresh data
  void _refreshData() {
    setState(() {
      regisPolis = fetchRegisPolis();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
          onPressed: () async {
            // PERBAIKAN 1: Tambahkan 'if (!mounted) return;' setelah await
            final result = await Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => RegisPoliCreate.CreatePage()));

            // Cek apakah widget masih ada di tree
            if (!mounted) return;

            if (result != null) {
              dialog(context, result);
              _refreshData(); // Panggil fungsi refresh
            }
          },
          backgroundColor: Colors.teal,
          child: Icon(Icons.edit)),
      body: Center(
        child: FutureBuilder<List<RegisPoli>>( // Tambahkan tipe data
            future: regisPolis,
            builder: (context, snapshot) {
              // PERBAIKAN 2: Langsung return widget (lebih rapi)
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              } else if (snapshot.hasError) {
                // Ini yang sedang kamu lihat di layar
                return Text('${snapshot.error}');
              } else if (snapshot.hasData) {
                // Cek jika data kosong
                if (snapshot.data!.isEmpty) {
                  return Text("Belum ada data registrasi.");
                }
                // Jika ada data
                return RegisPoliList(regisPolis: snapshot.data!);
              } else {
                return Text("Tidak ada data.");
              }
            }),
      ),
    );
  }
}