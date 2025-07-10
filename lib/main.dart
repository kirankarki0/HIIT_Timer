import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Import Hive
import 'features/timer/presentation/setup_screen.dart';

// main is now async
void main() async {
  // Ensure Flutter widgets are initialized before any plugin calls
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Hive for local storage
  await Hive.initFlutter();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HIIT Timer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 209, 75, 98),
        ),
        useMaterial3: true,
      ),
      home: const SetupScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
