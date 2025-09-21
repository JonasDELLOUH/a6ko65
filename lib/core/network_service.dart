

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'constants.dart';

class NetworkService {
  final String baseUrl = Constants.baseUrl;

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data),
    );

    return response;
  }


}