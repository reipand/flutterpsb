import 'package:flutter/material.dart';
import 'package:apk_psb/data/remote/application_service.dart';

class DaftarPendaftarPage extends StatefulWidget {
  const DaftarPendaftarPage({super.key});

  @override
  State<DaftarPendaftarPage> createState() => _DaftarPendaftarPageState();
}

class _DaftarPendaftarPageState extends State<DaftarPendaftarPage> {
  final _api = ApplicationService();
  final _q = TextEditingController();
  List<dynamic> _items = [];
  List<dynamic> _filtered = [];
  bool _loading = true;
  String? _error;

  String? _filterJurusan;
  String? _filterJK;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.list();
      setState(() {
        _items = data;
        _applyFilters();
      });
    } catch (e) {
      setState(() {
        _error = 'Gagal memuat data pendaftar';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    final query = _q.text.trim().toLowerCase();
    setState(() {
      _filtered = _items.where((it) {
        final matchQ = query.isEmpty ||
            (it['nama_lengkap'] ?? '').toString().toLowerCase().contains(query) ||
            (it['nis'] ?? '').toString().toLowerCase().contains(query) ||
            (it['asal_sekolah'] ?? '').toString().toLowerCase().contains(query) ||
            (it['minat_jurusan'] ?? '').toString().toLowerCase().contains(query);

        final matchJur =
            _filterJurusan == null || it['minat_jurusan'] == _filterJurusan;
        final matchJK =
            _filterJK == null || it['jenis_kelamin'] == _filterJK;

        return matchQ && matchJur && matchJK;
      }).toList();
    });
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jurusanSet = {
      for (final it in _items) (it['minat_jurusan'] ?? ''),
    }.where((e) => e.isNotEmpty).toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Pendaftar"),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Column(
                  children: [
                    // 🔍 Toolbar: search + filter
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        children: [
                          TextField(
                            controller: _q,
                            onChanged: (_) => _applyFilters(),
                            decoration: InputDecoration(
                              hintText: 'Cari nama, NIS, asal sekolah…',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              filled: true,
                              suffixIcon: _q.text.isEmpty
                                  ? null
                                  : IconButton(
                                      onPressed: () {
                                        _q.clear();
                                        _applyFilters();
                                      },
                                      icon: const Icon(Icons.close),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _filterJurusan,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Filter Jurusan',
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    filled: true,
                                  ),
                                  items: [
                                    const DropdownMenuItem(
                                        value: null,
                                        child: Text('Semua Jurusan')),
                                    ...jurusanSet.map((j) => DropdownMenuItem(
                                          value: j,
                                          child: Text(j),
                                        )),
                                  ],
                                  onChanged: (v) {
                                    setState(() => _filterJurusan = v);
                                    _applyFilters();
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _filterJK,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Filter JK',
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    filled: true,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                        value: null, child: Text('Semua JK')),
                                    DropdownMenuItem(
                                        value: 'Laki-laki',
                                        child: Text('Laki-laki')),
                                    DropdownMenuItem(
                                        value: 'Perempuan',
                                        child: Text('Perempuan')),
                                  ],
                                  onChanged: (v) {
                                    setState(() => _filterJK = v);
                                    _applyFilters();
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Menampilkan ${_filtered.length} dari ${_items.length} pendaftar',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 0),

                    // 📋 List
                    Expanded(
                      child: _filtered.isEmpty
                          ? _EmptyState(onReset: () {
                              _q.clear();
                              _filterJurusan = null;
                              _filterJK = null;
                              _applyFilters();
                            })
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 16),
                              itemCount: _filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, i) {
                                final it = _filtered[i];
                                return _PendaftarCard(item: it);
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class _PendaftarCard extends StatelessWidget {
  const _PendaftarCard({required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(item['nama_lengkap'] ?? '');
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetail(context, item),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                child: Text(initials,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['nama_lengkap'] ?? '-',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Chip(
                            text: item['minat_jurusan'] ?? '',
                            icon: Icons.school_outlined),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: -6,
                      children: [
                        _Info(
                            icon: Icons.badge_outlined,
                            text: item['nis'] ?? ''),
                        _Info(
                            icon: Icons.transgender_outlined,
                            text: item['jenis_kelamin'] ?? ''),
                        _Info(
                            icon: Icons.location_city_outlined,
                            text: item['asal_sekolah'] ?? ''),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                            child: Text(
                          "${item['email']} • ${item['notelp']}",
                          overflow: TextOverflow.ellipsis,
                        )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.family_restroom_outlined, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                            child: Text(
                          "${item['nama_orang_tua']} • ${item['orang_tua_email']} • ${item['orang_tua_telp']}",
                          overflow: TextOverflow.ellipsis,
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  static void _showDetail(BuildContext context, Map<String, dynamic> it) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.assignment_turned_in_outlined),
                title: Text(it['nama_lengkap'] ?? '',
                    style: Theme.of(context).textTheme.titleLarge),
                subtitle: Text(
                    'NIS ${it['nis']} • ${it['jenis_kelamin']} • ${it['minat_jurusan']}'),
              ),
              const SizedBox(height: 8),
              _DetailRow(
                  icon: Icons.school_outlined,
                  label: 'Asal Sekolah',
                  value: it['asal_sekolah'] ?? ''),
              _DetailRow(
                  icon: Icons.mail_outline,
                  label: 'Email Siswa',
                  value: it['email'] ?? ''),
              _DetailRow(
                  icon: Icons.call_outlined,
                  label: 'Telp Siswa',
                  value: it['notelp'] ?? ''),
              const Divider(height: 24),
              _DetailRow(
                  icon: Icons.person_outline,
                  label: 'Nama Orang Tua',
                  value: it['nama_orang_tua'] ?? ''),
              _DetailRow(
                  icon: Icons.mail_outline,
                  label: 'Email Orang Tua',
                  value: it['orang_tua_email'] ?? ''),
              _DetailRow(
                  icon: Icons.call_outlined,
                  label: 'Telp Orang Tua',
                  value: it['orang_tua_telp'] ?? ''),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () => Navigator.pop(context),
                  label: const Text('Tutup'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Chip(
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      avatar: Icon(icon, size: 16),
      label: Text(text),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(text,
              style: TextStyle(
                  color: cs.onPrimaryContainer, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(value),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReset});
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: cs.outline),
            const SizedBox(height: 12),
            Text('Belum ada data pendaftar',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              'Silakan kembali ke Form Pendaftaran untuk menambahkan data.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset filter'),
            ),
          ],
        ),
      ),
    );
  }
}
