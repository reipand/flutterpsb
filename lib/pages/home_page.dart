import 'package:apk_psb/data/remote/application_service.dart';
import 'package:apk_psb/widgets/leaderboard.dart';
import 'package:flutter/material.dart';
import 'package:apk_psb/data/remote/auth_service.dart';
import 'package:apk_psb/pages/login_page.dart';
import 'package:apk_psb/pages/profile_page.dart';
import 'package:apk_psb/pages/wizard_form_page.dart';
import 'package:apk_psb/pages/daftar_pendaftar_page.dart';
import 'package:apk_psb/pages/pengumumanPage.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _logout(BuildContext context) {
    AuthService().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aplikasi PSB"),
        actions: [
          IconButton(
            tooltip: "Profil",
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, String?>>(
        future: AuthService().getUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = snapshot.data;
          final name = user?['name'] ?? 'Siswa';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                "Selamat datang, $name 👋",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
              ),
              const SizedBox(height: 20),

              // 🔹 Menu utama
              FutureBuilder<bool>(
                future: ApplicationService().hasApplication(),
                builder: (context, snapshot) {
                  final sudahDaftar = snapshot.data ?? false;

                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      if (!sudahDaftar)
                        _buildMenuCard(
                          context,
                          icon: Icons.assignment,
                          label: "Form Pendaftaran",
                          color: Colors.indigo,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WizardFormPage(),
                            ),
                          ),
                        ),
                      _buildMenuCard(
                        context,
                        icon: Icons.campaign,
                        label: "Pengumuman",
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PengumumanPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              // 🔹 Leaderboard di bawah pengumuman
              const LeaderboardWidget(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 48),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
