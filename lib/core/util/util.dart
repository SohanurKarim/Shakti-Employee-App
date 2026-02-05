import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import '../models/bearer_token.dart';

class Util {
  /// Get the app version name (e.g., "1.0.0")
  static Future<String> getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version; // returns versionName
    } catch (e) {
      print("Error getting app version: $e");
      return "Unknown";
    }
  }
  static void parseBearerToken(String bearerToken) {
    final box = GetStorage();

    if (bearerToken.isEmpty) {
      box.write("_tokenExpire", 0);
      return;
    }

    List<String> tokenParts = bearerToken.split(".");
    if (tokenParts.length > 2 && tokenParts[1].isNotEmpty) {
      try {
        String decoded = utf8.decode(base64Url.decode(base64Url.normalize(tokenParts[1])));
        BearerToken bToken = bearerTokenFromJson(decoded);
        box.write("user_info", bToken);

        if (bToken.exp > 0) {
          box.write("_tokenExpire", bToken.exp);
        }
      } catch (e) {
        print("Error decoding token: $e");
      }
    }
  }

  static Future<String?> getPublicIPAddress() async {
    try {
      final response = await http.get(Uri.parse("http://whatismyip.akamai.com/"));
      if (response.statusCode == 200) {
        return response.body.trim();
      }
    } catch (e) {
      print("Error getting public IP: $e");
    }
    return null;
  }

  static Future<String> getDeviceInfo() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return "${androidInfo.manufacturer} (${androidInfo.model})";
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return "${iosInfo.name} (${iosInfo.model})";
    }
    return "Unknown Device";
  }

  static Future<String> getSecureId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id; // This is the Secure Android ID
    }
    return "Unavailable";
  }

  static void hideKeyboard(BuildContext context){
    FocusScope.of(context).unfocus();
  }
}
