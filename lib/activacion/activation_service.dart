import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// Clase 1: Manejo de usos gratuitos y verificación extensiva
class ActivationUsageService {
  static const int MAX_FREE_USES = 120;
  
  static Future<bool> checkActivation() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Verificación de Activación Permanente (Legacy/Director)
    final bool isActivated = prefs.getBool('is_activated') ?? false;
    if (isActivated) return true;

    // 2. Verificación de Activación SEMANAL
    final int? activatedWeek = prefs.getInt('activated_week');
    if (activatedWeek != null) {
      final ahora = DateTime.now();
      if (activatedWeek == _getWeekNumber(ahora)) {
        return true;
      } else {
        // Expiró la semana, limpiar para pedir nuevo código
        await prefs.remove('activated_week');
      }
    }

    // 3. Verificación de Activación TEMPORAL (15 min)
    final int? activatedUntil = prefs.getInt('activated_until_timestamp');
    if (activatedUntil != null) {
      final ahora = DateTime.now().millisecondsSinceEpoch;
      if (ahora < activatedUntil) {
        return true;
      } else {
        // Expiró el tiempo, limpiar
        await prefs.remove('activated_until_timestamp');
      }
    }

    // 4. Contador de usos libres (Solo si lo anterior falla)
    int starts = (prefs.getInt('start_count') ?? 0) + 1;
    await prefs.setInt('start_count', starts);
    return starts <= MAX_FREE_USES;
  }

  // Utilidad para obtener el número de semana (ISO-ish)
  static int _getWeekNumber(DateTime fecha) {
    int dayOfYear = int.parse(fecha.difference(DateTime(fecha.year, 1, 1)).inDays.toString()) + 1;
    return ((dayOfYear - fecha.weekday + 10) / 7).floor();
  }
}

// Clase 2: Manejo de comunicación WhatsApp
class ActivationCommunicationService {
  static const String WHATSAPP_NUMBER = '+51984847706';
  
  static Future<void> launchWhatsApp() async {
    final url = Uri.parse(
      'https://wa.me/51984847706?text=Hola, necesito un código de activación para mi aplicación Rio'
    );
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir WhatsApp');
    }
  }
}

// Clase 3: Validación y activación de códigos con lógica de Clab
class ActivationCodeService {
  
  static Future<bool> activateApp(String code) async {
    final ahora = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final codeUpper = code.trim().toUpperCase();

    // Validar SEMANAL
    if (codeUpper == _generarSemanalInterno(ahora)) {
      int woy = ActivationUsageService._getWeekNumber(ahora);
      await prefs.setInt('activated_week', woy);
      return true;
    }

    // Validar TEMPORAL
    if (codeUpper == _generarTemporalInterno(ahora)) {
      // Activar por 15 minutos exactos
      final expiration = ahora.add(const Duration(minutes: 15)).millisecondsSinceEpoch;
      await prefs.setInt('activated_until_timestamp', expiration);
      return true;
    }

    return false;
  }

  // --- LÓGICA INTERNA DE GENERACIÓN (Basada en ValidadorClab) ---

  static String _generarSemanalInterno(DateTime fecha) {
    final meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    String nombreMes = meses[fecha.month - 1];
    String char1 = nombreMes[1].toUpperCase();

    int woy = ActivationUsageService._getWeekNumber(fecha);
    String semStr = woy.toString().padLeft(2, '0');

    String char2 = semStr[1];
    String char3 = fecha.year.toString().split('').last;
    String char4 = semStr[0];
    String char5 = fecha.month.toString().padLeft(2, '0')[1];

    return '$char1$char2$char3$char4$char5';
  }

  static String _generarTemporalInterno(DateTime fecha) {
    final dias = ['Lunes', 'Martes', 'Miercoles', 'Jueves', 'Viernes', 'Sabado', 'Domingo'];
    final meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    
    String char1 = dias[fecha.weekday - 1][1].toUpperCase();
    String char2 = meses[fecha.month - 1][1].toUpperCase();
    
    String horaStr = fecha.hour.toString().padLeft(2, '0');
    String char3 = horaStr[1];
    String char4 = ((fecha.minute / 15).floor() + 1).toString();
    String char5 = horaStr[0];

    return '$char1$char2$char3$char4$char5';
  }
}
