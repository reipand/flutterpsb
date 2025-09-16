import 'package:flutter/material.dart';
import 'package:apk_psb/data/remote/application_service.dart';
import 'package:dio/dio.dart';
import 'package:apk_psb/pages/home_page.dart';

class WizardFormPage extends StatefulWidget {
  const WizardFormPage({super.key});

  @override
  State<WizardFormPage> createState() => _WizardFormPageState();
}

class _WizardFormPageState extends State<WizardFormPage> {
  int _step = 0;
  final _pageController = PageController();
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  // Siswa
  final _nis = TextEditingController();
  final _namaLengkap = TextEditingController();
  final _email = TextEditingController();
  final _noTelp = TextEditingController();
  String? _jenisKelamin;
  final _asalSekolah = TextEditingController();
  String? _minatJurusan;

  // Orang tua
  final _namaOrangTua = TextEditingController();
  final _orangTuaTelp = TextEditingController();
  final _orangTuaEmail = TextEditingController();

  // Tambahan
  final _agama = TextEditingController();
  final _nik = TextEditingController();
  final _ttl = TextEditingController();
  final _umur = TextEditingController();
  final _nilaiIpa = TextEditingController();
  final _nilaiIps = TextEditingController();
  final _nilaiMatematika = TextEditingController();
  final _nilaiBinggris = TextEditingController();
  final _nilaiBindo = TextEditingController();

  final _opsiJK = const ['Laki-laki', 'Perempuan'];
  final _opsiJurusan = const ['RPL', 'TKJ', 'DKV', 'OTKP', 'Lainnya'];

