import 'package:flutter/material.dart';
import 'package:apk_psb/core/api_client.dart';
import 'package:apk_psb/pages/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient().attachAuth(); // siapkan interceptor token (jika ada)
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PSB',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
