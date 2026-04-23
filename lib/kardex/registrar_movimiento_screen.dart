// INICIO: archivo registrar_movimiento_screen.dart
// Formulario para registrar un movimiento (entrada/salida/ajuste/merma)
// sobre un producto especifico. Devuelve true al popup si se registro
// exitosamente, para que la pantalla anterior refresque.

import 'package:flutter/material.dart';

import 'kardex_servicio.dart';
import 'movimiento_modelo.dart';

// INICIO: clase RegistrarMovimientoScreen
class RegistrarMovimientoScreen extends StatefulWidget {
  final int productoId;
  final String codigo;
  final String descripcion;
  final int stockActual;
  final TipoMovimiento tipo;

  const RegistrarMovimientoScreen({
    super.key,
    required this.productoId,
    required this.codigo,
    required this.descripcion,
    required this.stockActual,
    required this.tipo,
  });

  @override
  State<RegistrarMovimientoScreen> createState() =>
      _RegistrarMovimientoScreenState();
}
// FIN: clase RegistrarMovimientoScreen

// INICIO: estado
class _RegistrarMovimientoScreenState extends State<RegistrarMovimientoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cantidad = TextEditingController();
  final _motivo = TextEditingController();
  final _referencia = TextEditingController();
  bool _guardando = false;

  @override
  void dispose() {
    _cantidad.dispose();
    _motivo.dispose();
    _referencia.dispose();
    super.dispose();
  }

  // INICIO: _guardar
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final stockNuevo = await KardexServicio.instancia.registrarMovimiento(
        productoId: widget.productoId,
        tipo: widget.tipo,
        cantidad: int.parse(_cantidad.text.trim()),
        motivo: _motivo.text.trim(),
        referenciaDoc: _referencia.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.tipo.etiqueta} registrada. Stock actual: $stockNuevo',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
  // FIN: _guardar

  Color _colorTipo() {
    switch (widget.tipo) {
      case TipoMovimiento.entrada:
        return Colors.green;
      case TipoMovimiento.salida:
        return Colors.blue;
      case TipoMovimiento.ajuste:
        return Colors.orange;
      case TipoMovimiento.merma:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorTipo();
    final esAjuste = widget.tipo == TipoMovimiento.ajuste;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.tipo.etiqueta} de stock'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.descripcion,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Código: ${widget.codigo}'),
                      Text('Stock actual: ${widget.stockActual}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _cantidad,
                decoration: InputDecoration(
                  labelText: esAjuste
                      ? 'Nuevo stock absoluto *'
                      : 'Cantidad *',
                  border: const OutlineInputBorder(),
                  helperText: esAjuste
                      ? 'Reemplaza el stock actual con este número'
                      : null,
                ),
                keyboardType: TextInputType.number,
                autofocus: true,
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null) return 'Ingresá un número entero';
                  if (n < 0) return 'No puede ser negativo';
                  if (!esAjuste && n == 0) return 'Mayor a cero';
                  if (widget.tipo == TipoMovimiento.salida ||
                      widget.tipo == TipoMovimiento.merma) {
                    if (n > widget.stockActual) {
                      return 'No puede ser mayor al stock (${widget.stockActual})';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _motivo,
                decoration: const InputDecoration(
                  labelText: 'Motivo',
                  hintText: 'Ej: compra a proveedor, venta a cliente…',
                  border: OutlineInputBorder(),
                ),
                maxLength: 160,
              ),

              TextFormField(
                controller: _referencia,
                decoration: const InputDecoration(
                  labelText: 'Documento de referencia',
                  hintText: 'Boleta, factura, guía…',
                  border: OutlineInputBorder(),
                ),
                maxLength: 80,
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check),
                label: Text(
                  _guardando
                      ? 'Registrando…'
                      : 'Registrar ${widget.tipo.etiqueta.toLowerCase()}',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// FIN: estado
// FIN: archivo registrar_movimiento_screen.dart
