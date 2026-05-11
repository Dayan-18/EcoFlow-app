import 'dart:async';
import 'dart:math';

class MockBluetoothService {
  final _weightController = StreamController<double>.broadcast();
  Timer? _timer;
  double _currentWeight = 0.0;
  final Random _random = Random();

  Stream<double> get weightStream => _weightController.stream;

  void startWeighing() {
    _currentWeight = 0.0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      // Simulate weight changes until it stabilizes around a random value
      double targetWeight = 15.5; // Example target
      
      // Introduce random fluctuations
      double fluctuation = (_random.nextDouble() - 0.5) * 0.5;
      _currentWeight += fluctuation;
      
      // Slowly move towards target weight if it's too far
      if (_currentWeight < targetWeight - 1) {
         _currentWeight += 0.8;
      } else if (_currentWeight > targetWeight + 1) {
         _currentWeight -= 0.8;
      }

      // Prevent negative weight
      if (_currentWeight < 0) _currentWeight = 0;

      _weightController.add(_currentWeight);
    });
  }

  void stopWeighing() {
    _timer?.cancel();
  }

  // Future stub for Firestore integration
  Future<void> saveTransactionToCloud(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(seconds: 2));
    // Here we would call FirebaseFirestore.instance.collection('transactions').add(data)
  }
}
