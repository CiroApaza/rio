// INICIO ARCHIVO PERFIL USUARIO MODEL
import 'package:flutter/material.dart';

/// Modelo de datos para el perfil de usuario en la aplicación Rio
class PerfilUsuario {
  final String nombreCompleto;
  final String email;
  final String telefono;
  final String? fotoPerfil;
  final String? tipoProfesional; // Campo específico de Rio
  
  // Información de la Empresa / Taller
  final String nombreTaller;
  final String direccionTaller;
  final String telefonoTaller;
  final String emailTaller;
  final String sitioWebTaller;
  final String? logoTaller;
  
  // Información fiscal (para cotizaciones y contratos)
  final String ruc;
  final String razonSocial;
  final String direccionFiscal;
  
  // Configuración de documentos
  final String terminosCondiciones;
  final String notasCotizacion;
  
  // Firma digitalizada (ruta local al archivo)
  final String? firmaTaller;
  
  // Configuración de la aplicación
  final bool modoOscuro;
  final String idioma;
  final bool notificacionesActivas;
  final String temaPersonalizado;
  
  // Estadísticas de uso
  final int cotizacionesGeneradas;
  final int proyectosCompletados;
  final DateTime fechaRegistro;
  final DateTime? ultimaActividad;

  const PerfilUsuario({
    required this.nombreCompleto,
    required this.email,
    required this.telefono,
    this.fotoPerfil,
    this.tipoProfesional,
    required this.nombreTaller,
    required this.direccionTaller,
    required this.telefonoTaller,
    required this.emailTaller,
    required this.sitioWebTaller,
    this.logoTaller,
    required this.ruc,
    required this.razonSocial,
    required this.direccionFiscal,
    required this.terminosCondiciones,
    required this.notasCotizacion,
    this.firmaTaller,
    required this.modoOscuro,
    required this.idioma,
    required this.notificacionesActivas,
    required this.temaPersonalizado,
    required this.cotizacionesGeneradas,
    required this.proyectosCompletados,
    required this.fechaRegistro,
    this.ultimaActividad,
  });

  /// Crea una copia del perfil con campos actualizados
  PerfilUsuario copyWith({
    String? nombreCompleto,
    String? email,
    String? telefono,
    String? fotoPerfil,
    String? tipoProfesional,
    String? nombreTaller,
    String? direccionTaller,
    String? telefonoTaller,
    String? emailTaller,
    String? sitioWebTaller,
    String? logoTaller,
    String? ruc,
    String? razonSocial,
    String? direccionFiscal,
    String? terminosCondiciones,
    String? notasCotizacion,
    String? firmaTaller,
    bool? modoOscuro,
    String? idioma,
    bool? notificacionesActivas,
    String? temaPersonalizado,
    int? cotizacionesGeneradas,
    int? proyectosCompletados,
    DateTime? fechaRegistro,
    DateTime? ultimaActividad,
  }) {
    return PerfilUsuario(
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      fotoPerfil: fotoPerfil ?? this.fotoPerfil,
      tipoProfesional: tipoProfesional ?? this.tipoProfesional,
      nombreTaller: nombreTaller ?? this.nombreTaller,
      direccionTaller: direccionTaller ?? this.direccionTaller,
      telefonoTaller: telefonoTaller ?? this.telefonoTaller,
      emailTaller: emailTaller ?? this.emailTaller,
      sitioWebTaller: sitioWebTaller ?? this.sitioWebTaller,
      logoTaller: logoTaller ?? this.logoTaller,
      ruc: ruc ?? this.ruc,
      razonSocial: razonSocial ?? this.razonSocial,
      direccionFiscal: direccionFiscal ?? this.direccionFiscal,
      terminosCondiciones: terminosCondiciones ?? this.terminosCondiciones,
      notasCotizacion: notasCotizacion ?? this.notasCotizacion,
      firmaTaller: firmaTaller ?? this.firmaTaller,
      modoOscuro: modoOscuro ?? this.modoOscuro,
      idioma: idioma ?? this.idioma,
      notificacionesActivas: notificacionesActivas ?? this.notificacionesActivas,
      temaPersonalizado: temaPersonalizado ?? this.temaPersonalizado,
      cotizacionesGeneradas: cotizacionesGeneradas ?? this.cotizacionesGeneradas,
      proyectosCompletados: proyectosCompletados ?? this.proyectosCompletados,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      ultimaActividad: ultimaActividad ?? this.ultimaActividad,
    );
  }

  /// Convierte el objeto a un Map para SharedPreferences o Firebase
  Map<String, dynamic> toMap() {
    return {
      'nombreCompleto': nombreCompleto,
      'email': email,
      'telefono': telefono,
      'fotoPerfil': fotoPerfil,
      'tipoProfesional': tipoProfesional,
      'nombreTaller': nombreTaller,
      'direccionTaller': direccionTaller,
      'telefonoTaller': telefonoTaller,
      'emailTaller': emailTaller,
      'sitioWebTaller': sitioWebTaller,
      'logoTaller': logoTaller,
      'ruc': ruc,
      'razonSocial': razonSocial,
      'direccionFiscal': direccionFiscal,
      'terminosCondiciones': terminosCondiciones,
      'notasCotizacion': notasCotizacion,
      'firmaTaller': firmaTaller,
      'modoOscuro': modoOscuro,
      'idioma': idioma,
      'notificacionesActivas': notificacionesActivas,
      'temaPersonalizado': temaPersonalizado,
      'cotizacionesGeneradas': cotizacionesGeneradas,
      'proyectosCompletados': proyectosCompletados,
      'fechaRegistro': fechaRegistro.toIso8601String(),
      'ultimaActividad': ultimaActividad?.toIso8601String(),
    };
  }

