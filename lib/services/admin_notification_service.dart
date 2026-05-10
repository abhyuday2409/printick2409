import 'dart:convert';

import 'package:http/http.dart'
    as http;

class AdminNotificationService {

  static const String appId =
      '889662fc-f777-4a11-b8ab-4cad19dae5a1';

  static const String apiKey =
            'os_v2_app_rclgf7hxo5fbdofljswrtwxfuhkk35otnv5e6i4vuu6r6pyuqacefaw5yrc4dn2giiucnka666qx473ukrnxbxx5qozgx5csgw2pnbq';


  static Future<void> sendToUser({

    required String oneSignalId,

    required String title,

    required String message,

  }) async {

    try {

      final response =
          await http.post(

        Uri.parse(
          'https://api.onesignal.com/notifications',
        ),

        headers: {

          "accept": "application/json",

          "content-type":
              "application/json",

          "Authorization":
              "Key $apiKey",
        },

        body: jsonEncode({

          "app_id": appId,

          "include_subscription_ids": [
            oneSignalId,
          ],

          "headings": {
            "en": title,
          },

          "contents": {
            "en": message,
          },

          "target_channel": "push",
        }),
      );

      print(
        "🔥 STATUS => ${response.statusCode}",
      );

      print(
        "🔥 RESPONSE => ${response.body}",
      );

    } catch (e) {

      print(
        "❌ ERROR => $e",
      );
    }
  }
}