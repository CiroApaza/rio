// INICIO: archivo usuario_actual.dart
// Modelo inmutable del usuario actualmente autenticado en la app Rio.

// INICIO: clase UsuarioActual
class UsuarioActual {
  // INICIO: campos
  final int id;
  final int tenantId;
  final String nombre;
  final String celular;
  final String ciudad;
  final String region;
  final String nivel; // tecnico | distribuidor | premium
  final bool activo;
  final bool esSuperAdmin;
  final String tenantNombre;
  final String tenantPlan;
  final bool tenantActivo;
  // FIN: campos

  // INICIO: constructor
  const UsuarioActual({
    required this.id,
    required this.tenantId,
    required this.nombre,
    required this.celular,
    required this.ciudad,
    required this.region,
    required this.nivel,
    required this.activo,
    required this.esSuperAdmin,
    required this.tenantNombre,
    required this.tenantPlan,
    required this.tenantActivo,
  });
  // FIN: constructor

  // INICIO: getters de conveniencia
  bool get esTecnico => nivel == 'tecnico';
  bool get esDistribuidor => nivel == 'distribuidor';
  bool get esPremium => nivel == 'premium';

  /// True si el usuario tiene permiso de edicion (productos, kardex, etc.).
  /// Nota: esSuperAdmin es flag a nivel TENANT (todos los users de ese
  /// tenant lo heredan), por eso no se usa aca. El super admin trabaja
  /// desde el panel web.
  bool get puedeEditar => esDistribuidor || esPremium;
  // FIN: getters de conveniencia

  // INICIO: fromJson tolerante a tipos del backend PHP
  factory UsuarioActual.fromJson(Map<String, dynamic> json) {
    final usuario = (json['usuario'] is Map)
        ? Map<String, dynamic>.from(json['usuario'] as Map)
        : json;
    final tenant = (json['tenant'] is Map)
        ? Map<String, dynamic>.from(json['tenant'] as Map)
        : <String, dynamic>{};

    return UsuarioActual(
      id: _leerInt(usuario['id']),
      tenantId: _leerInt(usuario['tenant_id']),
      nombre: (usuario['nombre'] ?? '').toString(),
      celular: (usuario['celular'] ?? '').toString(),
      ciudad: (usuario['ciudad'] ?? '').toString(),
      region: (usuario['region'] ?? '').toString(),
      nivel: (usuario['nivel_usuario'] ?? 'tecnico').toString(),
      activo: _leerBool(usuario['activo']),
      esSuperAdmin: _leerBool(tenant['es_super_admin']),
      tenantNombre: (tenant['nombre_comercial'] ?? '').toString(),
      tenantPlan: (tenant['plan_contratado'] ?? 'basico').toString(),
      tenantActivo: _leerBool(tenant['activo']),
    );
  }
  // FIN: fromJson tolerante a tipos del backend PHP

  // INICIO: toJson — para persistir en SharedPreferences
  Map<String, dynamic> toJson() => {
        'id': id,
        'tenant_id': tenantId,
        'nombre': nombre,
        'celular': celular,
        'ciudad': ciudad,
        'region': region,
        'nivel_usuario': nivel,
        'activo': activo,
        'es_super_admin': esSuperAdmin,
        'tenant_nombre': tenantNombre,
        'tenant_plan': tenantPlan,
        'tenant_activo': tenantActivo,
      };

  /// Reconstruccion desde el JSON plano que escribimos en SharedPreferences.
  factory UsuarioActual.fromCacheJson(Map<String, dynamic> j) => UsuarioActual(
        id: _leerInt(j['id']),
        tenantId: _leerInt(j['tenant_id']),
        nombre: (j['nombre'] ?? '').toString(),
        celular: (j['celular'] ?? '').toString(),
        ciudad: (j['ciudad'] ?? '').toString(),
        region: (j['region'] ?? '').toString(),
        nivel: (j['nivel_usuario'] ?? 'tecnico').toString(),
        activo: _leerBool(j['activo']),
        esSuperAdmin: _leerBool(j['es_super_admin']),
        tenantNombre: (j['tenant_nombre'] ?? '').toString(),
        tenantPlan: (j['tenant_plan'] ?? 'basico').toString(),
        tenantActivo: _leerBool(j['tenant_activo']),
      );
  // FIN: toJson — para persistir en SharedPreferences

  // INICIO: helpers privados de parseo
  static int _leerInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static bool _leerBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().toLowerCase();
    return s == 'true' || s == '1' || s == 'si' || s == 'yes';
  }
  // FIN: helpers privados de parseo
}
// FIN: clase UsuarioActual
// FIN: archivo usuario_actual.dart
