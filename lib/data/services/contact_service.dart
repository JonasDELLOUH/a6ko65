import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants.dart';
import '../models/contact.dart';

class ContactService {
  final String _baseUrl = Constants.baseUrl;



  Future<bool> addContact(Contact contact) async {
    try {
      final url = Uri.parse('$_baseUrl/api/mail/contact/create');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(contact.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to add contact: ${response.body}');
      }
    } catch (e) {
      print('Error adding contact: $e');
      throw Exception('Error adding contact: $e');
    }
  }

  Future<bool> addContactmail(Contact contact) async {
    try {
      final url = Uri.parse('$_baseUrl/api/mail/contact');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(contact.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Failed to add contact: ${response.body}');
      }
    } catch (e) {
      print('Error adding contact: $e');
      throw Exception('Error adding contact: $e');
    }
  }
}
