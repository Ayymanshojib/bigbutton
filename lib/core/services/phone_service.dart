import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service for handling phone calls and permissions
class PhoneService {
  /// Initialize phone service and request permissions
  static Future<bool> initialize() async {
    // Request phone call permission
    final callPhoneStatus = await Permission.phone.request();

    // Request contacts permission
    final contactsStatus = await Permission.contacts.request();

    return callPhoneStatus.isGranted && contactsStatus.isGranted;
  }

  /// Check if phone call permission is granted
  static Future<bool> hasCallPermission() async {
    return await Permission.phone.isGranted;
  }

  /// Check if contacts permission is granted
  static Future<bool> hasContactsPermission() async {
    return await Permission.contacts.isGranted;
  }

  /// Request phone call permission
  static Future<bool> requestCallPermission() async {
    final status = await Permission.phone.request();
    return status.isGranted;
  }

  /// Request contacts permission
  static Future<bool> requestContactsPermission() async {
    final status = await Permission.contacts.request();
    return status.isGranted;
  }

  /// Make a phone call
  static Future<bool> makeCall(String phoneNumber) async {
    try {
      // Clean phone number - remove any non-digit characters except + and #
      String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+\#]'), '');

      // Add tel: prefix
      final uri = Uri.parse('tel:$cleanNumber');

      // Check if can launch URL
      if (await canLaunchUrl(uri)) {
        // Launch the phone dialer
        return await launchUrl(uri);
      } else {
        print('Cannot launch phone dialer for number: $cleanNumber');
        return false;
      }
    } catch (e) {
      print('Error making phone call: $e');
      return false;
    }
  }

  /// Validate phone number format
  static bool isValidPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return false;

    // Basic validation - should contain at least some digits
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 3; // At least 3 digits
  }

  /// Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    // Remove any non-digit characters
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');

    // Simple formatting for US numbers (can be extended for other formats)
    if (cleanNumber.length == 10) {
      return '(${cleanNumber.substring(0, 3)}) ${cleanNumber.substring(3, 6)}-${cleanNumber.substring(6)}';
    } else if (cleanNumber.length == 11 && cleanNumber.startsWith('1')) {
      return '+1 (${cleanNumber.substring(1, 4)}) ${cleanNumber.substring(4, 7)}-${cleanNumber.substring(7)}';
    } else if (cleanNumber.length > 0) {
      // Return as-is if it doesn't match expected formats
      return phoneNumber;
    } else {
      return 'Invalid Number';
    }
  }

  /// Get permission status description
  static String getPermissionStatusText(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      case PermissionStatus.provisional:
        return 'Provisional';
    }
  }
}
