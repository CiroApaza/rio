// INICIO: archivo nuevo_producto_screen.dart
// Formulario para crear un producto nuevo. NO se pide el codigo: el
// backend lo autogenera (CINNN siguiente correlativo del tenant).
// Despues de crear, si el usuario eligio una foto la sube al servidor.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'mis_productos_servicio.dart';

// INICIO: clase NuevoProductoScreen
class NuevoProductoScreen extends StatefulWidget {
  const NuevoProductoScreen({super.key});

  @override
  State<NuevoProductoScreen> createState() => _NuevoProductoScreenState();
}
// FIN: clase NuevoProductoScreen

// INICIO: estado
class _NuevoProductoScreenState extends State<NuevoProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  final _marca = TextEditingController();
  final _unidad = TextEditingController(text: 'pza');
  final _stock = TextEditingController(text: '0');
  final _costo = TextEditingController(text: '0.00');
  final _precio = TextEditingController(text: '0.00');

  File? _imagenLocal;
  bool _guardando = false;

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
      setState(() => _imagenLocal = File(archivo.path));
    }
  }
  // FIN: _elegirImagen

  // INICIO: _guardar
  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final servicio = MisProductosServicio.instancia;
      final id = await servicio.crear(
        descripcion: _descripcion.text.trim(),
        marca: _marca.text.trim(),
        unidadMedida: _unidad.text.trim(),
        stock: int.tryParse(_stock.text.trim()) ?? 0,
        costo: double.tryParse(_costo.text.trim().replaceAll(',', '.')) ?? 0,
        precioVenta:
            double.tryParse(_precio.text.trim().replaceAll(',', '.')) ?? 0,
      );
      if (id > 0 && _imagenLocal != null) {
        await servicio.subirImagen(productoId: id, rutaLocal: _imagenLocal!.path);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto creado')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al crear: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
  // FIN: _guardar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo producto'),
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
              // INICIO: nota de codigo automatico
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'El código se asigna automáticamente '
                        '(siguiente CINNN disponible).',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              // FIN: nota de codigo automatico
              const SizedBox(height: 12),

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
                        labelText: 'Stock inicial',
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
                    : const Icon(Icons.check),
                label: Text(_guardando ? 'Creando…' : 'Crear producto'),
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

  // INICIO: _previewImagen
  Widget _previewImagen() {
    return GestureDetector(
      onTap: _elegirImagen,
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        clipBehavior: Clip.antiAlias,
        child: _imagenLocal != null
            ? Image.file(_imagenLocal!, fit: BoxFit.cover)
            : const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                    SizedBox(height: 6),
                    Text('Tocá para elegir foto (opcional)',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
      ),
    );
  }
  // FIN: _previewImagen
}
// FIN: estado
// FIN: archivo nuevo_producto_screen.dart
