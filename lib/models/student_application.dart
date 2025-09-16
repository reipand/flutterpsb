import 'dart:convert';

class StudentApplication {
  final String nis;
  final String namaLengkap;
  final String email;
  final String noTelp;
  final String jenisKelamin;
  final String asalSekolah;
  final String minatJurusan;

  final String namaOrangTua;
  final String orangTuaTelp;
  final String orangTuaEmail;

  // 🔹 tambahan field baru
  final String agama;
  final String nik;
  final String ttl;
  final int umur;

  final double nilaiIpa;
  final double nilaiIps;
  final double nilaiMatematika;
  final double nilaiBinggris;
  final double nilaiBindo;

  final String? statusPengumuman;

  StudentApplication({
    required this.nis,
    required this.namaLengkap,
    required this.email,
    required this.noTelp,
    required this.jenisKelamin,
    required this.asalSekolah,
    required this.minatJurusan,
    required this.namaOrangTua,
    required this.orangTuaTelp,
    required this.orangTuaEmail,
    required this.agama,
    required this.nik,
    required this.ttl,
    required this.umur,
    required this.nilaiIpa,
    required this.nilaiIps,
    required this.nilaiMatematika,
    required this.nilaiBinggris,
    required this.nilaiBindo,
    this.statusPengumuman,
  });

  factory StudentApplication.fromMap(Map<String, dynamic> map) {
    return StudentApplication(
      nis: map['nis'] ?? '',
      namaLengkap: map['nama_lengkap'] ?? '',
      email: map['email'] ?? '',
      noTelp: map['notelp'] ?? '',
      jenisKelamin: map['jenis_kelamin'] ?? '',
      asalSekolah: map['asal_sekolah'] ?? '',
      minatJurusan: map['minat_jurusan'] ?? '',
      namaOrangTua: map['nama_orang_tua'] ?? '',
      orangTuaTelp: map['orang_tua_telp'] ?? '',
      orangTuaEmail: map['orang_tua_email'] ?? '',
      agama: map['agama'] ?? '',
      nik: map['nik'] ?? '',
      ttl: map['ttl'] ?? '',
      umur: (map['umur'] ?? 0) as int,
      nilaiIpa: (map['nilai_ipa'] ?? 0).toDouble(),
      nilaiIps: (map['nilai_ips'] ?? 0).toDouble(),
      nilaiMatematika: (map['nilai_matematika'] ?? 0).toDouble(),
      nilaiBinggris: (map['nilai_binggris'] ?? 0).toDouble(),
      nilaiBindo: (map['nilai_bindo'] ?? 0).toDouble(),
      statusPengumuman: map['status_pengumuman'],
    );
  }

  Map<String, dynamic> toMap() => {
        'nis': nis,
        'nama_lengkap': namaLengkap,
        'email': email,
        'notelp': noTelp,
        'jenis_kelamin': jenisKelamin,
        'asal_sekolah': asalSekolah,
        'minat_jurusan': minatJurusan,
        'nama_orang_tua': namaOrangTua,
        'orang_tua_telp': orangTuaTelp,
        'orang_tua_email': orangTuaEmail,
        'agama': agama,
        'nik': nik,
        'ttl': ttl,
        'umur': umur,
        'nilai_ipa': nilaiIpa,
        'nilai_ips': nilaiIps,
        'nilai_matematika': nilaiMatematika,
        'nilai_binggris': nilaiBinggris,
        'nilai_bindo': nilaiBindo,
        if (statusPengumuman != null) 'status_pengumuman': statusPengumuman,
      };

  String toJson() => jsonEncode(toMap());
}
