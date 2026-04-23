// INICIO: archivo mis_productos_screen.dart
// Pantalla de listado del catalogo del distribuidor. Permite buscar,
// editar, crear (FAB), borrar (swipe) y refrescar (pull to refresh).

import 'package:flutter/material.dart';

import 'codigos_reservados.dart';
import 'editar_producto_screen.dart';
import 'mis_productos_servicio.dart';
import 'nuevo_producto_screen.dart';
import 'producto_modelo.dart';

// INICIO: clase MisProductosScreen
class MisProductosScreen extends StatefulWidget {
  const MisProductosScreen({super.key});

  @override
  State<MisProductosScreen> createState() => _MisProductosScreenState();
}
// FIN: clase MisProductosScreen

// INICIO: estado
class _MisProductosScreenState extends State<MisProductosScreen> {
  final TextEditingController _busquedaCtrl = TextEditingController();
  List<Producto> _productos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  // INICIO: _cargar
  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await MisProductosServicio.instancia.listar(
        busqueda: _busquedaCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        _productos = lista;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }
  // FIN: _cargar

  // INICIO: _abrirEditar
  Future<void> _abrirEditar(Producto p) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditarProductoScreen(producto: p),
      ),
    );
    if (cambio == true) _cargar();
  }
  // FIN: _abrirEditar

  // INICIO: _abrirNuevo
  Future<void> _abrirNuevo() async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NuevoProductoScreen()),
    );
    if (cambio == true) _cargar();
  }
  // FIN: _abrirNuevo

  // INICIO: _confirmarEliminar
  Future<bool> _confirmarEliminar(Producto p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Eliminar "${p.descripcion}" (${p.codigo}) del catálogo?\n\n'
          'Es un borrado lógico — el producto deja de aparecer en la app '
          'pero sus movimientos de stock quedan en el historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    try {
      final hecho = await MisProductosServicio.instancia.eliminar(p.id);
      if (!mounted) return false;
      if (hecho) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Eliminado: ${p.codigo}')),
        );
        return true;
      }
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
    return false;
  }
  // FIN: _confirmarEliminar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Productos'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirNuevo,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // INICIO: barra de busqueda
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _busquedaCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por código, descripción o marca…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busquedaCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          _cargar();
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _cargar(),
              onChanged: (_) => setState(() {}),
            ),
          ),
          // FIN: barra de busqueda

          Expanded(child: _construirCuerpo()),
        ],
      ),
    );
  }

  // INICIO: _construirCuerpo
  Widget _construirCuerpo() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _cargar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    if (_productos.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cargar,
        child: ListView(
          children: const [
            SizedBox(height: 80),
            Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay productos.\nToca "Nuevo" para crear el primero.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        itemCount: _productos.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) => _construirFila(_productos[i]),
      ),
    );
  }
  // FIN: _construirCuerpo

  // INICIO: _construirFila
  Widget _construirFila(Producto p) {
    final reservado = esCodigoReservado(p.codigo);
    return Dismissible(
      key: ValueKey('prod-${p.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmarEliminar(p),
      child: ListTile(
        leading: _miniatura(p.imagenUrl),
        title: Text(
          p.descripcion.isEmpty ? '(sin descripción)' : p.descripcion,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Text(
              p.codigo,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: reservado ? Colors.orange.shade800 : Colors.blueGrey,
              ),
            ),
            if (reservado) ...[
              const SizedBox(width: 4),
              const Icon(Icons.warning_amber, size: 14, color: Colors.orange),
            ],
            const SizedBox(width: 8),
            Text('Stock: ${p.stock}',
                style: TextStyle(color: p.stock > 0 ? Colors.black87 : Colors.red)),
          ],
        ),
        trailing: Text(
          'S/ ${p.precioVenta.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onTap: () => _abrirEditar(p),
      ),
    );
  }
  // FIN: _construirFila

  // INICIO: _miniatura
  Widget _miniatura(String url) {
    if (url.isEmpty) {
      return const CircleAvatar(
        backgroundColor: Color(0xFFE0E0E0),
        child: Icon(Icons.inventory_2, color: Colors.grey),
      );
    }
    return CircleAvatar(
      backgroundColor: const Color(0xFFE0E0E0),
      backgroundImage: NetworkImage(url),
      onBackgroundImageError: (_, __) {},
    );
  }
  // FIN: _miniatura
}
// FIN: estado
// FIN: archivo mis_productos_screen.dart
