import '../models/mailer.dart';
import '../services/mailer_service.dart';

class EmailRepository {
  final EmailService _emailService = EmailService();

  Future<void> sendEmail(EmailMessage data) async {
    try {
      await _emailService.sendEmail(data);
    } catch (e) {
      print('Error sending email: $e');
      throw Exception('Error sending email to ${data.to} due to $e');
    }
  }
}