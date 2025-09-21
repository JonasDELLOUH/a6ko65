import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants.dart';
import '../models/transaction.dart';


class TransactionService {
  final String _baseUrl = Constants.baseUrl;

  Future<List<Transaction>> fetchTransaction({Map<String, dynamic>? filtre}) async {
    try {
      final url = Uri.parse('$_baseUrl/api/transaction/read');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'filtre': filtre}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> transactionListJson = responseData['data'];
        print('Transaction List Type: ${transactionListJson.runtimeType}');

        List<Transaction> transaction = [];
        for (var item in transactionListJson) {
          try {
            final transactionI = Transaction.fromJson(item);
            if (transactionI != null) {
              transaction.add(transactionI);
            } else {
              print('Skipping invalid transaction.');
            }
          } catch (e) {
            print('Error parsing transaction: $e');
          }
        }


        return transaction;
      } else {
        throw Exception('Échec de la récupération des transaction: ${response.body}');
      }
    } catch (e) {
      print('Error fetching transaction: $e');
      throw Exception('Erreur lors de la récupération des transaction: $e');
    }
  }

  Future<List<Transaction>> fetchTransactionPending({Map<String, dynamic>? filtre}) async {
    try {
      final url = Uri.parse('$_baseUrl/api/transaction/read');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'filtre': filtre}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> transactionListJson = responseData['data'];
        // print('Transaction List Type: ${transactionListJson.runtimeType}');

        List<Transaction> pendingTransactions = [];

        for (var item in transactionListJson) {
          try {
            final transactionI = Transaction.fromJson(item);

            // Check if the transaction has a 'PENDING' status
            if (transactionI != null && transactionI.paiement?.status == 'PENDING') {
              pendingTransactions.add(transactionI);
            } else {
              print('Skipping invalid or non-pending transaction.');
            }
          } catch (e) {
            print('Error parsing transaction: $e');
          }
        }

        // Return only the pending transactions
        return pendingTransactions;
      } else {
        throw Exception('Échec de la récupération des transactions: ${response.body}');
      }
    } catch (e) {
      print('Error fetching transactions: $e');
      throw Exception('Erreur lors de la récupération des transactions: $e');
    }
  }


  Future<Transaction> createTransaction(Transaction transaction) async {
    try {

      print('transaction before create: $transaction');

      Map<String, dynamic> transactionMap = transaction.toJson();

      // Remove the '_id' field if it exists
      transactionMap.remove('_id');

      final url = Uri.parse('$_baseUrl/api/transaction/create');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode(transactionMap),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Check if the response has a success field and its value is true
        if (responseData['success'] == true) {
          final transactionJson = responseData['data'];
          print('Transaction : ${responseData['data']}');

          print('Transaction Type: ${transactionJson.runtimeType}');

          final transactionI = Transaction.fromJson(transactionJson);
          if (transactionI != null) {
            return transactionI;
          } else {
            throw Exception('Erreur lors de la création de la transaction.');
          }
        } else {
          // If the 'success' field is false or not present
          throw Exception('Erreur lors de la création de la transaction: ${responseData['error'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('Échec de la création de la transaction: ${response.body}');
      }
    } catch (e) {
      print('Error creating transaction: $e');
      throw Exception('Erreur lors de la création de la transaction: $e');
    }
  }

  Future<Transaction> updateTransaction(Transaction transaction, String transactionId) async {
    try {
      // Convert the transaction to a map
      Map<String, dynamic> transactionMap = transaction.toJson();

      // Remove the '_id' field if it exists
      transactionMap.remove('_id');

      // Convert the modified map back to JSON
      final url = Uri.parse('$_baseUrl/api/transaction/$transactionId');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode(transactionMap),  // Send the modified map without '_id'
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Check if the 'success' field is true before proceeding
        if (responseData['success'] == true) {
          final transactionJson = responseData['data'];
          print('Transaction Type: ${transactionJson.runtimeType}');

          final transactionI = Transaction.fromJson(transactionJson);
          if (transactionI != null) {
            return transactionI;
          } else {
            throw Exception('Erreur lors de la mise à jour de la transaction.');
          }
        } else {
          // If 'success' is false or not present, throw an error with the error message
          throw Exception('Erreur lors de la mise à jour de la transaction: ${responseData['error'] ?? 'Unknown error'}');
        }
      } else {
        throw Exception('Échec de la mise à jour de la transaction: ${response.body}');
      }
    } catch (e) {
      print('Error updating transaction: $e');
      throw Exception('Erreur lors de la mise à jour de la transaction: $e');
    }
  }

}
