// INICIO: archivo editar_producto_screen.dart
// Formulario de edicion de un producto existente.
// Si el codigo del producto pertenece a la lista de "codigos reservados"
// usados por las calculadoras del home, mostramos un banner naranja
// muy visible advirtiendo que cambiar precio/descripcion afectara los
// calculos en vivo.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'codigos_reservados.dart';
import 'mis_productos_servicio.dart';
import 'producto_modelo.dart';

// INICIO: clase EditarProductoScreen
class EditarProductoScreen extends StatefulWidget {
  final Producto producto;
  const EditarProductoScreen({super.key, required this.producto});

  @override
  State<EditarProductoScreen> createState() => _EditarProductoScreenState();
}
// FIN: clase EditarProductoScreen

// INICIO: estado
class _EditarProductoScreenState extends State<EditarProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descripcion;
  late TextEditingController _marca;
  late TextEditingController _unidad;
  late TextEditingController _stock;
  late TextEditingController _costo;
  late TextEditingController _precio;

  String _imagenUrlActual = '';
  File? _imagenLocalNueva;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _descripcion = TextEditingController(text: p.descripcion);
    _marca = TextEditingController(text: p.marca);
    _unidad = TextEditingController(text: p.unidadMedida);
    _stock = TextEditingController(text: p.stock.toString());
    _costo = TextEditingController(text: p.costo.toStringAsFixed(2));
    _precio = TextEditingController(text: p.precioVenta.toStringAsFixed(2));
    _imagenUrlActual = p.imagenUrl;
  }

  @override
  void dispose() {
    _descripcion.dispose();
    _marca.dispose();
    _unidad.dispose();
    _stock.dispose();
    _costo.dispose();
    _precio.dispose();
    super.dispose();
  }

  // INICIO: _elegirImagen
  Future<void> _elegirImagen() async {
    final picker = ImagePicker();
    final XFile? archivo = await showModalBottomSheet<XFile?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () async {
                final f = await picker.pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 1600,
                  imageQuality: 85,
                );
                if (ctx.mounted) Navigator.pop(ctx, f);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tomar foto'),
              onTap: () async {
                final f = await picker.pickImage(
                  source: ImageSource.camera,
                  maxWidth: 1600,
                  imageQuality: 85,
                );
                if (ctx.mounted) Navigator.pop(ctx, f);
              },
            ),
          ],
        ),
      ),
    );
    if (archivo != null) {
      setState(() => _imagenLocalNueva = File(archivo.path));
    }
  }
  // FIN: _elegirImagen

  // INICIO: _guardar
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final servicio = MisProductosServicio.instancia;
      // 1) actualizar campos
      await servicio.actualizar(
        id: widget.producto.id,
        descripcion: _descripcion.text.trim(),
        marca: _marca.text.trim(),
        unidadMedida: _unidad.text.trim(),
        stock: int.tryParse(_stock.text.trim()),
        costo: double.tryParse(_costo.text.trim().replaceAll(',', '.')),
        precioVenta:
            double.tryParse(_precio.text.trim().replaceAll(',', '.')),
      );
      // 2) si eligio imagen nueva, subirla
      if (_imagenLocalNueva != null) {
        final url = await servicio.subirImagen(
          productoId: widget.producto.id,
          rutaLocal: _imagenLocalNueva!.path,
        );
        if (url != null) _imagenUrlActual = url;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto actualizado')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
  // FIN: _guardar

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final reservado = esCodigoReservado(p.codigo);

    return Scaffold(
      appBar: AppBar(
        title: Text('Editar ${p.codigo}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reservado) _bannerReservado(p.codigo),
              if (reservado) const SizedBox(height: 12),

              _previewImagen(),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descripcion,
                decoration: const InputDecoration(
                  labelText: 'Descripción *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _marca,
                      decoration: const InputDecoration(
                        labelText: 'Marca',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unidad,
                      decoration: const InputDecoration(
                        labelText: 'Unidad',
                        hintText: 'm², caja, pza…',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stock,
                      decoration: const InputDecoration(
                        labelText: 'Stock',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _costo,
                      decoration: const InputDecoration(
                        labelText: 'Costo S/',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _precio,
                decoration: const InputDecoration(
                  labelText: 'Precio venta S/ *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  final d = double.tryParse(
                    (v ?? '').replaceAll(',', '.'),
                  );
                  return (d == null || d <= 0)
                      ? 'Precio mayor a 0'
                      : null;
                },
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
                    : const Icon(Icons.save),
                label: Text(_guardando ? 'Guardando…' : 'Guardar cambios'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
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

  // INICIO: _bannerReservado
  Widget _bannerReservado(String codigo) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange.shade700, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber, color: Colors.orange.shade800, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Cuidado! Código $codigo es usado por las calculadoras',
                  style: TextStyle(
                    color: Colors.orange.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Si cambias precio, descripción o stock, los cálculos '
                  'que la app hace en el home también cambiarán.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // FIN: _bannerReservado

  // INICIO: _previewImagen
  Widget _previewImagen() {
    Widget contenido;
    if (_imagenLocalNueva != null) {
      contenido = Image.file(_imagenLocalNueva!, fit: BoxFit.cover);
    } else if (_imagenUrlActual.isNotEmpty) {
      contenido = Image.network(
        _imagenUrlActual,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.broken_image, size: 48, color: Colors.grey),
      );
    } else {
      contenido = const Center(
        child: Icon(Icons.add_a_photo, size: 48, color: Colors.grey),
      );
    }
    return GestureDetector(
      onTap: _elegirImagen,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            contenido,
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Cambiar foto',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // FIN: _previewImagen
}
// FIN: estado
// FIN: archivo editar_producto_screen.dart
