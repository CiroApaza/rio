// INICIO: archivo producto_modelo.dart
// Modelo de dominio del producto del catálogo Rio.

// INICIO: clase Producto
/// Representa un producto del catálogo Rio Importaciones.
class Producto {
  // INICIO: campos
  final String codigo;
  final String descripcion;
  final String marca;
  final String unidadMedida;
  final int stock;
  final double costo;
  final double precioVenta;
  final String imagenUrl;
  // FIN: campos

  // INICIO: constructor
  const Producto({
    required this.codigo,
    required this.descripcion,
    required this.marca,
    required this.unidadMedida,
    required this.stock,
    required this.costo,
    required this.precioVenta,
    required this.imagenUrl,
  });
  // FIN: constructor

  // INICIO: fromJson
  /// Construye un Producto a partir del JSON enviado por el backend.
  /// Es tolerante con tipos (int/double/string) para no romper por
  /// casts del servidor PHP.
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      codigo: (json['codigo'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? '').toString(),
      marca: (json['marca'] ?? '').toString(),
      unidadMedida: (json['unidad_medida'] ?? json['unidadMedida'] ?? '')
          .toString(),
      stock: _leerInt(json['stock']),
      costo: _leerDouble(json['costo']),
      precioVenta:
          _leerDouble(json['precio_venta'] ?? json['precioVenta']),
      imagenUrl:
          (json['imagen_url'] ?? json['imagenUrl'] ?? '').toString(),
    );
  }
  // FIN: fromJson

  // INICIO: toJson
  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'descripcion': descripcion,
      'marca': marca,
      'unidad_medida': unidadMedida,
      'stock': stock,
      'costo': costo,
      'precio_venta': precioVenta,
      'imagen_url': imagenUrl,
    };
  }
  // FIN: toJson

  // INICIO: copyWith
  Producto copyWith({
    String? codigo,
    String? descripcion,
    String? marca,
    String? unidadMedida,
    int? stock,
    double? costo,
    double? precioVenta,
    String? imagenUrl,
  }) {
    return Producto(
      codigo: codigo ?? this.codigo,
      descripcion: descripcion ?? this.descripcion,
      marca: marca ?? this.marca,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      stock: stock ?? this.stock,
      costo: costo ?? this.costo,
      precioVenta: precioVenta ?? this.precioVenta,
      imagenUrl: imagenUrl ?? this.imagenUrl,
    );
  }
  // FIN: copyWith

  // INICIO: helpers privados de parseo
  static int _leerInt(dynamic valor) {
    if (valor == null) return 0;
    if (valor is int) return valor;
    if (valor is double) return valor.toInt();
    return int.tryParse(valor.toString()) ?? 0;
  }

  static double _leerDouble(dynamic valor) {
    if (valor == null) return 0.0;
    if (valor is double) return valor;
    if (valor is int) return valor.toDouble();
    return double.tryParse(valor.toString()) ?? 0.0;
  }
  // FIN: helpers privados de parseo
}
// FIN: clase Producto
// FIN: archivo producto_modelo.dart