  /// Crea una instancia desde un Map
  factory PerfilUsuario.fromMap(Map<String, dynamic> map) {
    return PerfilUsuario(
      nombreCompleto: map['nombreCompleto'] ?? '',
      email: map['email'] ?? '',
      telefono: map['telefono'] ?? '',
      fotoPerfil: map['fotoPerfil'],
      tipoProfesional: map['tipoProfesional'],
      nombreTaller: map['nombreTaller'] ?? '',
      direccionTaller: map['direccionTaller'] ?? '',
      telefonoTaller: map['telefonoTaller'] ?? '',
      emailTaller: map['emailTaller'] ?? '',
      sitioWebTaller: map['sitioWebTaller'] ?? '',
      logoTaller: map['logoTaller'],
      ruc: map['ruc'] ?? '',
      razonSocial: map['razonSocial'] ?? '',
      direccionFiscal: map['direccionFiscal'] ?? '',
      terminosCondiciones: map['terminosCondiciones'] ?? '',
      notasCotizacion: map['notasCotizacion'] ?? '',
      firmaTaller: map['firmaTaller'],
      modoOscuro: map['modoOscuro'] ?? false,
      idioma: map['idioma'] ?? 'Español',
      notificacionesActivas: map['notificacionesActivas'] ?? true,
      temaPersonalizado: map['temaPersonalizado'] ?? 'default',
      cotizacionesGeneradas: map['cotizacionesGeneradas'] ?? 0,
      proyectosCompletados: map['proyectosCompletados'] ?? 0,
      fechaRegistro: DateTime.tryParse(map['fechaRegistro'] ?? '') ?? DateTime.now(),
      ultimaActividad: map['ultimaActividad'] != null 
          ? DateTime.tryParse(map['ultimaActividad']) 
          : null,
    );
  }

  /// Calcula el nivel de completitud del perfil
  double get porcentajeCompletitud {
    int camposCompletados = 0;
    int totalCampos = 6; // Nombre, Email, Teléfono, Taller, Dirección Taller, Teléfono Taller

    if (nombreCompleto.isNotEmpty) camposCompletados++;
    if (email.isNotEmpty) camposCompletados++;
    if (telefono.isNotEmpty) camposCompletados++;
    if (nombreTaller.isNotEmpty) camposCompletados++;
    if (direccionTaller.isNotEmpty) camposCompletados++;
    if (telefonoTaller.isNotEmpty) camposCompletados++;

    return camposCompletados / totalCampos;
  }
}

/// Enumeración de las opciones del menú de perfil
enum OpcionPerfil {
  perfil,
  taller,
  misProductos,
  kardex,
  cotizaciones,
  configuracion,
  ayuda,
  sitioWeb,
}

/// Modelo para representar una opción en el menú visual
class OpcionMenuPerfil {
  final OpcionPerfil tipo;
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final Color color;
  final bool disponible;

  const OpcionMenuPerfil({
    required this.tipo,
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
    this.disponible = true,
  });
}

/// Listado de opciones configuradas para el menú de Rio
class OpcionesMenuPerfil {
  static const List<OpcionMenuPerfil> opciones = [
    OpcionMenuPerfil(
      tipo: OpcionPerfil.perfil,
      titulo: 'Mi Perfil',
      subtitulo: 'Gestionar mis datos personales',
      icono: Icons.person,
      color: Colors.blue,
    ),
    OpcionMenuPerfil(
      tipo: OpcionPerfil.taller,
      titulo: 'Mi Empresa',
      subtitulo: 'Datos para cotizaciones',
      icono: Icons.business,
      color: Colors.indigo,
    ),
    // INICIO: opciones de tienda (solo se muestran si puedeEditar)
    OpcionMenuPerfil(
      tipo: OpcionPerfil.misProductos,
      titulo: 'Mis Productos',
      subtitulo: 'Catalogo de tu tienda',
      icono: Icons.inventory_2,
      color: Colors.green,
    ),
    OpcionMenuPerfil(
      tipo: OpcionPerfil.kardex,
      titulo: 'Kardex',
      subtitulo: 'Movimientos de inventario',
      icono: Icons.warehouse,
      color: Colors.teal,
    ),
    // FIN: opciones de tienda
    OpcionMenuPerfil(
      tipo: OpcionPerfil.cotizaciones,
      titulo: 'Cotizaciones',
      subtitulo: 'Historial de cálculos',
      icono: Icons.receipt_long,
      color: Colors.blueAccent,
    ),
    OpcionMenuPerfil(
      tipo: OpcionPerfil.configuracion,
      titulo: 'Configuración',
      subtitulo: 'Ajustes de la aplicación',
      icono: Icons.settings,
      color: Colors.grey,
    ),
    OpcionMenuPerfil(
      tipo: OpcionPerfil.ayuda,
      titulo: 'Soporte Rio',
      subtitulo: 'Ayuda y tutoriales',
      icono: Icons.help,
      color: Colors.blue,
    ),
    // INICIO: rebrand Rio Importaciones
    OpcionMenuPerfil(
      tipo: OpcionPerfil.sitioWeb,
      titulo: 'Web Rio',
      subtitulo: 'Visitar riodecoration.com',
      icono: Icons.language,
      color: Colors.blueAccent,
    ),
    // FIN: rebrand Rio Importaciones
  ];
}
// FIN ARCHIVO PERFIL USUARIO MODEL
