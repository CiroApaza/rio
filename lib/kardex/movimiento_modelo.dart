// INICIO: archivo movimiento_modelo.dart
// Modelo de Movimiento de stock (kardex). Espeja la tabla
// movimientos_stock del backend MySQL.

// INICIO: enum TipoMovimiento
enum TipoMovimiento { entrada, salida, ajuste, merma }

extension TipoMovimientoX on TipoMovimiento {
  String get codigo {
    switch (this) {
      case TipoMovimiento.entrada:
        return 'entrada';
      case TipoMovimiento.salida:
        return 'salida';
      case TipoMovimiento.ajuste:
        return 'ajuste';
      case TipoMovimiento.merma:
        return 'merma';
    }
  }

  String get etiqueta {
    switch (this) {
      case TipoMovimiento.entrada:
        return 'Entrada';
      case TipoMovimiento.salida:
        return 'Salida';
      case TipoMovimiento.ajuste:
        return 'Ajuste';
      case TipoMovimiento.merma:
        return 'Merma';
    }
  }

  static TipoMovimiento desdeCodigo(String? c) {
    switch ((c ?? '').toLowerCase()) {
      case 'entrada':
        return TipoMovimiento.entrada;
      case 'salida':
        return TipoMovimiento.salida;
      case 'ajuste':
        return TipoMovimiento.ajuste;
      case 'merma':
        return TipoMovimiento.merma;
      default:
        return TipoMovimiento.ajuste;
    }
  }
}
// FIN: enum TipoMovimiento

// INICIO: clase MovimientoStock
class MovimientoStock {
  final int id;
  final int productoId;
  final String productoCodigo;
  final String productoDescripcion;
  final int usuarioId;
  final String usuarioNombre;
  final TipoMovimiento tipo;
  final int cantidad;
  final int stockAnterior;
  final int stockResultante;
  final String motivo;
  final String referenciaDoc;
  final DateTime? creadoEn;

  const MovimientoStock({
    required this.id,
    required this.productoId,
    required this.productoCodigo,
    required this.productoDescripcion,
    required this.usuarioId,
    required this.usuarioNombre,
    required this.tipo,
    required this.cantidad,
    required this.stockAnterior,
    required this.stockResultante,
    required this.motivo,
    required this.referenciaDoc,
    required this.creadoEn,
  });

  factory MovimientoStock.fromJson(Map<String, dynamic> j) => MovimientoStock(
        id: _toInt(j['id']),
        productoId: _toInt(j['producto_id']),
        productoCodigo: (j['producto_codigo'] ?? j['codigo'] ?? '').toString(),
        productoDescripcion:
            (j['producto_descripcion'] ?? j['descripcion'] ?? '').toString(),
        usuarioId: _toInt(j['usuario_id']),
        usuarioNombre: (j['usuario_nombre'] ?? '').toString(),
        tipo: TipoMovimientoX.desdeCodigo(j['tipo']?.toString()),
        cantidad: _toInt(j['cantidad']),
        stockAnterior: _toInt(j['stock_anterior']),
        stockResultante: _toInt(j['stock_resultante']),
        motivo: (j['motivo'] ?? '').toString(),
        referenciaDoc: (j['referencia_doc'] ?? '').toString(),
        creadoEn: _parseFecha(j['creado_en']),
      );

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static DateTime? _parseFecha(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }
}
// FIN: clase MovimientoStock
// FIN: archivo movimiento_modelo.dart
