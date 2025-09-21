import '../../core/constants.dart';
import '../models/article.dart';
import '../services/panier_service.dart';
import '../models/panier.dart';

class PanierRepository {
  final PanierService _panierService = PanierService();


  Future<List<Panier>> getPanierItems(String email) async {
    try {
      Map<String, dynamic> filtre = {
        'Email': email,
        'ReferancePaiementClient': null,
      };
      return await _panierService.fetchPanierItems(filtre);
    } catch (e) {
      throw Exception('$e');
    }
  }

  Future<List<Panier>> getTransactionPanierItems(String email) async {
    try {
      Map<String, dynamic> filtre = {
        'Email': email,
      };
      return await _panierService.fetchPanierItems(filtre);
    } catch (e) {
      throw Exception('$e');
    }
  }

  Future<bool> addArticleToPanier(Panier panier) async {
    try {
      return await _panierService.addArticleToPanier(panier);
    } catch (e) {
      print('Error in repository: $e');
      throw Exception("$e");
    }
  }

  Future<bool> verifyPanierItem(String articleId, String email) async {
    try {
      return await _panierService.verifyPanierItem(articleId, email);
    } catch (e) {
      print('Error in repository: $e');
      throw Exception('Echec de la vérification de l\'article: $e');
    }
  }

  Future<bool> updaterPanierItem(Panier panier, String paiementExternalId) async {
    try {
      await _panierService.updatePanierItem(panier, paiementExternalId);

      return true;
    } catch (e) {
      print('Error in repository while updating panier item: $e');
      throw Exception('$e');
    }
  }

  Future<bool> deletePanierItem(Panier panier) async {
    try {
      await _panierService.removePanierItem(panier);

      return true;
    } catch (e) {
      print('Error in repository while deleting panier item: $e');
      throw Exception('$e');
    }
  }


}