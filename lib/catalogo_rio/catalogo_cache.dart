// INICIO: archivo catalogo_cache.dart
// Persistencia local del catálogo Rio en SharedPreferences.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'producto_modelo.dart';

// INICIO: clase CatalogoCache
/// Guarda y recupera el catálogo en SharedPreferences con un
/// timestamp asociado, para permitir invalidación por antigüedad.
class CatalogoCache {
  // INICIO: constantes
  static const String _keyCatalogo = 'rio_cache_catalogo';
  static const String _keyTimestamp = 'rio_cache_catalogo_ts';
  // FIN: constantes

  // INICIO: guardar
  /// Persiste la lista completa y refresca el timestamp a "ahora".
  Future<void> guardar(List<Producto> productos) async {
    final prefs = await SharedPreferences.getInstance();
    final lista = productos.map((p) => p.toJson()).toList();
    await prefs.setString(_keyCatalogo, jsonEncode(lista));
    await prefs.setInt(
      _keyTimestamp,
      DateTime.now().millisecondsSinceEpoch,
    );
  }
  // FIN: guardar

  // INICIO: cargar
  /// Devuelve la lista previamente guardada, o lista vacía si no hay.
  Future<List<Producto>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCatalogo);
    if (raw == null || raw.isEmpty) return <Producto>[];
    try {
      final decodificado = jsonDecode(raw);
      if (decodificado is! List) return <Producto>[];
      return decodificado
          .whereType<Map<String, dynamic>>()
          .map(Producto.fromJson)
          .toList();
    } catch (_) {
      // Cache corrupto: lo descartamos silenciosamente.
      return <Producto>[];
    }
  }
  // FIN: cargar

  // INICIO: tieneVigencia
  /// Devuelve true si hay cache y su antigüedad es menor o igual
  /// a [maxEdad]. Devuelve false si no hay cache.
  Future<bool> tieneVigencia(Duration maxEdad) async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getInt(_keyTimestamp);
    if (ts == null) return false;
    final edad = DateTime.now().millisecondsSinceEpoch - ts;
    return edad <= maxEdad.inMilliseconds;
  }
  // FIN: tieneVigencia

  // INICIO: limpiar
  Future<void> limpiar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCatalogo);
    await prefs.remove(_keyTimestamp);
  }
  // FIN: limpiar
}
// FIN: clase CatalogoCache
// FIN: archivo catalogo_cache.dart
