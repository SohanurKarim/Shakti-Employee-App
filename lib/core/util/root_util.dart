import 'dart:io';
import 'package:flutter/services.dart';

class RootUtil {
  // Checks if the device is rooted by evaluating three detection methods.
  static Future<bool> isDeviceRooted() async {
    return await checkRootMethod1() || await checkRootMethod2() || await checkRootMethod3();
  }

  // Method 1: Checks if the device's build tags contain 'test-keys'.
  // These keys are commonly used in non-production (rooted or custom) ROMs.
  static Future<bool> checkRootMethod1() async {
    try {
      String buildTags = await _getBuildTags();
      return buildTags.contains("test-keys");
    } catch (e) {
      // If there's an error getting build tags, assume not rooted.
      return false;
    }
  }

  // Method 2: Checks for the existence of typical root-related files or binaries.
  // If any of these files exist, it's likely the device is rooted.
  static Future<bool> checkRootMethod2() async {
    List<String> paths = [
      "/system/app/Superuser.apk",
      "/sbin/su",
      "/system/bin/su",
      "/system/xbin/su",
      "/data/local/xbin/su",
      "/data/local/bin/su",
      "/system/sd/xbin/su",
      "/system/bin/failsafe/su",
      "/data/local/su",
      "/su/bin/su"
    ];
    for (String path in paths) {
      if (await File(path).exists()) {
        return true;
      }
    }
    return false;
  }

  // Method 3: Executes the 'which su' command to locate the 'su' binary.
  // If the command returns a result, the device likely has root access.
  static Future<bool> checkRootMethod3() async {
    try {
      ProcessResult result = await Process.run("which", ["su"]);
      return result.stdout.toString().isNotEmpty;
    } catch (e) {
      // If the command fails (e.g., restricted), assume not rooted.
      return false;
    }
  }

  // Retrieves the build tags from the Android system using platform channel.
  // This is needed for Method 1 to detect 'test-keys'.
  static Future<String> _getBuildTags() async {
    const platform = MethodChannel('root_check');
    try {
      final String result = await platform.invokeMethod('getBuildTags');
      return result;
    } on PlatformException {
      // Return empty string if the platform call fails.
      return "";
    }
  }
}
