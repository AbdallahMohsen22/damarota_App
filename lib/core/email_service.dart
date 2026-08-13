import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  // Generate random OTP (6 digits)
  static String generateOtp({int length = 6}) {
    final random = Random();
    String otp = '';
    for (int i = 0; i < length; i++) {
      otp += random.nextInt(10).toString();
    }
    return otp;
  }

  Future<void> sendNotification({
    required String toEmail,
    required String subject,
    required String body,
    required String fromName,
  }) async {
    final String username = 'damarota.com@gmail.com';
    final String password = 'efbrpisfgjdkhxbo'; // Gmail App Password

    final smtpServer = gmail(username, password);

    final message = Message()
      ..from = Address(username, fromName)
      ..recipients.add(toEmail)
      ..subject = subject
      ..text = body;

    try {
      final sendReport = await send(message, smtpServer);
      print('✅ Message sent: $sendReport');
    } on MailerException catch (e) {
      debugPrint('❌ Message not sent.\n${e.toString()}');
      for (var p in e.problems) {
        debugPrint('Problem: ${p.code}: ${p.msg}');
      }
    } catch (e) {
      debugPrint('⚠️ Other error: $e');
    }
  }

  /// Send OTP via Email
  /// Returns the generated OTP for verification
  Future<String> sendOtpEmail({
    required String toEmail,
    String? fromName,
  }) async {
    // Generate random OTP
    final otp = generateOtp();

    final String username = 'damarota.com@gmail.com';
    final String password = 'mgov aijc ovfj afef'; // Gmail App Password

    final smtpServer = gmail(username, password);

    final body = '''
 Dear User,

Your verification code is: $otp

This code will expire in 10 minutes.

If you didn't request this code, please ignore this email.

Best regards,
Damarota Team
damarota.com@gmail.com
''';

    final message = Message()
      ..from = Address(username, fromName ?? 'Damarota App')
      ..recipients.add(toEmail)
      ..subject = 'Damarota - Verification Code'
      ..text = body;

    try {
      final sendReport = await send(message, smtpServer);
      //  print('✅ OTP Email sent: $sendReport');
      //print('📧 OTP sent to: $toEmail');
      //  //print('🔐 Generated OTP: $otp');
      return otp;
    } on MailerException catch (e) {
      print('❌ OTP Email not sent.\n${e.toString()}');
      for (var p in e.problems) {
        debugPrint('Problem: ${p.code}: ${p.msg}');
      }
      debugPrint('❌ OTP Email not sent.\n${e.toString()}');
      rethrow;
    } catch (e) {
      print('⚠️ Error sending OTP email: $e');
      rethrow;
    }
  }
}
