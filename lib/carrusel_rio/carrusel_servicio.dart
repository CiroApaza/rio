// INICIO: archivo carrusel_servicio.dart
// Singleton que gestiona la descarga, cache y analíticas del carrusel
// de anuncios del Home de Rio Importaciones.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'carrusel_modelo.dart';

// INICIO: clase CarruselServicio
/// Maneja la comunicación con `carrusel/api.php` del hosting Rio:
///   - listar_anuncios (GET/POST)
///   - registrar_vista (POST)
///   - registrar_click (POST)
/// Con fallback a cache en SharedPreferences y a lista hardcodeada.
class CarruselServicio {
  // INICIO: singleton
  CarruselServicio._interno();
  static final CarruselServicio _instancia = CarruselServicio._interno();
  factory CarruselServicio() => _instancia;
  // FIN: singleton

  // INICIO: constantes
  static const String _urlApi =
      'https://www.riodecoration.com/app/carrusel/api.php';
  static const String _keyCache = 'rio_carrusel_cache';
  static const Duration _timeout = Duration(seconds: 10);
  // FIN: constantes

  // INICIO: obtenerAnuncios
  /// Descarga los anuncios activos. Si falla la red, devuelve cache.
  /// Si tampoco hay cache, devuelve una lista hardcodeada de bienvenida.
  Future<List<AnuncioCarrusel>> obtenerAnuncios() async {
    // INICIO: intento de red
    try {
      final uri = Uri.parse('$_urlApi?action=listar_anuncios');
      final resp = await http.get(uri).timeout(_timeout);
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final anuncios = _parsear(resp.body);
        if (anuncios.isNotEmpty) {
          await _guardarCache(resp.body);
          return anuncios.where((a) => a.activo).toList();
        }
      }
    } catch (e) {
      _log('Fallo red carrusel: $e');
    }
    // FIN: intento de red

    // INICIO: fallback cache
    try {
      final prefs = await SharedPreferences.getInstance();
      final bodyCache = prefs.getString(_keyCache);
      if (bodyCache != null && bodyCache.isNotEmpty) {
        final anuncios = _parsear(bodyCache);
        if (anuncios.isNotEmpty) {
          return anuncios.where((a) => a.activo).toList();
        }
      }
    } catch (e) {
      _log('Fallo cache carrusel: $e');
    }
    // FIN: fallback cache

    // INICIO: fallback hardcodeado
    return _anunciosPorDefecto();
    // FIN: fallback hardcodeado
  }
  // FIN: obtenerAnuncios

  // INICIO: registrarVista
  /// Reporta al backend que un anuncio fue visible para el usuario.
  Future<void> registrarVista(String anuncioId) async {
    await _dispararEvento('registrar_vista', anuncioId);
  }
  // FIN: registrarVista

  // INICIO: registrarClick
  /// Reporta al backend que un anuncio fue tocado por el usuario.
  Future<void> registrarClick(String anuncioId) async {
    await _dispararEvento('registrar_click', anuncioId);
  }
  // FIN: registrarClick

  // INICIO: helper interno _dispararEvento
  Future<void> _dispararEvento(String accion, String anuncioId) async {
    try {
      await http
          .post(
            Uri.parse(_urlApi),
            body: <String, String>{
              'action': accion,
              'anuncio_id': anuncioId,
            },
          )
          .timeout(_timeout);
    } catch (e) {
      _log('No se pudo registrar $accion para $anuncioId: $e');
      // Silencioso: las analíticas NO deben romper la UX.
    }
  }
  // FIN: helper interno _dispararEvento

  // INICIO: helper interno _parsear
  /// Acepta tanto `{anuncios: [...]}` como una lista directa `[...]`.
  List<AnuncioCarrusel> _parsear(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      List<dynamic>? listaCruda;
      if (decoded is Map<String, dynamic>) {
        if (decoded['anuncios'] is List) {
          listaCruda = decoded['anuncios'] as List<dynamic>;
        } else if (decoded['data'] is List) {
          listaCruda = decoded['data'] as List<dynamic>;
        }
      } else if (decoded is List) {
        listaCruda = decoded;
      }
      if (listaCruda == null) return <AnuncioCarrusel>[];
      return listaCruda
          .whereType<Map<String, dynamic>>()
          .map(AnuncioCarrusel.fromJson)
          .toList();
    } catch (e) {
      _log('JSON carrusel inválido: $e');
      return <AnuncioCarrusel>[];
    }
  }
  // FIN: helper interno _parsear

  // INICIO: helper interno _guardarCache
  Future<void> _guardarCache(String body) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyCache, body);
    } catch (e) {
      _log('No se pudo guardar cache carrusel: $e');
    }
  }
  // FIN: helper interno _guardarCache

  // INICIO: helper interno _anunciosPorDefecto
  /// Lista de emergencia cuando no hay red ni cache: un único anuncio
  /// institucional que evita que el carrusel aparezca vacío.
  List<AnuncioCarrusel> _anunciosPorDefecto() {
    return const <AnuncioCarrusel>[
      AnuncioCarrusel(
        id: 'bienvenida_rio',
        titulo: 'Bienvenido a Rio Importaciones',
        imagenUrl: 'asset_local:assets/logo.png',
        urlDestino: 'https://www.riodecoration.com',
        activo: true,
      ),
    ];
  }
  // FIN: helper interno _anunciosPorDefecto

  // INICIO: helper interno _log
  void _log(String mensaje) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[CarruselServicio] $mensaje');
    }
  }
  // FIN: helper interno _log
}
// FIN: clase CarruselServicio
// FIN: archivo carrusel_servicio.dart
