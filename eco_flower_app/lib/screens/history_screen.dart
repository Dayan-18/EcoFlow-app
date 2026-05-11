import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final transactions = appState.transactions.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial del Día'),
      ),
      body: transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('No hay transacciones aún', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: transactions.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final t = transactions[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.ecoGreen.withOpacity(0.1),
                    child: const Icon(Icons.check, color: AppTheme.ecoGreen),
                  ),
                  title: Text(t.client.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '${t.weight.toStringAsFixed(2)} kg de ${t.client.material}\n'
                    '${DateFormat('HH:mm a').format(t.timestamp)}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '+ S/ ${t.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppTheme.ecoGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (t.observations.isNotEmpty)
                        const Icon(Icons.comment, size: 14, color: Colors.grey),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
