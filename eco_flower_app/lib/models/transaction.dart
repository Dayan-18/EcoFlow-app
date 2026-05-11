import 'client.dart';

class Transaction {
  final String id;
  final Client client;
  final double weight;
  final double totalAmount;
  final DateTime timestamp;
  final String observations;

  Transaction({
    required this.id,
    required this.client,
    required this.weight,
    required this.totalAmount,
    required this.timestamp,
    this.observations = '',
  });
}
