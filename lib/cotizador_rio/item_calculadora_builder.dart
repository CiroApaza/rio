// INICIO: archivo item_calculadora_builder.dart
// Helper compartido por las 9 calculadoras de Rio para armar la lista de
// ItemCalculadora a partir de códigos del catálogo. Evita duplicar la
// lógica de "si el producto no está en el catálogo, armar un item con
// precio 0 y descripción fallback" en cada calculadora.

import '../catalogo_rio/catalogo_servicio.dart';
import '../catalogo_rio/producto_modelo.dart';
import 'cotizacion_desde_calculadora.dart';

/// Construye un ItemCalculadora jalando descripción / UM / precio desde
/// el catálogo Rio por `codigo`. Si el código no existe en el catálogo
/// (todavía no fue cargado por el super admin), se devuelve un item
/// visible con precio 0 y una descripción de fallback para que el
/// problema sea evidente en pantalla.
///
/// `esReferencia` debe ser true cuando el código vino de una constante
/// por defecto y el usuario todavía no lo reemplazó por el código real
/// del modelo que está vendiendo. La pantalla-resultado muestra un
/// aviso y deshabilita el botón "Cotizar" cuando hay al menos un ítem
/// con esReferencia=true.
Future<ItemCalculadora> construirItemDesdeCatalogo({
  required String codigo,
  required double cantidad,
  String? descripcionFallback,
  String unidadMedidaFallback = 'UNID',
  bool esReferencia = false,
}) async {
  final Producto? p =
      await CatalogoServicio.instancia.buscarPorCodigo(codigo);
  if (p == null) {
    return ItemCalculadora(
      codigo: codigo,
      descripcion:
          descripcionFallback ?? '[$codigo no encontrado en catálogo]',
      unidadMedida: unidadMedidaFallback,
      cantidad: cantidad,
      precioUnitario: 0,
      esReferencia: esReferencia,
    );
  }
  return ItemCalculadora(
    codigo: p.codigo,
    descripcion: p.descripcion,
    unidadMedida: p.unidadMedida,
    cantidad: cantidad,
    precioUnitario: p.precioVenta,
    esReferencia: esReferencia,
  );
}
// FIN: archivo item_calculadora_builder.dart
