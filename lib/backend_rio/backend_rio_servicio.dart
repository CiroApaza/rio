// INICIO: archivo backend_rio_servicio.dart
// Servicio singleton para interactuar con el API PHP de Rio Decoration.
// Replica el patrón action= / token del sistema ASOLVSA hermano.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// INICIO: excepción propia del backend Rio
/// Excepción lanzada cuando el backend Rio responde con ok:false
/// o cuando la comunicación HTTP falla de forma irrecuperable.
class ExcepcionBackendRio implements Exception {
  final String mensaje;
  final int? codigoHttp;
  final String? accion;

  ExcepcionBackendRio(this.mensaje, {this.codigoHttp, this.accion});

  @override
  String toString() =>
      'ExcepcionBackendRio(accion: $accion, codigo: $codigoHttp, mensaje: $mensaje)';
}
// FIN: excepción propia del backend Rio

// INICIO: clase BackendRioServicio
/// Encapsula TODAS las llamadas al API único de Rio Decoration.
/// Uso: `BackendRioServicio.instancia.listarProductos()`.
class BackendRioServicio {
  // INICIO: constantes de configuración
  /// URL base única del backend PHP.
  static const String urlBase =
      'https://www.riodecoration.com/app/backend/api.php';

  /// Clave de SharedPreferences donde se persiste el token de sesión.
  static const String _keyToken = 'rio_token_sesion';

  /// Timeout para peticiones normales.
  static const Duration _timeoutNormal = Duration(seconds: 15);

  /// Timeout más generoso para subidas de archivos (PDF).
  static const Duration _timeoutSubida = Duration(seconds: 60);
  // FIN: constantes de configuración

  // INICIO: singleton
  BackendRioServicio._interno();
  static final BackendRioServicio _instancia = BackendRioServicio._interno();
  static BackendRioServicio get instancia => _instancia;
  // FIN: singleton

