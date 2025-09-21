import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants.dart';
import '../models/payment_params.dart';
import '../models/payment_response.dart';

class PaymentService {
  final String _paymentApi = Constants.paymentApi;
  final String _apiKey = Constants.apiKey;
  final Map<String, String> _paymentUrls = Constants.paymentUrls;

  /***
  Future<Map<String, dynamic>> makeTransfer(PaymentParams params) async {
    try {
      final url = Uri.parse(_paymentApi);

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode(params.toJson()),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData,
          'error': null,
        };
      } else {
        return {
          'success': false,
          'data': null,
          'error': 'Error: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'data': null,
        'error': 'Error: $e',
      };
    }
  }
***/

  Future<Map<String, dynamic>> initiatePaymentAuto(String phoneNumber, int amount, String network, Map<String, dynamic> additionalData) async {
    try {
      final paymentData = {
        'phoneNumber': phoneNumber,
        'amount': amount,
        ...additionalData,
      };
      return await _makePaymentRequest(network, paymentData);
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }
//****
  Future<Map<String, dynamic>> _makePaymentRequest(String network, Map<String, dynamic> paymentData) async {
    try {
      print('On es la: $_paymentApi${_paymentUrls[network]}');
      final url = Uri.parse('$_paymentApi${_paymentUrls[network]}');
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode(paymentData),
      );

      print("Oui :$paymentData");
      print("mais : $response.body");

      if (response.statusCode == 202) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'error': 'Error: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  Future<PaymentResponse> checkPaymentStatus(String reference) async {
    final url = Uri.parse('$_paymentApi/single/status/$reference');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        print('ON EST BON');
        print(response.body);
        return PaymentResponse.fromJson(jsonDecode(response.body));
      } else {
        print(response.body);
        print('OKLM');
        throw Exception('Failed to load payment status. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error checking payment status: $e');
      throw Exception('Error checking payment status. Please try again later.');
    }
  }

  Future<Map<String, dynamic>> initiateCardPayment(Map<String, dynamic> cardPaymentData) async {
    try {
      final url = Uri.parse('$_paymentApi${_paymentUrls['CARD']}');
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: json.encode(cardPaymentData),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {
          'success': true,
          'data': responseData,
        };
      } else {
        return {
          'success': false,
          'error': 'Error: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }
}
