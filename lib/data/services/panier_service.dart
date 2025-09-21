import 'dart:convert';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import '../models/panier.dart';
import '../../core/constants.dart';

class PanierService {
  final String _baseUrl = Constants.baseUrl;

  Future<List<Panier>> fetchPanierItems(Map<String, dynamic> filtre) async {
    try {
      final url = Uri.parse('$_baseUrl/api/panier/read');

      // Fetch data from the server without using cache
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({'filtre': filtre}),
      );

      // print(response.body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> panierListJson = responseData['data'];
        // print(response.body);
        return panierListJson.map((item) => Panier.fromJson(item)).toList();
      } else {
        throw Exception('Failed to fetch panier items: ${response.body}');
      }
    } catch (e) {
      print('Error fetching panier items: $e');
      throw Exception('Error fetching panier items: $e');
    }
  }

  Future<bool> addArticleToPanier(Panier panier) async {
    try {
      bool articleExists = await verifyPanierItem(panier.article.id, panier.email);

      if (articleExists) {
        print('Article with ID ${panier.article.id} already exists in the panier.');
        throw Exception("L'article existe déjà dans le panier.");
      }

      // If the article doesn't exist, add it to the panier
      final url = Uri.parse('$_baseUrl/api/panier/create');
      print('panier: ${panier.toJson()}');
      print('url: $url');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(panier.toJson()),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to add article to panier: ${response.body}');
        throw Exception('Echec de l\'ajout de l\'article au panier');
      }
    } catch (e) {
      print('Error adding article to panier: $e');
      throw Exception('Erreur lors de l\'ajout de l\'article au panier: $e');
    }
  }

  Future<bool> verifyPanierItem(String articleId, String email) async {
    try {
      Map<String, dynamic> filtre = {
        'Email': email,
        'article._id': articleId,
        'ReferancePaiementClient': null,
      };

      final url = Uri.parse('$_baseUrl/api/panier/read');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'filtre': filtre}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> panierListJson = responseData['data'];

        return panierListJson.isNotEmpty;
      } else {
        throw Exception('Failed to verify panier item: ${response.body}');
      }
    } catch (e) {
      print('Error verifying panier item: $e');
      throw Exception('Error verifying panier item: $e');
    }
  }

  Future<bool> updatePanierItem(Panier panier, String? paiementExternalId) async {
    try {
      print('Updating panier item with ID: ${panier.id}');
      final url = Uri.parse('$_baseUrl/api/panier/${panier.id}');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'ReferancePaiementClient': paiementExternalId,
          'DteTranClient': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);  // Decode response body
        if (responseBody['success'] == true) {  // Check the success field
          print('Panier item updated successfully');
          print(response.body);
          return true;
        } else {
          print('Failed to update panier item: ${response.body}');
          throw Exception('Echec de la mise à jour de l\'article du panier');
        }
      } else {
        print('Failed to add article to panier: ${response.body}');
        throw Exception('Echec de l\'ajout de l\'article au panier');
      }
    } catch (e) {
      print('Error updating panier item: $e');
      throw Exception('Erreur lors de la mise à jour de l\'article du panier: $e');
    }
  }


  Future<void> removePanierItem(Panier panier) async {
    try {
      final url = Uri.parse('$_baseUrl/api/panier/${panier.id}');
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode != 200) {
        print('Failed to remove panier item: ${response.body}');
        throw Exception('Echec de la suppression de l\'article du panier');
      }
    } catch (e) {
      print('Error removing panier item: $e');
      throw Exception('Erreur lors de la suppression de l\'article du panier: $e');
    }
  }
}

