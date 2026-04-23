// INICIO: archivo kardex_screen.dart
// Pantalla principal del kardex: lista de productos del tenant con
// stock actual coloreado (rojo si =0, naranja si <=5, negro si >5) y
// fecha del ultimo movimiento. Tap abre el detalle del producto con
// el historial y los botones para registrar movimientos nuevos.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'detalle_producto_kardex_screen.dart';
import 'kardex_servicio.dart';
import 'movimiento_modelo.dart';

// INICIO: clase KardexScreen
class KardexScreen extends StatefulWidget {
  const KardexScreen({super.key});

  @override
  State<KardexScreen> createState() => _KardexScreenState();
}
// FIN: clase KardexScreen

// INICIO: estado
class _KardexScreenState extends State<KardexScreen> {
  final TextEditingController _busquedaCtrl = TextEditingController();
  List<ResumenProductoKardex> _todos = [];
  List<ResumenProductoKardex> _filtrados = [];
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
      final lista = await KardexServicio.instancia.resumen();
      if (!mounted) return;
      setState(() {
        _todos = lista;
        _aplicarFiltro();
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

  // INICIO: _aplicarFiltro (cliente — la lista cabe entera en memoria)
  void _aplicarFiltro() {
    final q = _busquedaCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      _filtrados = List.of(_todos);
    } else {
      _filtrados = _todos.where((p) {
        return p.codigo.toLowerCase().contains(q) ||
            p.descripcion.toLowerCase().contains(q);
      }).toList();
    }
  }
  // FIN: _aplicarFiltro

  // INICIO: _abrirDetalle
  Future<void> _abrirDetalle(ResumenProductoKardex p) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleProductoKardexScreen(
          productoId: p.id,
          codigo: p.codigo,
          descripcion: p.descripcion,
          unidad: p.unidadMedida,
          stockInicial: p.stock,
        ),
      ),
    );
    if (cambio == true) _cargar();
  }
  // FIN: _abrirDetalle

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kardex de inventario'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _busquedaCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar producto…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busquedaCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(_aplicarFiltro);
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: (_) => setState(_aplicarFiltro),
            ),
          ),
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
    if (_filtrados.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cargar,
        child: ListView(
          children: const [
            SizedBox(height: 80),
            Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Sin productos en el catálogo.',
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
        itemCount: _filtrados.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) => _construirFila(_filtrados[i]),
      ),
    );
  }
  // FIN: _construirCuerpo

  // INICIO: _construirFila
  Widget _construirFila(ResumenProductoKardex p) {
    final colorStock = p.stock <= 0
        ? Colors.red
        : (p.stock <= 5 ? Colors.orange : Colors.black87);
    final fechaTxt = p.ultimoMovimientoFecha == null
        ? 'sin movimientos'
        : DateFormat('dd/MM/yyyy HH:mm').format(p.ultimoMovimientoFecha!);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade50,
        child: Text(
          p.codigo.length >= 2 ? p.codigo.substring(0, 2) : p.codigo,
          style: TextStyle(
            color: Colors.blue.shade800,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
      title: Text(
        p.descripcion.isEmpty ? '(sin descripción)' : p.descripcion,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${p.codigo}  •  Últ: $fechaTxt'
        '${p.ultimoMovimientoTipo != null ? ' (${p.ultimoMovimientoTipo!.etiqueta})' : ''}',
        style: const TextStyle(fontSize: 12),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            p.stock.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorStock,
            ),
          ),
          if (p.unidadMedida.isNotEmpty)
            Text(
              p.unidadMedida,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
        ],
      ),
      onTap: () => _abrirDetalle(p),
    );
  }
  // FIN: _construirFila
}
// FIN: estado
// FIN: archivo kardex_screen.dart
