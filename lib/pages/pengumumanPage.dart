import 'package:flutter/material.dart';
import 'package:apk_psb/data/remote/application_service.dart';
import 'package:dio/dio.dart';

class PengumumanPage extends StatefulWidget {
  const PengumumanPage({super.key});

  @override
  State<PengumumanPage> createState() => _PengumumanPageState();
}

class _PengumumanPageState extends State<PengumumanPage> {
  final _api = ApplicationService();
  Map<String, dynamic>? _pengumuman;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPengumuman();
  }

  Future<void> _loadPengumuman() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.myPengumuman();
      setState(() => _pengumuman = data);
    } on DioException catch (e) {
      setState(() {
        _error = e.response?.data['message'] ?? 'Gagal memuat pengumuman';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pengumuman Kelulusan")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _pengumuman == null
                  ? const Center(child: Text("Kamu belum melakukan pendaftaran."))
                  : Padding(
                      padding: const EdgeInsets.all(20),
                      child: Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _pengumuman!['nama_lengkap'] ?? '-',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text("NIS: ${_pengumuman!['nis']}"),
                              const SizedBox(height: 20),
                              _buildStatus(_pengumuman!['status_pengumuman']),
                              const SizedBox(height: 20),
                              FilledButton.icon(
                                onPressed: _loadPengumuman,
                                icon: const Icon(Icons.refresh),
                                label: const Text("Refresh"),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
    );
  }

  Widget _buildStatus(String? status) {
    Color color;
    String text;

    switch (status) {
      case 'lulus':
        color = Colors.green;
        text = "Selamat, Anda dinyatakan LULUS!";
        break;
      case 'tidak_lulus':
        color = Colors.red;
        text = "Mohon maaf, Anda dinyatakan TIDAK LULUS.";
        break;
      default:
        color = Colors.orange;
        text = "Status masih pending. Tunggu pengumuman resmi.";
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.announcement, color: color),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
