import 'package:flutter/material.dart';

 import 'dart:io';

import 'package:url_launcher/url_launcher.dart';


void showForceUpdateDialog(
  BuildContext context,
  String googlePlayLink,
  String appleStoreLink,
) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Update Available"),
        content: Text("You must update the app to continue using it."),
        actions: [
          TextButton(
            onPressed: () => openStoreApp(googlePlayLink, appleStoreLink),
            child: Text("Update Now"),
          ),
        ],
      ),
    );
  });
}

void openStoreApp(String androidLink, String iosLink) async {
  final url = Uri.parse(
    Platform.isAndroid ? androidLink : iosLink,
  ); // app store intent
  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } else {
    //tax25520 tax25520@gmail.com  569166263
    // fallback to web if market:// fails
    final fallbackUrl = Uri.parse(androidLink);
    await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
  }
}
// i have  API  for update app {  
//      "google_play_link": "https://play.google.com/store/apps/details?id=com.abdelmoneim.ingaznistore",
//      "app_store_link":"",
//       "version":3,
//       "isupdated":false 
// }