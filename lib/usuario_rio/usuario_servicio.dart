// INICIO: archivo usuario_servicio.dart
// Servicio singleton del usuario actual: refresca el rol desde el backend
// al abrir la app y avisa via ChangeNotifier cuando cambia.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../backend_rio/backend_rio_servicio.dart';
import 'usuario_actual.dart';

// INICIO: clase UsuarioServicio
class UsuarioServicio extends ChangeNotifier {
  // INICIO: claves de SharedPreferences
  static const String _kPerfilCache = 'usuario_perfil_cache_json';
  static const String _kNivelActual = 'usuario_nivel_actual';
  static const String _kTenantId = 'usuario_tenant_id';
  // FIN: claves de SharedPreferences

  // INICIO: singleton
  UsuarioServicio._interno();
  static final UsuarioServicio _instancia = UsuarioServicio._interno();
  static UsuarioServicio get instancia => _instancia;
  // FIN: singleton

  // INICIO: estado
  UsuarioActual? _actual;
  String? _ultimoError;
  // FIN: estado

  // INICIO: getters publicos
  UsuarioActual? get actual => _actual;
  String? get ultimoError => _ultimoError;
  bool get esDistribuidor => _actual?.esDistribuidor ?? false;
  bool get esPremium => _actual?.esPremium ?? false;
  bool get puedeEditar => _actual?.puedeEditar ?? false;
  /// True si el backend nos confirmo (en _actual) que el usuario esta
  /// bloqueado (activo=false). Si _actual es null devolvemos false para
  /// no romper el flujo de arranque cuando todavia no hay perfil cargado.
  bool get bloqueado => _actual != null && !_actual!.activo;
  void limpiarUltimoError() {
    _ultimoError = null;
  }
  // FIN: getters publicos

  // INICIO: cargarDesdeCache
  /// Lee el perfil desde SharedPreferences para tener algo que mostrar
  /// inmediatamente al arrancar la app (antes de que llegue la respuesta
  /// fresca del backend).
  Future<void> cargarDesdeCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPerfilCache);
      if (raw == null || raw.isEmpty) return;
      final mapa = jsonDecode(raw);
      if (mapa is Map<String, dynamic>) {
        _actual = UsuarioActual.fromCacheJson(mapa);
        notifyListeners();
      }
    } catch (_) {
      // Cache corrupto: ignorar.
    }
  }
  // FIN: cargarDesdeCache

  // INICIO: refrescarPerfil
  /// Pide al backend el perfil actual del usuario y guarda en cache.
  /// Devuelve true si exito, false si fallo (el motivo queda en ultimoError).
  Future<bool> refrescarPerfil() async {
    try {
      final respuesta = await BackendRioServicio.instancia
          .llamar(action: 'usuario_info');
      final dynamic data = respuesta['data'] ?? respuesta;
      if (data is! Map) {
        _ultimoError = 'Respuesta de backend invalida';
        return false;
      }
      final perfil = UsuarioActual.fromJson(Map<String, dynamic>.from(data));
      _actual = perfil;
      _ultimoError = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPerfilCache, jsonEncode(perfil.toJson()));
      await prefs.setString(_kNivelActual, perfil.nivel);
      await prefs.setInt(_kTenantId, perfil.tenantId);

      notifyListeners();
      return true;
    } catch (e) {
      _ultimoError = e.toString();
      return false;
    }
  }
  // FIN: refrescarPerfil
}
// FIN: clase UsuarioServicio
// FIN: archivo usuario_servicio.dart