  // INICIO: gestión del token de sesión
  /// Lee el token guardado en SharedPreferences. Null si no hay sesión.
  Future<String?> obtenerToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// Guarda el token de sesión (tras login o registro exitoso).
  Future<void> guardarToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  /// Elimina el token (logout).
  Future<void> limpiarToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
  }
  // FIN: gestión del token de sesión

  // INICIO: método genérico llamar()
  /// Punto único de salida hacia el backend. Todos los métodos
  /// específicos lo reutilizan. Si `files` está presente se usa
  /// multipart; de lo contrario se envía application/x-www-form-urlencoded.
  Future<Map<String, dynamic>> llamar({
    required String action,
    Map<String, dynamic>? body,
    Map<String, String>? files,
  }) async {
    // INICIO: armado de campos comunes
    final Map<String, String> campos = <String, String>{
      'action': action,
    };
    final String? token = await obtenerToken();
    if (token != null && token.isNotEmpty) {
      campos['token'] = token;
    }
    if (body != null) {
      body.forEach((clave, valor) {
        if (valor == null) return;
        // Serializamos mapas/listas como JSON, el resto como string plano.
        if (valor is Map || valor is List) {
          campos[clave] = jsonEncode(valor);
        } else {
          campos[clave] = valor.toString();
        }
      });
    }
    // FIN: armado de campos comunes

    try {
      http.Response respuesta;

      // INICIO: elección multipart vs form-urlencoded
      if (files != null && files.isNotEmpty) {
        final request = http.MultipartRequest('POST', Uri.parse(urlBase));
        request.fields.addAll(campos);
        for (final entrada in files.entries) {
          final archivo = File(entrada.value);
          if (!await archivo.exists()) {
            throw ExcepcionBackendRio(
              'Archivo no existe: ${entrada.value}',
              accion: action,
            );
          }
          request.files.add(
            await http.MultipartFile.fromPath(entrada.key, entrada.value),
          );
        }
        final streamed = await request.send().timeout(_timeoutSubida);
        respuesta = await http.Response.fromStream(streamed);
      } else {
        respuesta = await http
            .post(Uri.parse(urlBase), body: campos)
            .timeout(_timeoutNormal);
      }
      // FIN: elección multipart vs form-urlencoded

      _logDebug(
        'Rio API [$action] -> HTTP ${respuesta.statusCode} '
        'body: ${_recortar(respuesta.body)}',
      );

      if (respuesta.statusCode < 200 || respuesta.statusCode >= 300) {
        throw ExcepcionBackendRio(
          'HTTP ${respuesta.statusCode}',
          codigoHttp: respuesta.statusCode,
          accion: action,
        );
      }

      // INICIO: parseo del JSON
      Map<String, dynamic> json;
      try {
        final decodificado = jsonDecode(respuesta.body);
        if (decodificado is! Map<String, dynamic>) {
          throw ExcepcionBackendRio(
            'Respuesta no es un objeto JSON',
            accion: action,
          );
        }
        json = decodificado;
      } catch (e) {
        throw ExcepcionBackendRio(
          'JSON inválido del servidor: $e',
          accion: action,
        );
      }
      // FIN: parseo del JSON

      // INICIO: validación ok:false
      final bool ok = json['ok'] == true;
      if (!ok) {
        final String mensaje =
            (json['mensaje'] ?? json['error'] ?? 'Error desconocido')
                .toString();
        throw ExcepcionBackendRio(mensaje, accion: action);
      }
      // FIN: validación ok:false

      return json;
    } on TimeoutException {
      throw ExcepcionBackendRio(
        'Tiempo de espera agotado',
        accion: action,
      );
    } on SocketException catch (e) {
      throw ExcepcionBackendRio(
        'Sin conexión: ${e.message}',
        accion: action,
      );
    } on ExcepcionBackendRio {
      rethrow;
    } catch (e) {
      throw ExcepcionBackendRio(
        'Error inesperado: $e',
        accion: action,
      );
    }
  }
  // FIN: método genérico llamar()

  // INICIO: loginAdmin
  /// Login del panel administrativo mediante clave maestra.
  Future<Map<String, dynamic>> loginAdmin(String clave) async {
    final respuesta = await llamar(
      action: 'login_admin',
      body: {'clave': clave},
    );
    final String? token = _extraerToken(respuesta);
    if (token != null && token.isNotEmpty) {
      await guardarToken(token);
    }
    return respuesta;
  }
  // FIN: loginAdmin

  // INICIO: registrarTecnico
  /// Registra un técnico nuevo en el backend.
  Future<Map<String, dynamic>> registrarTecnico({
    required String celular,
    required String nombre,
    required String ciudad,
    required String region,
    required Map<dynamic, dynamic> dispositivoInfo,
  }) async {
    final respuesta = await llamar(
      action: 'registrar_tecnico',
      body: {
        'celular': celular,
        'nombre': nombre,
        'ciudad': ciudad,
        'region': region,
        'dispositivo': dispositivoInfo,
      },
    );
    final String? token = _extraerToken(respuesta);
    if (token != null && token.isNotEmpty) {
      await guardarToken(token);
    }
    return respuesta;
  }
  // FIN: registrarTecnico

  // INICIO: asegurarSesion
  /// Si no hay token guardado pero el técnico ya completó su registro
  /// local, lo re-registra automáticamente en el backend para obtener
  /// un token nuevo. Es necesario porque hubo un bug previo donde
  /// `registrar_tecnico` no guardaba el token (se buscaba en raíz, pero
  /// el backend lo devuelve dentro de `data`). Este método "rescata" a
  /// los usuarios que quedaron sin token por ese bug.
  ///
  /// Devuelve true si al final hay un token válido en SharedPreferences.
  Future<bool> asegurarSesion() async {
    final tokenActual = await obtenerToken();
    if (tokenActual != null && tokenActual.isNotEmpty) return true;

    final prefs = await SharedPreferences.getInstance();
    final bool registroCompletado =
        prefs.getBool('registro_completado') ?? false;
    if (!registroCompletado) return false;

    final String celular = prefs.getString('celular_usuario') ?? '';
    final String nombre = prefs.getString('nombre_usuario') ?? '';
    final String ciudad = prefs.getString('ciudad_usuario') ?? '';
    final String region = prefs.getString('region_usuario') ?? '';
    final String tipoProf = prefs.getString('tipo_profesional') ?? '';
    final String intencion =
        prefs.getString('intencion_rol_usuario') ?? 'tecnico';
    if (celular.isEmpty || nombre.isEmpty) return false;

    try {
      await registrarTecnico(
        celular: celular,
        nombre: nombre,
        ciudad: ciudad,
        region: region,
        dispositivoInfo: <String, String>{
          'tipo_profesional': tipoProf,
          'intencion_rol': intencion,
          'origen': 'auto_rescate_sesion',
        },
      );
      final t = await obtenerToken();
      return t != null && t.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
  // FIN: asegurarSesion

  // INICIO: _extraerToken
  /// El backend Rio devuelve el token DENTRO de `data.token`, no en la
  /// raíz. Esta función chequea ambos lados por compatibilidad y para
  /// robustez en caso de que el backend cambie el envoltorio en el futuro.
  String? _extraerToken(Map<String, dynamic> respuesta) {
    final tokenRaiz = respuesta['token'];
    if (tokenRaiz != null && tokenRaiz.toString().isNotEmpty) {
      return tokenRaiz.toString();
    }
    final data = respuesta['data'];
    if (data is Map && data['token'] != null) {
      final t = data['token'].toString();
      if (t.isNotEmpty) return t;
    }
    return null;
  }
  // FIN: _extraerToken

  // INICIO: validarToken
  /// Valida contra el backend que el token recibido sigue vigente.
  Future<Map<String, dynamic>> validarToken(String token) async {
    return llamar(
      action: 'validar_token',
      body: {'token_consulta': token},
    );
  }
  // FIN: validarToken

  // INICIO: listarProductos
  /// Lista productos del catálogo. Si tenantId es null se usa el
  /// tenant implícito del token.
  Future<Map<String, dynamic>> listarProductos({int? tenantId}) async {
    return llamar(
      action: 'listar_productos',
      body: tenantId != null ? {'tenant_id': tenantId} : null,
    );
  }
  // FIN: listarProductos

  // INICIO: sincronizarCatalogo
  /// Pide al backend el catálogo completo listo para guardar en cache.
  Future<Map<String, dynamic>> sincronizarCatalogo() async {
    return llamar(action: 'sincronizar_catalogo');
  }
  // FIN: sincronizarCatalogo

  // INICIO: crearCotizacion
  /// Persiste una cotización en el servidor.
  Future<Map<String, dynamic>> crearCotizacion(
    Map<dynamic, dynamic> payload,
  ) async {
    return llamar(
      action: 'crear_cotizacion',
      body: {'cotizacion': payload},
    );
  }
  // FIN: crearCotizacion

  // INICIO: subirPdfCotizacion
  /// Sube el PDF generado de una cotización al backend.
  Future<Map<String, dynamic>> subirPdfCotizacion(
    String rutaLocalPdf,
    String numeroCotizacion,
  ) async {
    return llamar(
      action: 'subir_pdf',
      body: {'numero_cotizacion': numeroCotizacion},
      files: {'pdf': rutaLocalPdf},
    );
  }
  // FIN: subirPdfCotizacion

  // INICIO: registrarEvento
  /// Analytics: registra un evento (pantalla vista, acción de usuario, etc.).
  Future<Map<String, dynamic>> registrarEvento({
    required String pantalla,
    required String accion,
    Map<dynamic, dynamic>? metadata,
  }) async {
    return llamar(
      action: 'registrar_evento',
      body: {
        'pantalla': pantalla,
        'accion_evento': accion,
        if (metadata != null) 'metadata': metadata,
      },
    );
  }
  // FIN: registrarEvento

  // INICIO: utilitarios privados
  void _logDebug(String mensaje) {
    if (kDebugMode) {
      // ignore: avoid_print
      print(mensaje);
    }
  }

  String _recortar(String texto, {int max = 400}) {
    if (texto.length <= max) return texto;
    return '${texto.substring(0, max)}...[+${texto.length - max}]';
  }
  // FIN: utilitarios privados
}
// FIN: clase BackendRioServicio
// FIN: archivo backend_rio_servicio.dart
