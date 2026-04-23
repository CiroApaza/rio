import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_config.dart';

// Servicio para registrar ingresos/estadísticas de uso en la app Rio
class FirebaseIngresosService {
  static Future<void> registrarIngreso() async {
    final prefs = await SharedPreferences.getInstance();
    final celular = prefs.getString('celular_usuario') ?? 'desconocido';
    final nombre = prefs.getString('nombre_usuario') ?? 'desconocido';
    final now = DateTime.now();
    final fechaIngreso = now.toIso8601String();
    final docId = '${celular}_$fechaIngreso';

    // Obtener info de dispositivo
    String dispositivo = 'desconocido';
    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      dispositivo = androidInfo.model ?? 'Android';
    } catch (_) {
      // Manejo de error silencioso
    }

    // Obtener versión de la app
    String versionApp = 'desconocida';
    try {
      final info = await PackageInfo.fromPlatform();
      versionApp = info.version;
    } catch (_) {}

    await FirebaseConfig.inicializarFirebase();
    await FirebaseConfig.firestore.collection('registro_uso').doc(docId).set({
      'celular': celular,
      'nombre': nombre,
      'fecha_ingreso': now,
      'dispositivo': dispositivo,
      'version_app': versionApp,
    });
  }
} 