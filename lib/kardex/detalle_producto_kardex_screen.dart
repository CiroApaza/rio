// INICIO: archivo detalle_producto_kardex_screen.dart
// Detalle de kardex de un producto: 4 botones (entrada/salida/ajuste/
// merma) arriba y abajo el historial cronologico de movimientos en
// formato linea de tiempo.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'kardex_servicio.dart';
import 'movimiento_modelo.dart';
import 'registrar_movimiento_screen.dart';

// INICIO: clase DetalleProductoKardexScreen
class DetalleProductoKardexScreen extends StatefulWidget {
  final int productoId;
  final String codigo;
  final String descripcion;
  final String unidad;
  final int stockInicial;

  const DetalleProductoKardexScreen({
    super.key,
    required this.productoId,
    required this.codigo,
    required this.descripcion,
    required this.unidad,
    required this.stockInicial,
  });

  @override
  State<DetalleProductoKardexScreen> createState() =>
      _DetalleProductoKardexScreenState();
}
// FIN: clase DetalleProductoKardexScreen

// INICIO: estado
class _DetalleProductoKardexScreenState
    extends State<DetalleProductoKardexScreen> {
  List<MovimientoStock> _movs = [];
  bool _cargando = true;
  String? _error;
  late int _stockActual;
  bool _huboCambio = false;

  @override
  void initState() {
    super.initState();
    _stockActual = widget.stockInicial;
    _cargar();
  }

  // INICIO: _cargar
  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final lista = await KardexServicio.instancia.listarMovimientos(
        productoId: widget.productoId,
        limite: 200,
      );
      if (!mounted) return;
      setState(() {
        _movs = lista;
        if (lista.isNotEmpty) {
          _stockActual = lista.first.stockResultante;
        }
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

  // INICIO: _abrirRegistro
  Future<void> _abrirRegistro(TipoMovimiento tipo) async {
    final hecho = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RegistrarMovimientoScreen(
          productoId: widget.productoId,
          codigo: widget.codigo,
          descripcion: widget.descripcion,
          stockActual: _stockActual,
          tipo: tipo,
        ),
      ),
    );
    if (hecho == true) {
      _huboCambio = true;
      _cargar();
    }
  }
  // FIN: _abrirRegistro

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, _huboCambio);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.codigo),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _huboCambio),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _cargar,
            ),
          ],
        ),
        body: Column(
          children: [
            _cabecera(),
            _filaBotones(),
            const Divider(height: 1),
            Expanded(child: _construirHistorial()),
          ],
        ),
      ),
    );
  }

  // INICIO: _cabecera
  Widget _cabecera() {
    final color = _stockActual <= 0
        ? Colors.red
        : (_stockActual <= 5 ? Colors.orange : Colors.green);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.blue.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.descripcion,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text('Stock actual:'),
              const SizedBox(width: 8),
              Text(
                '$_stockActual ${widget.unidad}'.trim(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // FIN: _cabecera

  // INICIO: _filaBotones
  Widget _filaBotones() {
    Widget botonTipo(TipoMovimiento t, IconData icon, Color color) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: ElevatedButton.icon(
            onPressed: () => _abrirRegistro(t),
            icon: Icon(icon, size: 18),
            label: Text(
              t.etiqueta,
              style: const TextStyle(fontSize: 12),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          botonTipo(TipoMovimiento.entrada, Icons.arrow_downward, Colors.green),
          botonTipo(TipoMovimiento.salida, Icons.arrow_upward, Colors.blue),
          botonTipo(TipoMovimiento.ajuste, Icons.tune, Colors.orange),
          botonTipo(TipoMovimiento.merma, Icons.delete_sweep, Colors.red),
        ],
      ),
    );
  }
  // FIN: _filaBotones

  // INICIO: _construirHistorial
  Widget _construirHistorial() {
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
    if (_movs.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aún no hay movimientos registrados.\n'
            'Toca "Entrada" para registrar el primer ingreso.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    return ListView.separated(
      itemCount: _movs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) => _filaMovimiento(_movs[i]),
    );
  }
  // FIN: _construirHistorial

  // INICIO: _filaMovimiento
  Widget _filaMovimiento(MovimientoStock m) {
    final colores = _coloresTipo(m.tipo);
    final icono = _iconoTipo(m.tipo);
    final fechaTxt = m.creadoEn == null
        ? '—'
        : DateFormat('dd/MM/yyyy HH:mm').format(m.creadoEn!);
    String delta;
    switch (m.tipo) {
      case TipoMovimiento.entrada:
        delta = '+${m.cantidad}';
        break;
      case TipoMovimiento.salida:
      case TipoMovimiento.merma:
        delta = '-${m.cantidad}';
        break;
      case TipoMovimiento.ajuste:
        delta = '=${m.cantidad}';
        break;
    }
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colores.bg,
        child: Icon(icono, color: colores.fg, size: 20),
      ),
      title: Row(
        children: [
          Text(
            m.tipo.etiqueta,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colores.fg,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            delta,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colores.fg,
            ),
          ),
          const Spacer(),
          Text(
            '→ ${m.stockResultante}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(fechaTxt, style: const TextStyle(fontSize: 11)),
          if (m.motivo.isNotEmpty)
            Text(m.motivo, style: const TextStyle(fontSize: 12)),
          if (m.referenciaDoc.isNotEmpty)
            Text('Ref: ${m.referenciaDoc}',
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          if (m.usuarioNombre.isNotEmpty)
            Text('Por: ${m.usuarioNombre}',
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
  // FIN: _filaMovimiento

  // INICIO: helpers de color e icono
  ({Color bg, Color fg}) _coloresTipo(TipoMovimiento t) {
    switch (t) {
      case TipoMovimiento.entrada:
        return (bg: Colors.green.shade50, fg: Colors.green.shade800);
      case TipoMovimiento.salida:
        return (bg: Colors.blue.shade50, fg: Colors.blue.shade800);
      case TipoMovimiento.ajuste:
        return (bg: Colors.orange.shade50, fg: Colors.orange.shade800);
      case TipoMovimiento.merma:
        return (bg: Colors.red.shade50, fg: Colors.red.shade800);
    }
  }

  IconData _iconoTipo(TipoMovimiento t) {
    switch (t) {
      case TipoMovimiento.entrada:
        return Icons.arrow_downward;
      case TipoMovimiento.salida:
        return Icons.arrow_upward;
      case TipoMovimiento.ajuste:
        return Icons.tune;
      case TipoMovimiento.merma:
        return Icons.delete_sweep;
    }
  }
  // FIN: helpers de color e icono

}
// FIN: estado
// FIN: archivo detalle_producto_kardex_screen.dart
