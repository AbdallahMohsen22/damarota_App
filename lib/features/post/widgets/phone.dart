import 'dart:developer';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> callNumber(String phoneNumber) async {
  final Uri launchUri = Uri(
    scheme: 'tel',
    path: phoneNumber.length < 10 ? '+971$phoneNumber' : phoneNumber,
  );

  try {
    final launched = await launchUrl(
      launchUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      Constants.showToast(msg: 'لا يمكن إجراء الاتصال على هذا الجهاز');
      log('Could not launch $launchUri');
    }
  } catch (e) {
    Constants.showToast(msg: 'لا يمكن إجراء الاتصال على هذا الجهاز');
    log('Error launching call: $e');
  }
}

Future<void> sendWhatsAppMessage(String phone, String? message) async {
  try {
    // Clean the phone number: remove spaces, parentheses, dashes, and +
    String cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');

    // Check and add country code if needed
    // Handle UAE numbers (start with 5 or 05)
    if (cleanPhone.startsWith('5') || cleanPhone.startsWith('05')) {
      cleanPhone = '971${cleanPhone.replaceFirst(RegExp(r'^0'), '')}';
    }
    // Handle Egyptian numbers (start with 01)
    else if (cleanPhone.startsWith('01')) {
      cleanPhone = '2$cleanPhone';
    }
    // If already has country code (starts with 971 or 2), use as is
    else if (cleanPhone.startsWith('971') || cleanPhone.startsWith('2')) {
      // Already has country code
    }
    // Default: add 971 for UAE
    else {
      cleanPhone = '971$cleanPhone';
    }

    // Format with + for WhatsApp URLs
    String phoneWithPlus = '+$cleanPhone';
    String textMessage =
        'From Damarota :${(message ?? '').trim().isNotEmpty ? ' ${(message ?? '').trim()}' : ''}';

    // Use api.whatsapp.com format which works more reliably
    final String whatsappUrl =
        'https://api.whatsapp.com/send/?phone=$phoneWithPlus${textMessage.isNotEmpty ? '&text=${Uri.encodeComponent(textMessage)}' : ''}&type=phone_number&app_absent=0';

    final Uri whatsappUri = Uri.parse(whatsappUrl);

    // Launch directly - api.whatsapp.com will open WhatsApp app if installed, otherwise web
    if (await launchUrl(whatsappUri, mode: LaunchMode.externalApplication)) {
      log("WhatsApp launched successfully");
    } else {
      // Fallback to wa.me
      final Uri waMeUri = Uri.parse(
        'https://wa.me/$cleanPhone${textMessage.isNotEmpty ? '?text=${Uri.encodeComponent(textMessage)}' : ''}',
      );
      if (await launchUrl(waMeUri, mode: LaunchMode.externalApplication)) {
        log("WhatsApp web launched successfully");
      } else {
        Constants.showToast(
          msg: 'WhatsApp is not installed or the URL could not be opened.',
        );
        log("Failed to launch WhatsApp");
      }
    }
  } catch (e) {
    Constants.showToast(msg: 'Error opening WhatsApp: ${e.toString()}');
    log("Error opening WhatsApp: $e");
  }
}
