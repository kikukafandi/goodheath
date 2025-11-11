import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:goodhealth/model/dokter.dart';
import 'package:goodhealth/model/pasien.dart';
import 'package:goodhealth/model/reg_poli.dart';
import 'package:goodhealth/util/util.dart'; // Asumsi 'dialog' ada di sini
import 'package:shared_preferences/shared_preferences.dart';
// PERBAIKAN 1: Tambahkan import ini
import 'package:goodhealth/util/session.dart'; 

import 'dart:developer' as developer;

class CreatePage extends StatefulWidget {
  @override
  _CreatePageState createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  Dokter? _selectedDokter;
  String? _selectedPoli;

  late Future<List<Dokter>> dokters;
  TextEditingController _tglBookCont = new TextEditingController();
  List<String> polis = ["Poli Umum", "Poli Anak", "Poli Gigi", "Poli Syaraf"];

  @override
  void initState() {
    super.initState();
    dokters = fetchDokters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registrasi Baru'),
      ),
      body: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              _dropPoli(),
              SizedBox(height: 20),
              _dropDownDokter(),
              SizedBox(height: 20),
              _textTanggalBook()
            ],
          ),
        ),
      ),
      bottomNavigationBar: ElevatedButton(
        onPressed: saveRegisPoli, // Hapus () agar tidak langsung terpanggil
        child: Text('Simpan'),
      ),
    );
  }

  void saveRegisPoli() async {
    // Lakukan validasi di AWAL
    if (_selectedPoli == null) {
      dialog(context, "Poli belum dipilih");
      return; // Hentikan fungsi
    }
    if (_selectedDokter == null) {
      dialog(context, "Dokter belum dipilih");
      return; // Hentikan fungsi
    }
    if (_tglBookCont.text.isEmpty) {
      dialog(context, "Tanggal booking belum diisi");
      return; // Hentikan fungsi
    }

    // Ambil ID Pasien dari Sesi (SharedPreferences)
    final prefs = await SharedPreferences.getInstance();
    
    // PERBAIKAN 2: Gunakan konstanta ID_PASIEN, bukan string
    final String? idPasien = prefs.getString(ID_PASIEN);

    if (idPasien == null) {
      if (!mounted) return;
      dialog(context, "Error: Sesi pasien tidak ditemukan. Login ulang.");
      return;
    }

    // Buat object 'pasien' minimal
    Pasien pasienData = Pasien(idPasien: idPasien, nama: '', hp: '', email: '');

    RegisPoli regisPoli = new RegisPoli(
        idPasien: pasienData, // Gunakan data pasien dari sesi
        idDokter: _selectedDokter!, // '!' aman karena sudah dicek null
        tglBooking: _tglBookCont.text,
        poli: _selectedPoli!, // '!' aman karena sudah dicek null
        idRegisPoli: '');

    // Kirim ke API
    final response = await regisPoliCreate(regisPoli);

    // Cek 'mounted' (Async Gap)
    if (!mounted) return;

    if (response != null) {
      print(response.body.toString());
      if (response.statusCode == 200) {
        var jsonResp = json.decode(response.body);
        Navigator.pop(context, jsonResp['message']);
      } else {
        // Error 404 akan masuk ke sini
        print(response.statusCode);
        print(response.body.toString());
        // Tampilkan pesan error 404 ke pengguna
        dialog(context, "Error: ${response.statusCode} (URL Not Found)");
      }
    } else {
      dialog(context, "Gagal menghubungi server.");
    }
  }

  Widget _dropDownDokter() {
    return FutureBuilder(
        future: dokters,
        builder: (BuildContext context, AsyncSnapshot<List<Dokter>> snapshot) {
          if (snapshot.hasData) {
            return DropdownButtonFormField<Dokter>( // Tambahkan tipe <Dokter>
              value: _selectedDokter, // Tampilkan nilai yang sudah dipilih
              hint: Text("Pilih Dokter"),
              items: snapshot.data?.map<DropdownMenuItem<Dokter>>((Dokter value) {
                return DropdownMenuItem<Dokter>(
                    value: value, child: Text(value.nama));
              }).toList(),
              onChanged: (Dokter? value) { // Ubah jadi 'Dokter?'
                setState(() {
                  _selectedDokter = value;
                });
              },
            );
          } else if (snapshot.hasError) {
            return Text("${snapshot.error}");
          }
          return CircularProgressIndicator();
        });
  }

  Widget _textTanggalBook() {
    return TextFormField(
      keyboardType: TextInputType.datetime,
      controller: _tglBookCont,
      decoration: const InputDecoration(
        icon: Icon(Icons.date_range),
        hintText: 'Tanggal Booking Registrasi',
      ),
      readOnly: true, // Tambahkan ini agar keyboard tidak muncul
      onTap: () async {
        DateTime now = new DateTime.now();
        final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: now,
            firstDate: now, // Ganti firstDate ke 'now'
            lastDate: DateTime(2101));
        if (picked != null) { // Hapus '&& picked != now'
          setState(() {
            // Format tanggal agar konsisten (YYYY-MM-DD)
            _tglBookCont.text = "${picked.year.toString()}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          });
        }
      },
    );
  }

  Widget _dropPoli() {
    return DropdownButtonFormField<String>( // Tambahkan tipe <String>
      value: _selectedPoli, // Tampilkan nilai yang sudah dipilih
      hint: Text("Pilih Poli"),
      items: polis.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(value: value, child: Text(value));
      }).toList(),
      onChanged: (String? value) { // Ubah jadi 'String?'
        setState(() {
          _selectedPoli = value;
        });
      },
    );
  }
}