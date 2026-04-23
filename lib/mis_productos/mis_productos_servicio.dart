// INICIO: archivo mis_productos_servicio.dart
// Wrapper sobre BackendRioServicio para el CRUD del catalogo de
// productos. Centraliza el parseo a Producto y la subida de imagen.

import '../backend_rio/backend_rio_servicio.dart';
import 'producto_modelo.dart';

// INICIO: clase MisProductosServicio
class MisProductosServicio {
  // INICIO: singleton
  MisProductosServicio._interno();
  static final MisProductosServicio _instancia =
      MisProductosServicio._interno();
  static MisProductosServicio get instancia => _instancia;
  // FIN: singleton

  final BackendRioServicio _backend = BackendRioServicio.instancia;

  // INICIO: listar
  /// Trae el catalogo del tenant del usuario. Soporta busqueda libre
  /// (codigo / descripcion / marca).
  Future<List<Producto>> listar({String? busqueda, int limite = 500}) async {
    final respuesta = await _backend.llamar(
      action: 'listar_productos',
      body: {
        'limite': limite,
        if (busqueda != null && busqueda.trim().isNotEmpty)
          'busqueda': busqueda.trim(),
      },
    );
    final data = respuesta['data'];
    final lista = (data is Map && data['productos'] is List)
        ? data['productos'] as List
        : (respuesta['productos'] is List ? respuesta['productos'] as List : const []);
    return lista
        .whereType<Map>()
        .map((m) => Producto.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
  // FIN: listar

  // INICIO: obtener
  Future<Producto?> obtener(int id) async {
    final respuesta = await _backend.llamar(
      action: 'obtener_producto',
      body: {'id': id},
    );
    final data = respuesta['data'];
    if (data is Map) {
      return Producto.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }
  // FIN: obtener

  // INICIO: crear
  /// Crea un producto nuevo. Si `codigo` se omite o queda vacio, el
  /// backend autogenera el siguiente correlativo CINNN del tenant.
  Future<int> crear({
    String? codigo,
    required String descripcion,
    String? marca,
    String? unidadMedida,
    int stock = 0,
    double costo = 0,
    double precioVenta = 0,
    String? imagenUrl,
  }) async {
    final respuesta = await _backend.llamar(
      action: 'crear_producto',
      body: {
        if (codigo != null && codigo.trim().isNotEmpty) 'codigo': codigo.trim(),
        'descripcion': descripcion,
        if (marca != null) 'marca': marca,
        if (unidadMedida != null) 'unidad_medida': unidadMedida,
        'stock': stock,
        'costo': costo,
        'precio_venta': precioVenta,
        if (imagenUrl != null) 'imagen_url': imagenUrl,
      },
    );
    final data = respuesta['data'];
    if (data is Map && data['id'] != null) {
      return int.tryParse(data['id'].toString()) ?? 0;
    }
    return 0;
  }
  // FIN: crear

  // INICIO: actualizar
  Future<bool> actualizar({
    required int id,
    String? descripcion,
    String? marca,
    String? unidadMedida,
    int? stock,
    double? costo,
    double? precioVenta,
    String? imagenUrl,
  }) async {
    final respuesta = await _backend.llamar(
      action: 'actualizar_producto',
      body: {
        'id': id,
        if (descripcion != null) 'descripcion': descripcion,
        if (marca != null) 'marca': marca,
        if (unidadMedida != null) 'unidad_medida': unidadMedida,
        if (stock != null) 'stock': stock,
        if (costo != null) 'costo': costo,
        if (precioVenta != null) 'precio_venta': precioVenta,
        if (imagenUrl != null) 'imagen_url': imagenUrl,
      },
    );
    final data = respuesta['data'];
    return data is Map && (data['actualizado'] == true || data['actualizado'] == 1);
  }
  // FIN: actualizar

  // INICIO: eliminar (borrado logico)
  Future<bool> eliminar(int id) async {
    final respuesta = await _backend.llamar(
      action: 'eliminar_producto',
      body: {'id': id},
    );
    final data = respuesta['data'];
    return data is Map && (data['eliminado'] == true || data['eliminado'] == 1);
  }
  // FIN: eliminar

  // INICIO: subirImagen
  /// Sube la imagen al servidor. Devuelve la URL publica que el backend
  /// guardo en productos.imagen_url.
  Future<String?> subirImagen({
    required int productoId,
    required String rutaLocal,
  }) async {
    final respuesta = await _backend.llamar(
      action: 'subir_imagen_producto',
      body: {'producto_id': productoId},
      files: {'imagen': rutaLocal},
    );
    final data = respuesta['data'];
    if (data is Map && data['imagen_url'] != null) {
      return data['imagen_url'].toString();
    }
    return null;
  }
  // FIN: subirImagen
}
// FIN: clase MisProductosServicio
// FIN: archivo mis_productos_servicio.dart
