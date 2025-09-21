import '../models/payment_params.dart';
import '../models/payment_response.dart';
import '../services/payment_service.dart';

class PaymentRepository {
  final PaymentService _paymentService = PaymentService();

  // Future<bool> makePayment(PaymentParams paymentParams) async {
  //   try {
  //     final response = await _paymentService.makeTransfer(paymentParams);
  //
  //     if (response['success']) {
  //
  //       print('Payment successful: ${response['data']}');
  //       return true;
  //     } else {
  //
  //       print('Payment failed: ${response['error']}');
  //       return false;
  //     }
  //   } catch (e) {
  //     print('Error processing payment: $e');
  //     return false;
  //   }
  // }

  Future<Map<String, dynamic>> makeMobilePayment(PaymentParams paymentParams) async {
    try {
      final response = await _paymentService.initiatePaymentAuto(
        paymentParams.phoneNumber,
        paymentParams.amount,
        paymentParams.network,
        {
          'shop': paymentParams.shop,
          'description': paymentParams.description,
        },
      );

      if (response['success']) {
        print('Payment successful: ${response['data']}');
        return {
          'success': true,
          'data': response['data'],
        };
      } else {
        print('Payment failed: ${response['error']}');
        return {
          'success': false,
          'error': response['error'],
        };
      }
    } catch (e) {
      print('Error processing payment: $e');
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  Future<PaymentResponse> checkPaymentStatus(String reference) async {
    try {
      final response = await _paymentService.checkPaymentStatus(reference);
      print(response);  // Debug the response

      return response;  // Return the response as a PaymentResponse object
    } catch (e) {
      print('Error checking payment status: $e');
      throw Exception('Error checking payment status: $e');
    }
  }


  Future<bool> makeCardPayment(Map<String, dynamic> cardPaymentData) async {
    try {
      final response = await _paymentService.initiateCardPayment(cardPaymentData);

      if (response['success']) {
        print('Card Payment successful: ${response['data']}');
        return true;
      } else {
        print('Card Payment failed: ${response['error']}');
        return false;
      }
    } catch (e) {
      print('Error processing card payment: $e');
      return false;
    }
  }
}
