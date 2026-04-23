// INICIO ARCHIVO PERFIL USUARIO SERVICE
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'perfil_usuario_model.dart';

/// Servicio para gestionar la persistencia del perfil de usuario en Rio
/// Combina el uso de SharedPreferences para acceso rápido y Firebase para sincronización
class PerfilUsuarioService {
  // Llaves compatibles con el registro inicial de Rio
  static const String _keyPerfil = 'perfil_usuario_data_json';
  static const String _keyNombreUsuario = 'nombre_usuario';
  static const String _keyCelularUsuario = 'celular_usuario';
  static const String _keyTipoProfesional = 'tipo_profesional';
  static const String _keyLogoTaller = 'logo_taller_url_rio';

  // Instancias de Firebase
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Obtiene el perfil completo del usuario
  static Future<PerfilUsuario?> obtenerPerfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final perfilData = prefs.getString(_keyPerfil);
      
      if (perfilData != null) {
        final Map<String, dynamic> perfilMap = json.decode(perfilData);
        return PerfilUsuario.fromMap(perfilMap);
      }
      
      // Si no existe el JSON, intentar construirlo desde llaves individuales de Rio
      return _crearPerfilDesdeLlavesExistentes(prefs);
    } catch (e) {
      debugPrint('Error al obtener perfil en Rio: $e');
      return null;
    }
  }

  /// Guarda el perfil completo y sincroniza con Firebase si es posible
  static Future<bool> guardarPerfil(PerfilUsuario perfil) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Actualizar llaves principales de Rio para mantener compatibilidad
      await prefs.setString(_keyNombreUsuario, perfil.nombreCompleto);
      await prefs.setString(_keyCelularUsuario, perfil.telefono);
      if (perfil.tipoProfesional != null) {
        await prefs.setString(_keyTipoProfesional, perfil.tipoProfesional!);
      }
      
      // Guardar el objeto completo como JSON
      final perfilJson = json.encode(perfil.toMap());
      await prefs.setString(_keyPerfil, perfilJson);
      
      // Intentar sincronizar con Firebase (si el usuario está autenticado)
      await _sincronizarConFirebase(perfil);
      
      return true;
    } catch (e) {
      debugPrint('Error al guardar perfil en Rio: $e');
      return false;
    }
  }

  /// Envía los datos del perfil a la colección de usuarios en Firebase
  static Future<void> _sincronizarConFirebase(PerfilUsuario perfil) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('usuarios_rio')
            .doc(user.uid)
            .set(perfil.toMap(), SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Error de sincronización Firebase: $e');
    }
  }

  /// Crea un perfil base usando los datos del registro inicial de Rio
  static PerfilUsuario _crearPerfilDesdeLlavesExistentes(SharedPreferences prefs) {
    return PerfilUsuario(
      nombreCompleto: prefs.getString(_keyNombreUsuario) ?? 'Usuario Rio',
      email: '', // No colectado inicialmente en Rio
      telefono: prefs.getString(_keyCelularUsuario) ?? '',
      tipoProfesional: prefs.getString(_keyTipoProfesional),
      nombreTaller: 'Mi Empresa',
      direccionTaller: '',
      telefonoTaller: '',
      emailTaller: '',
      sitioWebTaller: '',
      ruc: '',
      razonSocial: '',
      direccionFiscal: '',
      terminosCondiciones: '',
      notasCotizacion: '',
      modoOscuro: false,
      idioma: 'Español',
      notificacionesActivas: true,
      temaPersonalizado: 'rio_blue',
      cotizacionesGeneradas: 0,
      proyectosCompletados: 0,
      fechaRegistro: DateTime.now(),
    );
  }

  /// Actualiza campos específicos del perfil sin sobrescribir todo
  static Future<bool> actualizarPerfil({
    String? nombreCompleto,
    String? email,
    String? telefono,
    String? fotoPerfil,
    String? tipoProfesional,
    String? nombreTaller,
    String? logoTaller,
    String? direccionTaller,
    String? telefonoTaller,
    String? emailTaller,
    String? sitioWebTaller,
    String? ruc,
    String? razonSocial,
    String? direccionFiscal,
    String? terminosCondiciones,
    String? notasCotizacion,
    bool? modoOscuro,
    String? idioma,
  }) async {
    try {
      final perfilActual = await obtenerPerfil() ?? 
          _crearPerfilDesdeLlavesExistentes(await SharedPreferences.getInstance());
      
      final perfilActualizado = perfilActual.copyWith(
        nombreCompleto: nombreCompleto,
        email: email,
        telefono: telefono,
        fotoPerfil: fotoPerfil,
        tipoProfesional: tipoProfesional,
        nombreTaller: nombreTaller,
        logoTaller: logoTaller,
        direccionTaller: direccionTaller,
        telefonoTaller: telefonoTaller,
        emailTaller: emailTaller,
        sitioWebTaller: sitioWebTaller,
        ruc: ruc,
        razonSocial: razonSocial,
        direccionFiscal: direccionFiscal,
        terminosCondiciones: terminosCondiciones,
        notasCotizacion: notasCotizacion,
        modoOscuro: modoOscuro,
        idioma: idioma,
        ultimaActividad: DateTime.now(),
      );
      
      return await guardarPerfil(perfilActualizado);
    } catch (e) {
      debugPrint('Error al actualizar perfil parcial: $e');
      return false;
    }
  }

  /// Recupera el nombre guardado para saludos rápidos
  static Future<String> obtenerNombreRapido() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNombreUsuario) ?? 'Usuario';
  }
}
// FIN ARCHIVO PERFIL USUARIO SERVICE
