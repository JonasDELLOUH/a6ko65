import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants.dart';
import '../models/souhait.dart';

class SouhaitService {
  final String _baseUrl = Constants.baseUrl;

  Future<bool> createSouhait(Souhait souhait) async {
    try {

      final existingSouhaits = await fetchSouhaitList(souhait.email);

      bool articleExists = existingSouhaits.any((s) => s.article.id == souhait.article.id);

      if (articleExists) {
        print('Article with ID ${souhait.article.id} already exists in the souhait list.');
        throw Exception("L'article existe déjà dans la liste des souhaits.");
      }

      // If the article doesn't exist, create a new souhait
      final url = Uri.parse('$_baseUrl/api/souhait/create');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(souhait.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to create souhait: ${response.body}');
        throw Exception('Echec de la création du souhait');
      }
    } catch (e) {
      print('Error creating souhait: $e');
      throw Exception('Erreure lors de la création du souhait: $e');
    }
  }

  Future<List<Souhait>> fetchSouhaitList(String email) async {
    try {
      final url = Uri.parse('$_baseUrl/api/souhait/read');

      // Fetch the souhait list directly from the server
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'Email': email}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> souhaitListJson = responseData['data'];

        List<Souhait> souhaits = [];
        for (var item in souhaitListJson) {
          try {
            final souhait = Souhait.fromJson(item);
            if (souhait != null) {
              souhaits.add(souhait);
            } else {
              print('Skipping invalid souhait.');
            }
          } catch (e) {
            print('Error parsing souhait: $e');
          }
        }
        return souhaits;
      } else {
        throw Exception('Échec de la récupération des souhaits: ${response.body}');
      }
    } catch (e) {
      print('Error fetching souhait list: $e');
      throw Exception('Erreur lors de la récupération des souhaits: $e');
    }
  }

  Future<void> removeSouhait(Souhait souhait) async {
    try {
      final url = Uri.parse('$_baseUrl/api/souhait/${souhait.id}');
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        print('Echec de la suppression de souhait: ${response.body}');
        throw Exception('Echec de la suppression de souhait.');
      }

      // Optionally, you can remove the wish from the local list or update the UI, but no caching here
    } catch (e) {
      print('Error removing souhait: $e');
      throw Exception('Erreur lors de la suppression du souhait réssaiyez plus tard.');
    }
  }
}
