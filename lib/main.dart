import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:goodhealth/page/login.dart';
import 'package:goodhealth/page/modul_pasien/index.dart' as index_pasien;
import 'package:goodhealth/page/modul_pegawai/index.dart' as index_pegawai;
import 'package:goodhealth/util/session.dart';

void main() {
  // Menjamin Flutter binding siap sebelum memanggil SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  // PERBAIKAN 1: Tambahkan 'const' di sini
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  // PERBAIKAN 2: Tambahkan constructor 'const' dengan Key
  const MyApp({Key? key}) : super(key: key);

  @override
  // PERBAIKAN 3: Ubah tipe return menjadi State<MyApp>
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      // Gunakan 'home' untuk logika pemeriksaan sesi awal
      home: FutureBuilder<SharedPreferences>(
        // Tentukan tipe data Future-nya
        future: _loadSession(),
        builder: (context, snapshot) {
          // 1. Saat Future masih berjalan (loading)
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Tampilkan loading indicator
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          // 2. Jika terjadi error saat mengambil SharedPreferences
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Text('Error memuat sesi: ${snapshot.error}'),
              ),
            );
          }

          // 3. Jika Future selesai dan berhasil mendapat data
          if (snapshot.hasData) {
            // Ambil data SharedPreferences dengan aman
            final SharedPreferences prefs = snapshot.data!;

            // Cek status login
            if (prefs.getBool(IS_LOGIN) ?? false) {
              // Jika login, cek jenisnya
              if (prefs.getString(JENIS_LOGIN) ==
                  jenisLogin.PASIEN.toString()) {
                // Langsung return halaman Pasien (menggunakan alias-mu)
                return index_pasien.IndexPage();
              } else {
                // Langsung return halaman Pegawai (menggunakan alias-mu)
                return index_pegawai.IndexPage();
              }
            } else {
              // Jika tidak login, langsung return halaman Login
              return LoginPage();
            }
          }

          // 4. Fallback (jika status 'none' atau 'done' tapi 'hasData' false)
          // Ini seharusnya tidak terjadi, tapi sebagai pengaman, arahkan ke Login
          return LoginPage();
        },
      ),
    );
  }

  // Tambahkan tipe return <SharedPreferences> agar lebih jelas
  Future<SharedPreferences> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs;
  }
}