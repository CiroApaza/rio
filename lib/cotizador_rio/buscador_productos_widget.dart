// INICIO: archivo buscador_productos_widget.dart
// Widget reutilizable para buscar productos del catálogo (179 ítems) y
// permitir al distribuidor/premium agregarlos con una cantidad editable
// a una lista que luego se confirma a través de un callback.

import 'package:flutter/material.dart';

import 'package:rio_baldosas/catalogo_rio/catalogo_servicio.dart';
import 'package:rio_baldosas/catalogo_rio/producto_modelo.dart';

// INICIO: modelo interno ItemSeleccionado
/// Representa un producto elegido desde el catálogo junto con su cantidad.
/// Se utiliza tanto internamente en el buscador como externamente por
/// quien consume el widget a través del callback.
class ItemSeleccionado {
  final Producto producto;
  double cantidad;

  ItemSeleccionado({required this.producto, this.cantidad = 1.0});
}
// FIN: modelo interno ItemSeleccionado

// INICIO: widget BuscadorProductosWidget
/// Widget que muestra un campo de búsqueda, lista los productos del
/// catálogo y permite armar una selección con cantidades para luego
/// confirmarla con el callback `onItemsConfirmados`.
class BuscadorProductosWidget extends StatefulWidget {
  /// Callback disparado cuando el usuario toca "Confirmar selección".
  final void Function(List<ItemSeleccionado> items) onItemsConfirmados;

  /// Título opcional a mostrar en la cabecera del buscador.
  final String titulo;

  const BuscadorProductosWidget({
    super.key,
    required this.onItemsConfirmados,
    this.titulo = 'Catálogo Rio Importaciones',
  });

  @override
  State<BuscadorProductosWidget> createState() =>
      _BuscadorProductosWidgetState();
}
// FIN: widget BuscadorProductosWidget

// INICIO: estado _BuscadorProductosWidgetState
class _BuscadorProductosWidgetState extends State<BuscadorProductosWidget> {
  // INICIO: propiedades de estado
  final TextEditingController _controladorBusqueda = TextEditingController();
  final CatalogoServicio _catalogoServicio = CatalogoServicio.instancia;
  List<Producto> _resultados = <Producto>[];
  final List<ItemSeleccionado> _seleccionados = <ItemSeleccionado>[];
  bool _cargando = false;
  String? _error;
  // FIN: propiedades de estado

  // INICIO: ciclo de vida
  @override
  void initState() {
    super.initState();
    _buscar('');
  }

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }
  // FIN: ciclo de vida

  // INICIO: lógica de búsqueda asíncrona
  Future<void> _buscar(String texto) async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final List<Producto> encontrados =
          await _catalogoServicio.buscarPorTexto(texto);
      if (!mounted) return;
      setState(() {
        _resultados = encontrados;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo consultar el catálogo: $e';
        _cargando = false;
      });
    }
  }
  // FIN: lógica de búsqueda asíncrona

  // INICIO: agregar producto a la selección
  void _agregarProducto(Producto producto) {
    final int idx =
        _seleccionados.indexWhere((e) => e.producto.codigo == producto.codigo);
    setState(() {
      if (idx >= 0) {
        _seleccionados[idx].cantidad += 1;
      } else {
        _seleccionados.add(ItemSeleccionado(producto: producto, cantidad: 1));
      }
    });
  }
  // FIN: agregar producto a la selección

  // INICIO: quitar producto
  void _quitarProducto(int indice) {
    setState(() => _seleccionados.removeAt(indice));
  }
  // FIN: quitar producto

  // INICIO: cambiar cantidad
  void _cambiarCantidad(int indice, double nueva) {
    if (nueva <= 0) {
      _quitarProducto(indice);
      return;
    }
    setState(() => _seleccionados[indice].cantidad = nueva);
  }
  // FIN: cambiar cantidad

  // INICIO: confirmar selección
  void _confirmar() {
    widget.onItemsConfirmados(List<ItemSeleccionado>.from(_seleccionados));
  }
  // FIN: confirmar selección

  @override
  Widget build(BuildContext context) {
    // INICIO: construcción visual completa
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // INICIO: cabecera con título
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade700,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Text(
            widget.titulo,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        // FIN: cabecera con título

        // INICIO: campo de búsqueda
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controladorBusqueda,
            decoration: InputDecoration(
              hintText: 'Buscar por código o descripción...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: _buscar,
          ),
        ),
        // FIN: campo de búsqueda

        // INICIO: lista de resultados
        SizedBox(
          height: 260,
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : _resultados.isEmpty
                      ? const Center(
                          child: Text(
                            'Sin resultados',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _resultados.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final p = _resultados[i];
                            return ListTile(
                              dense: true,
                              title: Text(
                                p.descripcion,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                'Cod: ${p.codigo}  |  S/ ${p.precioVenta.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _agregarProducto(p),
                              ),
                            );
                          },
                        ),
        ),
        // FIN: lista de resultados

        const Divider(),

        // INICIO: panel de selección actual
        if (_seleccionados.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Seleccionados (${_seleccionados.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(
            height: 140,
            child: ListView.builder(
              itemCount: _seleccionados.length,
              itemBuilder: (context, i) {
                final sel = _seleccionados[i];
                return ListTile(
                  dense: true,
                  title: Text(
                    sel.producto.descripcion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'S/ ${sel.producto.precioVenta.toStringAsFixed(2)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () =>
                            _cambiarCantidad(i, sel.cantidad - 1),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          sel.cantidad.toStringAsFixed(
                            sel.cantidad.truncateToDouble() == sel.cantidad
                                ? 0
                                : 2,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () =>
                            _cambiarCantidad(i, sel.cantidad + 1),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _quitarProducto(i),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
        // FIN: panel de selección actual

        // INICIO: botonera final
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('CANCELAR'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                  ),
                  onPressed:
                      _seleccionados.isEmpty ? null : _confirmar,
                  icon: const Icon(Icons.check),
                  label: const Text('CONFIRMAR'),
                ),
              ),
            ],
          ),
        ),
        // FIN: botonera final
      ],
    );
    // FIN: construcción visual completa
  }
}
// FIN: estado _BuscadorProductosWidgetState
// FIN: archivo buscador_productos_widget.dart
