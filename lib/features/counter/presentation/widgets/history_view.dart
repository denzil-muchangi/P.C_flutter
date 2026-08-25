import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/counter_provider.dart';
import 'glass_panel.dart';

/// A view displaying a chronological log of counter activities.
/// 
/// Shows increments, decrements, and resets for each counter, 
/// utilizing the [historyProvider] for data. Entries are displayed 
/// inside [GlassPanel] widgets to match the spatial theme.
class HistoryView extends ConsumerWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);
    final countersAsync = ref.watch(counterProvider);
    final theme = Theme.of(context);

    return historyAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return const Center(
            child: Text('No activity yet', style: TextStyle(color: Colors.white54)),
          );
        }

        final counters = countersAsync.value ?? [];
        final reversedLogs = logs.reversed.toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reversedLogs.length,
          itemBuilder: (context, index) {
            final log = reversedLogs[index];
            final counter = counters.firstWhere(
              (c) => c.id == log.counterId,
              orElse: () => counters.first, // Fallback if counter was deleted
            );
            final time = DateFormat.jm().format(log.timestamp);
            final diff = log.newValue - log.oldValue;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassPanel(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    // Color indicator for the specific counter
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(counter.colorHex),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            counter.name,
                            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                          ),
                          Text(
                            log.newValue == 0 ? 'Reset' : 'Operation Applied',
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          log.newValue == 0 ? '0' : (diff >= 0 ? '+${diff.abs()}' : '-${diff.abs()}'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: log.newValue == 0 ? Colors.redAccent : (diff >= 0 ? Colors.greenAccent : Colors.orangeAccent),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          time,
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white38),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}
