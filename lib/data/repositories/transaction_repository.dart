
import '../models/transaction.dart';
import '../services/transaction_service.dart';

class TransactionRepository {
  final TransactionService _transactionService = TransactionService();
  
  Future<List<Transaction>> fetchTransaction({Map<String, dynamic>? filtre}) async {
    try {
      return await _transactionService.fetchTransaction(filtre: filtre);
    } catch (e) {
      print('Error fetching transaction: $e');
      throw Exception('Erreur lors de la récupération des transaction: $e');
    }
  }

  Future<List<Transaction>> getTransactionPending(String email) async {
    try {
      return await _transactionService.fetchTransactionPending(
        filtre: {
          'Email': email,
        },
      );
    } catch (e) {
      print('Error fetching transaction: $e');
      throw Exception('Erreur lors de la récupération des transaction: $e');
    }
  }

  Future<Transaction> createTransaction(Transaction transaction) async {
    try {
      print('transaction before create in repository: $transaction');
      return await _transactionService.createTransaction(transaction);
    } catch (e) {
      print('Error creating transaction: $e');
      throw Exception('$e');
    }
  }

  Future<Transaction> updateTransaction(Transaction transaction, String transactionId) async {
    try {
      return await _transactionService.updateTransaction(transaction, transactionId);
    } catch (e) {
      print('Error updating transaction: $e');
      throw Exception('Erreur lors de la mise à jour de la transaction: $e');
    }
  }

}