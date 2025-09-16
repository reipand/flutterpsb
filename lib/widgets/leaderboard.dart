import 'package:flutter/material.dart';
import 'package:apk_psb/data/remote/application_service.dart';

class LeaderboardWidget extends StatefulWidget {
  const LeaderboardWidget({super.key});

  @override
  State<LeaderboardWidget> createState() => _LeaderboardWidgetState();
}

class _LeaderboardWidgetState extends State<LeaderboardWidget> {
  final _api = ApplicationService();
  List<Map<String, dynamic>> _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await _api.leaderboard();
    if (mounted) {
      setState(() {
        _data = res;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_data.isEmpty) {
      return const Center(child: Text("Belum ada data leaderboard"));
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("🏆 Leaderboard Nilai",
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            ..._data.asMap().entries.map((e) {
              final i = e.key + 1;
              final s = e.value;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: i == 1
                      ? Colors.amber
                      : i == 2
                          ? Colors.grey
                          : i == 3
                              ? Colors.brown
                              : Colors.blue,
                  child: Text("$i"),
                ),
                title: Text(s['nama_lengkap'] ?? '-'),
                trailing: Text("${s['rata_rata']}"),
              );
            })
          ],
        ),
      ),
    );
  }
}
