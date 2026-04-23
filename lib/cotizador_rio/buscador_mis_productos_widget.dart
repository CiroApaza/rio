// INICIO: archivo buscador_mis_productos_widget.dart
// Hermano verde del BuscadorProductosWidget. La diferencia es la
// FUENTE: este widget jala del catalogo PROPIO del distribuidor (los
// productos que el creo/cargo en su modulo "Mis Productos"), no del
// catalogo Rio compartido. Sirve para que al cotizar el distribuidor
// pueda agregar accesorios extra de su propia tienda (ej: silicona
// que el vende y Rio no tiene en el catalogo oficial).

import 'package:flutter/material.dart';

import '../mis_productos/mis_productos_servicio.dart';
import '../mis_productos/producto_modelo.dart';

// INICIO: modelo interno ItemMisSeleccionado
/// Producto del catalogo propio del distribuidor + cantidad elegida.
class ItemMisSeleccionado {
  final Producto producto;
  double cantidad;

  ItemMisSeleccionado({required this.producto, this.cantidad = 1.0});
}
// FIN: modelo interno ItemMisSeleccionado

// INICIO: widget BuscadorMisProductosWidget
class BuscadorMisProductosWidget extends StatefulWidget {
  final void Function(List<ItemMisSeleccionado> items) onItemsConfirmados;
  final String titulo;

  const BuscadorMisProductosWidget({
    super.key,
    required this.onItemsConfirmados,
    this.titulo = 'Mis Productos',
  });

  @override
  State<BuscadorMisProductosWidget> createState() =>
      _BuscadorMisProductosWidgetState();
}
// FIN: widget BuscadorMisProductosWidget

// INICIO: estado _BuscadorMisProductosWidgetState
class _BuscadorMisProductosWidgetState
    extends State<BuscadorMisProductosWidget> {
  final TextEditingController _busqueda = TextEditingController();
  List<Producto> _resultados = <Producto>[];
  final List<ItemMisSeleccionado> _seleccionados = <ItemMisSeleccionado>[];
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _buscar('');
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  // INICIO: busqueda contra MisProductosServicio
  Future<void> _buscar(String texto) async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista =
          await MisProductosServicio.instancia.listar(busqueda: texto);
      if (!mounted) return;
      setState(() {
        _resultados = lista;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo consultar tu catalogo: $e';
        _cargando = false;
      });
    }
  }
  // FIN: busqueda

  void _agregar(Producto p) {
    final idx =
        _seleccionados.indexWhere((e) => e.producto.codigo == p.codigo);
    setState(() {
      if (idx >= 0) {
        _seleccionados[idx].cantidad += 1;
      } else {
        _seleccionados.add(ItemMisSeleccionado(producto: p, cantidad: 1));
      }
    });
  }

  void _quitar(int i) => setState(() => _seleccionados.removeAt(i));

  void _cambiarCantidad(int i, double nueva) {
    if (nueva <= 0) {
      _quitar(i);
      return;
    }
    setState(() => _seleccionados[i].cantidad = nueva);
  }

  void _confirmar() {
    widget.onItemsConfirmados(List<ItemMisSeleccionado>.from(_seleccionados));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cabecera verde para distinguir del azul (catalogo Rio)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade700,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(14)),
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

        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _busqueda,
            decoration: InputDecoration(
              hintText: 'Buscar por codigo o descripcion...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: _buscar,
          ),
        ),

        SizedBox(
          height: 260,
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _resultados.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No tienes productos en tu catalogo todavia.\n'
                              'Agregalos desde el menu "Mis Productos".',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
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
                                p.descripcion.isEmpty
                                    ? '(sin descripcion)'
                                    : p.descripcion,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                'Cod: ${p.codigo}  |  S/ ${p.precioVenta.toStringAsFixed(2)}  |  Stock: ${p.stock}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.add_circle,
                                  color: Colors.green.shade700,
                                ),
                                onPressed: () => _agregar(p),
                              ),
                            );
                          },
                        ),
        ),

        const Divider(),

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
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () =>
                            _cambiarCantidad(i, sel.cantidad + 1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _quitar(i),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],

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
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _seleccionados.isEmpty ? null : _confirmar,
                  icon: const Icon(Icons.check),
                  label: const Text('CONFIRMAR'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
// FIN: estado _BuscadorMisProductosWidgetState
// FIN: archivo buscador_mis_productos_widget.dart
