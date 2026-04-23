// INICIO: archivo nivel_usuario_servicio.dart
// Gate de nivel de usuario para Rio: técnico / distribuidor / premium.

import 'package:shared_preferences/shared_preferences.dart';

// INICIO: enum NivelUsuario
/// Niveles de acceso de la app Rio.
/// - tecnico: nivel base (default).
/// - distribuidor: puede ver precios mayoristas y gestionar clientes.
/// - premium: todas las funciones + módulos avanzados.
enum NivelUsuario {
  tecnico,
  distribuidor,
  premium,
}
// FIN: enum NivelUsuario

// INICIO: clase NivelUsuarioServicio
/// Singleton que persiste el nivel de usuario en SharedPreferences
/// y expone consultas tipo "es distribuidor o superior".
class NivelUsuarioServicio {
  // INICIO: constantes
  static const String _keyNivel = 'rio_nivel_usuario';
  // FIN: constantes

  // INICIO: singleton
  NivelUsuarioServicio._interno();
  static final NivelUsuarioServicio _instancia =
      NivelUsuarioServicio._interno();
  static NivelUsuarioServicio get instancia => _instancia;
  // FIN: singleton

  // INICIO: obtenerNivel
  /// Devuelve el nivel guardado; default NivelUsuario.tecnico.
  Future<NivelUsuario> obtenerNivel() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_keyNivel);
    if (guardado == null || guardado.isEmpty) {
      return NivelUsuario.tecnico;
    }
    return nivelDesdeString(guardado);
  }
  // FIN: obtenerNivel

  // INICIO: establecerNivel
  /// Persiste el nivel.
  Future<void> establecerNivel(NivelUsuario nivel) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNivel, nivelAString(nivel));
  }
  // FIN: establecerNivel

  // INICIO: esDistribuidorOSuperior
  /// true si el nivel es distribuidor o premium.
  Future<bool> esDistribuidorOSuperior() async {
    final nivel = await obtenerNivel();
    return nivel == NivelUsuario.distribuidor ||
        nivel == NivelUsuario.premium;
  }
  // FIN: esDistribuidorOSuperior

  // INICIO: esPremium
  Future<bool> esPremium() async {
    final nivel = await obtenerNivel();
    return nivel == NivelUsuario.premium;
  }
  // FIN: esPremium

  // INICIO: conversores string <-> enum
  /// Convierte un string (del backend o cache) al enum correspondiente.
  /// Cualquier valor no reconocido cae en `NivelUsuario.tecnico`.
  NivelUsuario nivelDesdeString(String s) {
    switch (s.trim().toLowerCase()) {
      case 'distribuidor':
        return NivelUsuario.distribuidor;
      case 'premium':
        return NivelUsuario.premium;
      case 'tecnico':
      case 'técnico':
      default:
        return NivelUsuario.tecnico;
    }
  }

  /// Convierte el enum a string canónico (sin tildes, minúsculas).
  String nivelAString(NivelUsuario n) {
    switch (n) {
      case NivelUsuario.tecnico:
        return 'tecnico';
      case NivelUsuario.distribuidor:
        return 'distribuidor';
      case NivelUsuario.premium:
        return 'premium';
    }
  }
  // FIN: conversores string <-> enum
}
// FIN: clase NivelUsuarioServicio
// FIN: archivo nivel_usuario_servicio.dart
