

import '../models/createur.dart';
import '../services/createur_service.dart';

class CreateurRepository {
  final CreateurService _createurService = CreateurService();

Future<List<Createur>> getCreateur({Map<String, dynamic>? filtre}) async {
  try {
    return await _createurService.getCreateurs();
  } catch (e) {
    throw Exception('Failed to load createurs: $e');
  }
}
}
