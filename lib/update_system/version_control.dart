import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

@immutable
final class VersionControl {
  static const String _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.riodecoration.app';
  static const String APP_ID = 'com.riodecoration.app';
  
  const VersionControl._();

  static Future<String?> getPlayStoreVersion() async {
    try {
      final response = await http.get(Uri.parse(_playStoreUrl));
      if (response.statusCode == 200) {
        // Extraer versión del HTML de Play Store
        final regex = RegExp(r'Current Version.*?>(.*?)<');
        final match = regex.firstMatch(response.body);
        return match?.group(1);
      }
    } catch (e) {
      debugPrint('Error obteniendo versión de Play Store: $e');
    }
    return null;
  }

  static Future<bool> needsUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final storeVersion = await getPlayStoreVersion();
      
      if (storeVersion == null) return false;
      return compareVersions(currentVersion, storeVersion) < 0;
    } catch (e) {
      debugPrint('Error al verificar actualización: $e');
      return false;
    }
  }

  // Método para comparar versiones
  static int compareVersions(String v1, String v2) {
    final List<int> version1 = v1.split('.').map(int.parse).toList();
    final List<int> version2 = v2.split('.').map(int.parse).toList();
    
    for (int i = 0; i < 3; i++) {
      if (version1[i] != version2[i]) {
        return version1[i].compareTo(version2[i]);
      }
    }
    return 0;
  }
}