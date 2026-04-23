// INICIO: archivo kardex_servicio.dart
// Wrapper sobre BackendRioServicio para los endpoints de kardex
// (movimientos de stock).

import '../backend_rio/backend_rio_servicio.dart';
import 'movimiento_modelo.dart';

// INICIO: clase ResumenProductoKardex
/// Producto + stock actual + datos del ultimo movimiento.
class ResumenProductoKardex {
  final int id;
  final String codigo;
  final String descripcion;
  final String unidadMedida;
  final int stock;
  final DateTime? ultimoMovimientoFecha;
  final TipoMovimiento? ultimoMovimientoTipo;

  const ResumenProductoKardex({
    required this.id,
    required this.codigo,
    required this.descripcion,
    required this.unidadMedida,
    required this.stock,
    required this.ultimoMovimientoFecha,
    required this.ultimoMovimientoTipo,
  });

  factory ResumenProductoKardex.fromJson(Map<String, dynamic> j) =>
      ResumenProductoKardex(
        id: int.tryParse((j['id'] ?? '0').toString()) ?? 0,
        codigo: (j['codigo'] ?? '').toString(),
        descripcion: (j['descripcion'] ?? '').toString(),
        unidadMedida: (j['unidad_medida'] ?? '').toString(),
        stock: int.tryParse((j['stock'] ?? '0').toString()) ?? 0,
        ultimoMovimientoFecha: j['ultimo_movimiento_fecha'] == null
            ? null
            : DateTime.tryParse(j['ultimo_movimiento_fecha'].toString()),
        ultimoMovimientoTipo: j['ultimo_movimiento_tipo'] == null
            ? null
            : TipoMovimientoX.desdeCodigo(
                j['ultimo_movimiento_tipo'].toString(),
              ),
      );
}
// FIN: clase ResumenProductoKardex

// INICIO: clase KardexServicio
class KardexServicio {
  KardexServicio._interno();
  static final KardexServicio _instancia = KardexServicio._interno();
  static KardexServicio get instancia => _instancia;

  final BackendRioServicio _backend = BackendRioServicio.instancia;

  // INICIO: resumen
  /// Lista de productos con stock actual y ultimo movimiento.
  Future<List<ResumenProductoKardex>> resumen() async {
    final respuesta = await _backend.llamar(action: 'resumen_kardex');
    final data = respuesta['data'];
    final lista = (data is Map && data['productos'] is List)
        ? data['productos'] as List
        : const [];
    return lista
        .whereType<Map>()
        .map((m) => ResumenProductoKardex.fromJson(
              Map<String, dynamic>.from(m),
            ))
        .toList();
  }
  // FIN: resumen

  // INICIO: listarMovimientos
  Future<List<MovimientoStock>> listarMovimientos({
    int? productoId,
    String? desde,
    String? hasta,
    int limite = 100,
  }) async {
    final respuesta = await _backend.llamar(
      action: 'listar_movimientos_stock',
      body: {
        if (productoId != null && productoId > 0) 'producto_id': productoId,
        if (desde != null && desde.isNotEmpty) 'desde': desde,
        if (hasta != null && hasta.isNotEmpty) 'hasta': hasta,
        'limite': limite,
      },
    );
    final data = respuesta['data'];
    final lista = (data is Map && data['movimientos'] is List)
        ? data['movimientos'] as List
        : const [];
    return lista
        .whereType<Map>()
        .map((m) => MovimientoStock.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
  // FIN: listarMovimientos

  // INICIO: registrarMovimiento
  /// Devuelve el stock resultante (segun el backend), o lanza excepcion.
  Future<int> registrarMovimiento({
    required int productoId,
    required TipoMovimiento tipo,
    required int cantidad,
    String? motivo,
    String? referenciaDoc,
  }) async {
    final respuesta = await _backend.llamar(
      action: 'registrar_movimiento_stock',
      body: {
        'producto_id': productoId,
        'tipo': tipo.codigo,
        'cantidad': cantidad,
        if (motivo != null && motivo.isNotEmpty) 'motivo': motivo,
        if (referenciaDoc != null && referenciaDoc.isNotEmpty)
          'referencia_doc': referenciaDoc,
      },
    );
    final data = respuesta['data'];
    if (data is Map && data['stock_resultante'] != null) {
      return int.tryParse(data['stock_resultante'].toString()) ?? 0;
    }
    return 0;
  }
  // FIN: registrarMovimiento
}
// FIN: clase KardexServicio
// FIN: archivo kardex_servicio.dart
