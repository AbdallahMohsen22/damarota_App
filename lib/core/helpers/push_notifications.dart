import 'dart:convert';
import 'dart:developer' as log;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

import '../shared_constants.dart';


Future<void> sendNotify(String? title, String? body) async {

  final response = await http.post(
    Uri.parse(
        'https://fcm.googleapis.com/v1/projects/z-academy-6f92d/messages:send'),
    headers: <String, String>{
      'Content-Type': 'application/json',
    },
    body: jsonEncode(
      {
        'message': {
          'topic': 'all',
          'notification': {
            'title': title ?? '',
            'body': body ?? '',
          },
          'android': {
            'priority': 'high',
          },
        },
      },
    ),
  );

  log.log('Response status: ${response.statusCode}');
  log.log('Response body: ${response.body}');
}


