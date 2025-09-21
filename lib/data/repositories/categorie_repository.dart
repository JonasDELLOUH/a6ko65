import '../models/categorie.dart';
import '../services/categorie_service.dart';

class CategorieRepository {
  final CategorieService _categorieService = CategorieService();

  Future<List<Categorie>> getCategories({Map<String, dynamic>? filtre}) async {
    try {
      return await _categorieService.getCategories(filtre: filtre);
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }
}
