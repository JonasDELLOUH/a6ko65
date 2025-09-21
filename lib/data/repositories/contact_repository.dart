import '../models/contact.dart';
import '../services/contact_service.dart';

class ContactRepository {
  final ContactService _contactService = ContactService();

  Future<bool> addContact(Contact contact) async {
    try {
      bool addContactResult = await _contactService.addContactmail(contact);

      if (addContactResult) {
        bool addContactMailResult = await _contactService.addContact(contact);
        return addContactMailResult;
      }

      return false;
    } catch (e) {
      throw Exception('Failed to add contact: $e');
    }
  }

}
