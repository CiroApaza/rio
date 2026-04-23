// INICIO: archivo catalogo_servicio.dart
// Servicio singleton de catálogo: orquesta cache + backend.

import 'package:flutter/foundation.dart';

import '../backend_rio/backend_rio_servicio.dart';
import 'catalogo_cache.dart';
import 'producto_modelo.dart';

// INICIO: clase CatalogoServicio
/// Punto único de acceso al catálogo Rio desde la UI.
/// Mezcla cache local de 24h con refresh al backend.
class CatalogoServicio {
  // INICIO: constantes
  /// Tiempo máximo que consideramos "vigente" al cache local.
  static const Duration maxEdadCache = Duration(hours: 24);
  // FIN: constantes

  // INICIO: singleton
  CatalogoServicio._interno();
  static final CatalogoServicio _instancia = CatalogoServicio._interno();
  static CatalogoServicio get instancia => _instancia;
  // FIN: singleton

  // INICIO: dependencias inyectables (vía setters para tests)
  CatalogoCache _cache = CatalogoCache();
  BackendRioServicio _backend = BackendRioServicio.instancia;

  @visibleForTesting
  void configurarDependencias({
    CatalogoCache? cache,
    BackendRioServicio? backend,
  }) {
    if (cache != null) _cache = cache;
    if (backend != null) _backend = backend;
  }
  // FIN: dependencias inyectables

  // INICIO: memoria local para búsquedas rápidas
  List<Producto>? _memoria;
  // FIN: memoria local para búsquedas rápidas

  // INICIO: diagnóstico — guarda el motivo del último fallo de sincronización
  // La UI lo lee para mostrar al usuario por qué no cargaron los precios
  // (ej: 401, sin sesión, timeout, etc.) en vez de mostrar precio 0 mudo.
  String? _ultimoError;
  String? get ultimoError => _ultimoError;
  bool get tieneErrorPendiente =>
      _ultimoError != null && _ultimoError!.isNotEmpty;
  void limpiarUltimoError() => _ultimoError = null;
  // FIN: diagnóstico

  // INICIO: obtenerCatalogo
  /// Si forzarRefresh es false y hay cache válido (<24h), usa cache.
  /// En caso contrario, consulta al backend y actualiza cache.
  Future<List<Producto>> obtenerCatalogo({bool forzarRefresh = false}) async {
    // INICIO: intentar servir desde cache
    if (!forzarRefresh) {
      if (_memoria != null && _memoria!.isNotEmpty) {
        final vigente = await _cache.tieneVigencia(maxEdadCache);
        if (vigente) return _memoria!;
      }
      final vigente = await _cache.tieneVigencia(maxEdadCache);
      if (vigente) {
        final cacheada = await _cache.cargar();
        if (cacheada.isNotEmpty) {
          _memoria = cacheada;
          return cacheada;
        }
      }
    }
    // FIN: intentar servir desde cache

    // INICIO: refresh desde backend
    try {
      // Auto-rescate: si el usuario ya se registró pero quedó sin token
      // (bug previo de extracción), re-registramos para obtener uno nuevo.
      await _backend.asegurarSesion();
      final respuesta = await _backend.sincronizarCatalogo();
      final productos = _extraerProductos(respuesta);
      if (productos.isNotEmpty) {
        await _cache.guardar(productos);
      }
      _memoria = productos;
      _ultimoError = null;
      return productos;
    } catch (e) {
      // Guardamos el motivo para que la UI lo muestre y el usuario sepa
      // qué pasó (no más "precio 0" mudo).
      _ultimoError = e.toString();
      // Fallback: si falla la red intentamos devolver cache aunque
      // esté vencido; es preferible a romper la UI.
      final cacheada = await _cache.cargar();
      if (cacheada.isNotEmpty) {
        _memoria = cacheada;
        return cacheada;
      }
      rethrow;
    }
    // FIN: refresh desde backend
  }
  // FIN: obtenerCatalogo

  // INICIO: buscarPorCodigo
  /// Si el catálogo no se puede obtener (sin sesión, sin red, etc.)
  /// devuelve null en vez de reventar. El motivo del fallo queda en
  /// `ultimoError` para que la UI lo muestre.
  Future<Producto?> buscarPorCodigo(String codigo) async {
    List<Producto> productos;
    try {
      productos = await obtenerCatalogo();
    } catch (_) {
      return null;
    }
    final clave = codigo.trim().toLowerCase();
    for (final p in productos) {
      if (p.codigo.toLowerCase() == clave) return p;
    }
    return null;
  }
  // FIN: buscarPorCodigo

  // INICIO: buscarPorTexto
  /// Busca por código o descripción, case-insensitive.
  Future<List<Producto>> buscarPorTexto(String query) async {
    final productos = await obtenerCatalogo();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return productos;
    return productos.where((p) {
      final codigo = p.codigo.toLowerCase();
      final descripcion = p.descripcion.toLowerCase();
      return codigo.contains(q) || descripcion.contains(q);
    }).toList();
  }
  // FIN: buscarPorTexto

  // INICIO: limpiarCache
  Future<void> limpiarCache() async {
    _memoria = null;
    await _cache.limpiar();
  }
  // FIN: limpiarCache

  // INICIO: utilitario privado
  /// Convierte la respuesta JSON del backend en `List<Producto>`.
  /// El wrapper del backend Rio es `{ok, data, error}` y dentro de
  /// `data` suele venir otro objeto `{productos:[...]}`.
  /// Aceptamos también formatos alternativos: lista al root, `data`
  /// directamente como lista, o la clave `catalogo`.
  List<Producto> _extraerProductos(Map<String, dynamic> respuesta) {
    // Si data es un Map ({productos: [...]}), bajamos un nivel.
    Map<String, dynamic> origen = respuesta;
    final dynamic data = respuesta['data'];
    if (data is Map<String, dynamic>) origen = data;

    final dynamic contenido = origen['productos'] ??
        origen['catalogo'] ??
        origen['items'] ??
        (respuesta['data'] is List ? respuesta['data'] : null) ??
        respuesta;
    if (contenido is List) {
      return contenido
          .whereType<Map<String, dynamic>>()
          .map(Producto.fromJson)
          .toList();
    }
    return <Producto>[];
  }
  // FIN: utilitario privado
}
// FIN: clase CatalogoServicio
// FIN: archivo catalogo_servicio.dart
