// INICIO ARCHIVO TALLER CONFIG SCREEN
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'perfil_usuario_model.dart';
import 'perfil_usuario_service.dart';

/// Pantalla para configurar los datos profesionales del taller (RUC, Logo) en Rio
class TallerConfigScreen extends StatefulWidget {
  const TallerConfigScreen({super.key});

  @override
  State<TallerConfigScreen> createState() => _TallerConfigScreenState();
}

class _TallerConfigScreenState extends State<TallerConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de texto para datos de empresa
  final _nombreEmpresaCtrl = TextEditingController();
  final _direccionCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _rucCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  bool _isLoading = true;
  String? _logoPath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  /// Recupera el perfil actual para pre-llenar el formulario
  Future<void> _cargarDatos() async {
    final p = await PerfilUsuarioService.obtenerPerfil();
    if (p != null) {
      _nombreEmpresaCtrl.text = p.nombreTaller;
      _direccionCtrl.text = p.direccionTaller;
      _telefonoCtrl.text = p.telefonoTaller;
      _rucCtrl.text = p.ruc;
      _emailCtrl.text = p.emailTaller;
      _logoPath = p.logoTaller;
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        title: const Text('Datos de Empresa Rio', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSeccionLogo(),
              const SizedBox(height: 25),
              const Text('IDENTIFICACIÓN FISCAL', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              const Divider(),
              TextFormField(
                controller: _nombreEmpresaCtrl,
                decoration: const InputDecoration(labelText: 'Razón Social / Nombre Comercial', icon: Icon(Icons.business)),
                validator: (v) => v!.isEmpty ? 'Requerido para el PDF' : null,
              ),
              TextFormField(
                controller: _rucCtrl,
                decoration: const InputDecoration(labelText: 'Número de RUC', icon: Icon(Icons.numbers)),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              const Text('CONTACTO EN DOCUMENTOS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              const Divider(),
              TextFormField(controller: _direccionCtrl, decoration: const InputDecoration(labelText: 'Dirección Principal', icon: Icon(Icons.location_on))),
              TextFormField(controller: _telefonoCtrl, decoration: const InputDecoration(labelText: 'Teléfono de Contacto', icon: Icon(Icons.phone)), keyboardType: TextInputType.phone),
              TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Correo Electrónico', icon: Icon(Icons.email)), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 40),
              _buildBotonGuardar(),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionLogo() {
    return Center(
      child: Column(
        children: [
          const Text('LOGO PARA COTIZACIONES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 15),
          GestureDetector(
            onTap: _pickLogo,
            child: Container(
              width: 150,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                border: Border.all(color: Colors.blue.shade200, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _logoPath != null 
                ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(_logoPath!), fit: BoxFit.contain))
                : const Icon(Icons.add_photo_alternate_outlined, size: 50, color: Colors.blue),
            ),
          ),
          TextButton(onPressed: _pickLogo, child: Text(_logoPath == null ? 'SUBIR LOGO' : 'CAMBIAR LOGO')),
          if (_logoPath != null) 
            TextButton(
              onPressed: () => setState(() => _logoPath = null), 
              child: const Text('ELIMINAR', style: TextStyle(color: Colors.red, fontSize: 10))
            ),
        ],
      ),
    );
  }

  Future<void> _pickLogo() async {
    final XFile? img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img == null) return;
    
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/logo_rio_empresa.png';
    await File(img.path).copy(path);
    
    setState(() => _logoPath = path);
  }

  Widget _buildBotonGuardar() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _guardarConfig,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: const Text('ACTUALIZAR DATOS PROFESIONALES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _guardarConfig() async {
    if (!_formKey.currentState!.validate()) return;
    
    final ok = await PerfilUsuarioService.actualizarPerfil(
      nombreTaller: _nombreEmpresaCtrl.text,
      ruc: _rucCtrl.text,
      direccionTaller: _direccionCtrl.text,
      telefonoTaller: _telefonoCtrl.text,
      emailTaller: _emailCtrl.text,
      logoTaller: _logoPath,
    );

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Configuración de empresa guardada con éxito')));
      Navigator.pop(context);
    }
  }
}
// FIN ARCHIVO TALLER CONFIG SCREEN
