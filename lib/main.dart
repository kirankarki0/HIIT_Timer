import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiit_timer/features/timer/presentation/setup_screen.dart';
import 'features/timer/presentation/timer_screen.dart';

void main() {
  // Wrap the entire app in a ProviderScope to make providers available.
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HIIT Timer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SetupScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}