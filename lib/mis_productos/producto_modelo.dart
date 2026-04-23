// INICIO: archivo producto_modelo.dart
// Modelo de Producto del catalogo Rio. Tolerante a tipos del backend PHP
// (todo viene como string aunque en MySQL sea int/decimal).

// INICIO: clase Producto
class Producto {
  final int id;
  final int tenantId;
  final String codigo;
  final String descripcion;
  final String marca;
  final String unidadMedida;
  final int stock;
  final double costo;
  final double precioVenta;
  final String imagenUrl;
  final bool activo;

  const Producto({
    required this.id,
    required this.tenantId,
    required this.codigo,
    required this.descripcion,
    required this.marca,
    required this.unidadMedida,
    required this.stock,
    required this.costo,
    required this.precioVenta,
    required this.imagenUrl,
    required this.activo,
  });
  // FIN: campos y constructor

  // INICIO: fromJson tolerante
  factory Producto.fromJson(Map<String, dynamic> j) => Producto(
        id: _toInt(j['id']),
        tenantId: _toInt(j['tenant_id']),
        codigo: (j['codigo'] ?? '').toString(),
        descripcion: (j['descripcion'] ?? '').toString(),
        marca: (j['marca'] ?? '').toString(),
        unidadMedida: (j['unidad_medida'] ?? '').toString(),
        stock: _toInt(j['stock']),
        costo: _toDouble(j['costo']),
        precioVenta: _toDouble(j['precio_venta']),
        imagenUrl: (j['imagen_url'] ?? '').toString(),
        activo: _toBool(j['activo']),
      );
  // FIN: fromJson tolerante

  // INICIO: helpers privados de parseo
  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static bool _toBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().toLowerCase();
    return s == '1' || s == 'true' || s == 'si' || s == 'yes';
  }
  // FIN: helpers privados de parseo
}
// FIN: clase Producto
// FIN: archivo producto_modelo.dart