  final _apiApp = ApplicationService();
  bool _loading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nis.dispose();
    _namaLengkap.dispose();
    _email.dispose();
    _noTelp.dispose();
    _asalSekolah.dispose();
    _namaOrangTua.dispose();
    _orangTuaTelp.dispose();
    _orangTuaEmail.dispose();
    _agama.dispose();
    _nik.dispose();
    _ttl.dispose();
    _umur.dispose();
    _nilaiIpa.dispose();
    _nilaiIps.dispose();
    _nilaiMatematika.dispose();
    _nilaiBinggris.dispose();
    _nilaiBindo.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_jenisKelamin == null || _minatJurusan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi pilihan jenis kelamin & jurusan'),
        ),
      );
      setState(() => _step = 0);
      return;
    }

    final payload = {
      'nis': _nis.text.trim(),
      'nama_lengkap': _namaLengkap.text.trim(),
      'email': _email.text.trim(),
      'notelp': _noTelp.text.trim(),
      'jenis_kelamin': _jenisKelamin!,
      'asal_sekolah': _asalSekolah.text.trim(),
      'minat_jurusan': _minatJurusan!,
      'nama_orang_tua': _namaOrangTua.text.trim(),
      'orang_tua_telp': _orangTuaTelp.text.trim(),
      'orang_tua_email': _orangTuaEmail.text.trim(),
      'agama': _agama.text.trim(),
      'nik': _nik.text.trim(),
      'ttl': _ttl.text.trim(),
      'umur': int.tryParse(_umur.text.trim()) ?? 0,
      'nilai_ipa': double.tryParse(_nilaiIpa.text.trim()) ?? 0,
      'nilai_ips': double.tryParse(_nilaiIps.text.trim()) ?? 0,
      'nilai_matematika': double.tryParse(_nilaiMatematika.text.trim()) ?? 0,
      'nilai_binggris': double.tryParse(_nilaiBinggris.text.trim()) ?? 0,
      'nilai_bindo': double.tryParse(_nilaiBindo.text.trim()) ?? 0,
    };

    setState(() => _loading = true);
    try {
      await _apiApp.submit(payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran berhasil dikirim')),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map && (e.response?.data['message'] != null)
          ? e.response?.data['message'].toString()
          : 'Gagal submit. Cek koneksi / server.';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg!)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      );

  @override
  Widget build(BuildContext context) {
    final steps = ["Siswa", "Orang Tua", "Tambahan", "Review"];

    return Scaffold(
      appBar: AppBar(title: const Text("Pendaftaran")),
      body: Column(
        children: [
          // 🔹 Indikator step di atas
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(steps.length, (i) {
                final active = i == _step;
                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(i,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease);
                  },
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: active ? Colors.blue : Colors.grey,
                        child: Text(
                          "${i + 1}",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        steps[i],
                        style: TextStyle(
                          fontWeight:
                              active ? FontWeight.bold : FontWeight.normal,
                          color: active ? Colors.blue : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const Divider(height: 1),
          // 🔹 Isi form (swipeable)
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (i) => setState(() => _step = i),
              children: [
                _buildFormSiswa(),
                _buildFormOrtu(),
                _buildFormTambahan(),
                _buildReview(),
              ],
            ),
          ),
          // 🔹 Tombol bawah
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_step > 0)
                  OutlinedButton(
                    onPressed: () {
                      _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease);
                    },
                    child: const Text("Kembali"),
                  ),
                FilledButton(
                  onPressed: () {
                    if (_step == 3) {
                      _submit();
                    } else {
                      _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease);
                    }
                  },
                  child: Text(_step == 3 ? "Kirim" : "Lanjut"),
                ),
              ],
            ),
          ),
          if (_loading)
            Container(
              color: Colors.black.withOpacity(0.08),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  // 🔹 Step content widgets
  Widget _buildFormSiswa() => Form(
        key: _formKeys[0],
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(controller: _nis, keyboardType: TextInputType.number, decoration: _dec("NIS"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _namaLengkap, decoration: _dec("Nama Lengkap"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: _dec("Email"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _noTelp, keyboardType: TextInputType.phone, decoration: _dec("No. Telp"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _jenisKelamin,
              items: _opsiJK.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _jenisKelamin = v),
              decoration: _dec("Jenis Kelamin"),
              validator: (v) => v == null ? 'Pilih jenis kelamin' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(controller: _asalSekolah, decoration: _dec("Asal Sekolah"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _minatJurusan,
              items: _opsiJurusan.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _minatJurusan = v),
              decoration: _dec("Minat Jurusan"),
              validator: (v) => v == null ? 'Pilih jurusan' : null,
            ),
          ],
        ),
      );

  Widget _buildFormOrtu() => Form(
        key: _formKeys[1],
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(controller: _namaOrangTua, decoration: _dec("Nama Orang Tua"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _orangTuaTelp, keyboardType: TextInputType.phone, decoration: _dec("Telp Orang Tua"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _orangTuaEmail, keyboardType: TextInputType.emailAddress, decoration: _dec("Email Orang Tua"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
          ],
        ),
      );

  Widget _buildFormTambahan() => Form(
        key: _formKeys[2],
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(controller: _agama, decoration: _dec("Agama"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _nik, keyboardType: TextInputType.number, decoration: _dec("NIK (16 digit)"), validator: (v) => v!.length != 16 ? "Harus 16 digit" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _ttl, decoration: _dec("Tempat & Tanggal Lahir"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _umur, keyboardType: TextInputType.number, decoration: _dec("Umur"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const Divider(),
            TextFormField(controller: _nilaiIpa, keyboardType: TextInputType.number, decoration: _dec("Nilai IPA"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _nilaiIps, keyboardType: TextInputType.number, decoration: _dec("Nilai IPS"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _nilaiMatematika, keyboardType: TextInputType.number, decoration: _dec("Nilai Matematika"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _nilaiBinggris, keyboardType: TextInputType.number, decoration: _dec("Nilai B. Inggris"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
            const SizedBox(height: 10),
            TextFormField(controller: _nilaiBindo, keyboardType: TextInputType.number, decoration: _dec("Nilai B. Indonesia"), validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
          ],
        ),
      );

  Widget _buildReview() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text("NIS: ${_nis.text}"),
          Text("Nama: ${_namaLengkap.text}"),
          Text("Email: ${_email.text}"),
          Text("Telp: ${_noTelp.text}"),
          Text("JK: ${_jenisKelamin ?? '-'}"),
          Text("Asal: ${_asalSekolah.text}"),
          Text("Jurusan: ${_minatJurusan ?? '-'}"),
          const Divider(),
          Text("Ortu: ${_namaOrangTua.text}"),
          Text("Telp Ortu: ${_orangTuaTelp.text}"),
          Text("Email Ortu: ${_orangTuaEmail.text}"),
          const Divider(),
          Text("Agama: ${_agama.text}"),
          Text("NIK: ${_nik.text}"),
          Text("TTL: ${_ttl.text}"),
          Text("Umur: ${_umur.text}"),
          const Divider(),
          Text("IPA: ${_nilaiIpa.text}"),
          Text("IPS: ${_nilaiIps.text}"),
          Text("MTK: ${_nilaiMatematika.text}"),
          Text("B. Inggris: ${_nilaiBinggris.text}"),
          Text("B. Indonesia: ${_nilaiBindo.text}"),
        ],
      );
}
