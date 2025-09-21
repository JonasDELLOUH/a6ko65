
import '../models/souhait.dart';
import '../services/souhait_service.dart';

class SouhaitRepository {
  final SouhaitService _souhaitService = SouhaitService();

  Future<bool> createSouhait(Souhait souhait) async {
    try {
      return await _souhaitService.createSouhait(souhait);
    } catch (e) {
      throw Exception("$e");
    }
  }

  Future<List<Souhait>> getSouhaitByEmail(String email) async {
    try {
      Map<String, dynamic> filtre = {
        'Email': email,
      };
      return await _souhaitService.fetchSouhaitList(email);
    } catch (e) {
      throw Exception('Failed to get souhait items: $e');
    }
  }

  Future<bool> deleteSouhaitByEmail(Souhait souhait) async {
    try {
      await _souhaitService.removeSouhait(souhait);
      return true;
    } catch (e) {
      print('Error in repository while deleting souhait: $e');
      throw Exception('$e');
    }
  }


}