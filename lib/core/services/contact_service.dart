import 'package:fast_contacts/fast_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';

class ContactService {
  final Logger _logger = Logger();

  Future<String?> getContactName(String phoneNumber) async {
    try {
      if (await Permission.contacts.request().isGranted) {
        final contacts = await FastContacts.getAllContacts();
        
        // Clean phone number for comparison
        final cleanNumber = _sanitizePhoneNumber(phoneNumber);
        
        for (var contact in contacts) {
          for (var phone in contact.phones) {
            if (_sanitizePhoneNumber(phone.number) == cleanNumber) {
              return contact.displayName;
            }
          }
        }
      }
    } catch (e) {
      _logger.e('Error fetching contact name: $e');
    }
    return null;
  }

  String _sanitizePhoneNumber(String phone) {
    // Remove all non-digit characters
    return phone.replaceAll(RegExp(r'\D'), '');
  }
}
