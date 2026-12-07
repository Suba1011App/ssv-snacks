import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  static const _serviceId = 'service_ssv_snacks';
  static const _templateId = 'template_ssv_notify';
  static const _publicKey = '';

  static bool get isConfigured => _publicKey.isNotEmpty;

  static Future<bool> sendOwnerNotification({
    required String ownerEmail,
    required String subject,
    required String message,
  }) async {
    if (!isConfigured) return false;

    try {
      final response = await http.post(
        Uri.parse('https://api.emailjs.com/api/v1.6/email/send'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': ownerEmail,
            'subject': subject,
            'message': message,
          },
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
