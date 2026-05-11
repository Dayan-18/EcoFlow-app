import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class WeighingScreen extends StatefulWidget {
  const WeighingScreen({super.key});

  @override
  State<WeighingScreen> createState() => _WeighingScreenState();
}

class _WeighingScreenState extends State<WeighingScreen> {
  final List<FlSpot> _weightSpots = [];
  double _timeX = 0;
  final TextEditingController _obsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    appState.bluetoothService.startWeighing();
    
    // Fill initial spots
    for(int i=0; i<20; i++) {
      _weightSpots.add(FlSpot(_timeX, 0));
      _timeX++;
    }
  }

  @override
  void dispose() {
    _obsController.dispose();
    super.dispose();
  }

  void _completeTransaction(BuildContext context, double finalWeight) async {
    final appState = Provider.of<AppState>(context, listen: false);
    appState.bluetoothService.stopWeighing();
    
    await appState.confirmTransaction(finalWeight, _obsController.text);
    
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pago confirmado y registrado exitosamente')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final client = appState.activeClient;

    if (client == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No hay cliente seleccionado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesaje Inteligente'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            appState.bluetoothService.stopWeighing();
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Client Info Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppTheme.corporateBlue.withOpacity(0.1),
                      child: const Icon(Icons.person, color: AppTheme.corporateBlue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(client.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('Material: ${client.material}', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.ecoGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'S/ ${client.pricePerKg.toStringAsFixed(2)} /kg',
                        style: const TextStyle(color: AppTheme.ecoGreen, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Big Weight Display & Sparkline
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.ecoGreen.withOpacity(0.3), width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: StreamBuilder<double>(
                stream: appState.bluetoothService.weightStream,
                initialData: 0.0,
                builder: (context, snapshot) {
                  double currentWeight = snapshot.data ?? 0.0;
                  
                  // Update sparkline data
                  _weightSpots.add(FlSpot(_timeX, currentWeight));
                  _timeX++;
                  if (_weightSpots.length > 20) {
                    _weightSpots.removeAt(0);
                  }

                  double totalToPay = currentWeight * client.pricePerKg;

                  return Column(
                    children: [
                      const Text('PESO ACTUAL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            currentWeight.toStringAsFixed(2),
                            style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'KG',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Sparkline using fl_chart
                      SizedBox(
                        height: 60,
                        width: double.infinity,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            minY: 0,
                            maxY: 30, // Just an arbitrary max for visual scale
                            lineBarsData: [
                              LineChartBarData(
                                spots: _weightSpots,
                                isCurved: true,
                                color: AppTheme.corporateBlue,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppTheme.corporateBlue.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 48),
                      const Text('MONTO A PAGAR', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(
                        'S/ ${totalToPay.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.ecoGreen),
                      ),
                    ],
                  );
                },
              ),
            ),
            
            const SizedBox(height: 24),
            
            TextField(
              controller: _obsController,
              decoration: InputDecoration(
                labelText: 'Observaciones (Opcional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.note_alt_outlined),
              ),
              maxLines: 2,
            ),
            
            const SizedBox(height: 24),
            
            StreamBuilder<double>(
              stream: appState.bluetoothService.weightStream,
              initialData: 0.0,
              builder: (context, snapshot) {
                double currentWeight = snapshot.data ?? 0.0;
                bool canConfirm = currentWeight > 0.5; // Only confirm if weight > 0.5kg
                
                return SizedBox(
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: canConfirm ? () => _completeTransaction(context, currentWeight) : null,
                    icon: const Icon(Icons.check_circle_outline, size: 28),
                    label: const Text('CONFIRMAR PAGO', style: TextStyle(fontSize: 18)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.ecoGreen,
                      disabledBackgroundColor: Colors.grey[400],
                    ),
                  ),
                );
              }
            )
          ],
        ),
      ),
    );
  }
}
