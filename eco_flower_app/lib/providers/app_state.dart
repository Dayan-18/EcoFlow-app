import 'package:flutter/material.dart';
import '../models/client.dart';
import '../models/transaction.dart';
import '../services/mock_bluetooth_service.dart';

class AppState extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  final MockBluetoothService _bluetoothService = MockBluetoothService();
  MockBluetoothService get bluetoothService => _bluetoothService;

  Client? _activeClient;
  Client? get activeClient => _activeClient;

  final List<Client> _pendingClients = [
    Client(id: 'c1', name: 'Recicladora Sur', material: 'PET', estimatedTime: '10:30 AM', pricePerKg: 1.5),
    Client(id: 'c2', name: 'Bodega Don Pepe', material: 'Cartón', estimatedTime: '11:45 AM', pricePerKg: 0.8),
    Client(id: 'c3', name: 'Vidriería Tacna', material: 'Vidrio', estimatedTime: '02:00 PM', pricePerKg: 0.3),
  ];
  List<Client> get pendingClients => _pendingClients;

  final List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;

  Future<bool> login(String email, String password) async {
    // Mock login
    await Future.delayed(const Duration(seconds: 1));
    if (email.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void setActiveClient(Client client) {
    _activeClient = client;
    notifyListeners();
  }

  Future<void> confirmTransaction(double weight, String observations) async {
    if (_activeClient == null) return;

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      client: _activeClient!,
      weight: weight,
      totalAmount: weight * _activeClient!.pricePerKg,
      timestamp: DateTime.now(),
      observations: observations,
    );

    _transactions.add(transaction);
    _pendingClients.removeWhere((c) => c.id == _activeClient!.id);
    _activeClient = null;
    
    // Simular guardado en la nube
    await _bluetoothService.saveTransactionToCloud({
      'id': transaction.id,
      'weight': weight,
    });
    
    notifyListeners();
  }
}
