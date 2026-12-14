import 'dart:developer';
import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Blocks the app when the installed build is below the Firebase minimum.
/// The booking API is not involved. Raise `android_min_build` or
/// `ios_min_build` in Remote Config to require an update.
class AppUpdateService {
  static const androidMinKey = 'android_min_build';
  static const iosMinKey = 'ios_min_build';
  static const androidUrlKey = 'android_store_url';
  static const iosUrlKey = 'ios_store_url';

  static const androidPackage = 'com.app.ignition_coworkingspace';

  /// Used when Firebase has not published a number yet.
  static const fallbackMinBuild = 13;

  static const _playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackage';

  bool updateRequired = false;
  String storeUrl = '';
  String installedVersion = '';
  String installedBuild = '';
  int minBuild = 0;

  Future<void> check() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;

    final info = await PackageInfo.fromPlatform();
    installedVersion = info.version;
    installedBuild = info.buildNumber;
    final build = int.tryParse(info.buildNumber) ?? 0;

    final remote = FirebaseRemoteConfig.instance;
    await remote.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 8),
        minimumFetchInterval: Duration.zero,
      ),
    );
    await remote.setDefaults(const {
      androidMinKey: fallbackMinBuild,
      iosMinKey: fallbackMinBuild,
      androidUrlKey: _playStoreUrl,
      iosUrlKey: '',
    });

    try {
      await remote.fetchAndActivate();
    } catch (_) {
      // Last activated values, or the defaults above, still apply.
    }

    minBuild = Platform.isIOS
        ? remote.getInt(iosMinKey)
        : remote.getInt(androidMinKey);
    storeUrl = Platform.isIOS
        ? remote.getString(iosUrlKey).trim()
        : remote.getString(androidUrlKey).trim();
    if (storeUrl.isEmpty && Platform.isAndroid) {
      storeUrl = _playStoreUrl;
    }

    updateRequired = build > 0 && minBuild > build;
    final line =
        'App version $installedVersion+$installedBuild, Firebase min build $minBuild, update required $updateRequired';
    log(line, name: 'AppUpdate');
    debugPrint(line);
  }

  Future<bool> openStore() async {
    final uri = Uri.tryParse(storeUrl);
    if (uri == null || !uri.hasScheme) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
