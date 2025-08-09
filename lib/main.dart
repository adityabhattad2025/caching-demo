import 'package:flutter/material.dart';

import 'core/di/injection.dart';
import 'presentation/cache_demo_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const CachingDemoApp());
}

class CachingDemoApp extends StatelessWidget {
  const CachingDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caching Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const CacheDemoPage(),
    );
  }
}