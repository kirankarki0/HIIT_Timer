import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // For date formatting
import '../application/workout_history_service.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the provider that gives us the list of logs
    final logs = ref.watch(historyLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout History'),
      ),
      body: logs.isEmpty
          ? const Center(
        child: Text(
          'No completed workouts yet.',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final log = logs[index];
          final config = log.config;

          // Format the date nicely
          final formattedDate =
          DateFormat.yMMMd().add_jm().format(log.completedAt);

          return Card(
            margin:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(
                'Workout - $formattedDate',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Work: ${config.workSeconds}s, Rest: ${config
                    .restSeconds}s, Rounds: ${config
                    .totalRounds}, Sets: ${config.totalSets}',
              ),
              isThreeLine: false,
            ),
          );
        },
      ),
    );
  }
}