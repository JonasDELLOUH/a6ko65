import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants.dart';
import '../models/mailer.dart';

class EmailService {
  final String _baseUrl = Constants.baseUrl;

  Future<void> sendEmail(EmailMessage emailMessage) async {
    try {
      final url = Uri.parse('$_baseUrl/api/mail/email');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode(emailMessage.toJson()),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Email sent successfully: $responseData');
      } else {
        throw Exception('Failed to send email: ${response.body}');
      }
    } catch (e) {
      print('Error sending email: $e');
      throw Exception('Error sending email: $e');
    }
  }
}