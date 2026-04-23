// INICIO ARCHIVO PERFIL USUARIO SCREEN
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'perfil_usuario_model.dart';
import 'perfil_usuario_service.dart';

/// Método de apoyo para redimensionar fuentes según el ancho de pantalla
double responsiveFont(double baseFontSize, BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width < 350) return baseFontSize * 0.85;
  if (width < 450) return baseFontSize;
  return baseFontSize * 1.15;
}

/// Pantalla para la edición y gestión del perfil del usuario en Rio
class PerfilUsuarioScreen extends StatefulWidget {
  const PerfilUsuarioScreen({super.key});

  @override
  State<PerfilUsuarioScreen> createState() => _PerfilUsuarioScreenState();
}

class _PerfilUsuarioScreenState extends State<PerfilUsuarioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _tallerController = TextEditingController();
  
  bool _isLoading = true;
  bool _isSaving = false;
  String? _fotoPerfilUrl;
  File? _fotoPerfilFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _cargarDatosPerfil();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _tallerController.dispose();
    super.dispose();
  }

  /// Recupera los datos guardados en SharedPreferences mediante el servicio
  Future<void> _cargarDatosPerfil() async {
    try {
      setState(() => _isLoading = true);

      final perfil = await PerfilUsuarioService.obtenerPerfil();
      
      if (perfil != null) {
        setState(() {
          _nombreController.text = perfil.nombreCompleto;
          _emailController.text = perfil.email;
          _telefonoController.text = perfil.telefono;
          _tallerController.text = perfil.nombreTaller;
          if (perfil.fotoPerfil != null) {
            _fotoPerfilUrl = perfil.fotoPerfil;
          }
        });
      }

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error cargando perfil: $e');
      setState(() => _isLoading = false);
    }
  }

  /// Acción principal: Seleccionar imagen desde la galería
  Future<void> _seleccionarImagenGaleria() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _fotoPerfilFile = File(image.path);
          _fotoPerfilUrl = null; 
        });
      }
    } catch (e) {
      _mostrarMensaje('No se pudo abrir la galería: $e');
    }
  }

  /// Acción principal: Capturar foto con la cámara
  Future<void> _tomarFoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _fotoPerfilFile = File(image.path);
          _fotoPerfilUrl = null;
        });
      }
    } catch (e) {
      _mostrarMensaje('No se pudo iniciar la cámara: $e');
    }
  }

  /// Guarda físicamente la imagen en la carpeta de documentos de la app
  Future<String?> _guardarFotoLocal() async {
    if (_fotoPerfilFile == null) return null;

    try {
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'foto_perfil_rio_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final destFile = File('${dir.path}/$fileName');
      await _fotoPerfilFile!.copy(destFile.path);
      return destFile.path;
    } catch (e) {
      debugPrint('Error al guardar archivo local: $e');
      return null;
    }
  }

  /// Resetea la foto de perfil en el estado local
  Future<void> _eliminarFotoPerfil() async {
    setState(() {
      _fotoPerfilFile = null;
      _fotoPerfilUrl = null;
    });
  }

  /// Ejecuta la operación de guardado masivo de datos
  Future<void> _guardarPerfil() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => _isSaving = true);

      String? fotoURL = _fotoPerfilUrl;
      if (_fotoPerfilFile != null) {
        fotoURL = await _guardarFotoLocal();
      }

      final exito = await PerfilUsuarioService.actualizarPerfil(
        nombreCompleto: _nombreController.text.trim(),
        email: _emailController.text.trim(),
        telefono: _telefonoController.text.trim(),
        nombreTaller: _tallerController.text.trim(),
        fotoPerfil: fotoURL,
      );

      if (exito) {
        _mostrarMensaje('Perfil de Rio actualizado!', isError: false);
        setState(() {
          _fotoPerfilUrl = fotoURL;
          _fotoPerfilFile = null;
        });
      } else {
        _mostrarMensaje('Error al intentar guardar los cambios');
      }
    } catch (e) {
      _mostrarMensaje('Error inesperado: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  /// Helper para mostrar SnackBar rápidos
  void _mostrarMensaje(String mensaje, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, textAlign: TextAlign.center),
        backgroundColor: isError ? Colors.red.shade800 : Colors.blue.shade800,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 1,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo adaptado al AppBar
            Image.asset(
              'assets/logo.png',
              height: 45,
              errorBuilder: (_, __, ___) => const Icon(Icons.app_registration),
            ),
            const SizedBox(width: 10),
            Text(
              'Mi Perfil Rio',
              style: TextStyle(
                fontSize: responsiveFont(18, context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Área Circular de Foto
                    _buildCirculoPerfil(),
                    
                    const SizedBox(height: 32),
                    
                    // Secciones de Formulario
                    _buildCabeceraTema('Datos Personales', Icons.person_pin_rounded),
                    const SizedBox(height: 16),
                    _buildInputNombre(),
                    const SizedBox(height: 16),
                    _buildInputTelefono(),
                    const SizedBox(height: 16),
                    _buildInputEmail(),
                    
                    const SizedBox(height: 32),
                    
                    _buildCabeceraTema('Información de Negocio', Icons.business_center_rounded),
                    const SizedBox(height: 16),
                    _buildInputTaller(),
                    
                    const SizedBox(height: 48),
                    
                    // Botón de Acción Principal
                    _buildBotonAccion(),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCabeceraTema(String titulo, IconData icono) {
    return Row(
      children: [
        Icon(icono, color: Colors.blue.shade700, size: 24),
        const SizedBox(width: 12),
        Text(
          titulo,
          style: TextStyle(
            fontSize: responsiveFont(16, context),
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade900,
          ),
        ),
        const Spacer(),
        const Expanded(child: Divider(thickness: 1, indent: 10)),
      ],
    );
  }

  Widget _buildCirculoPerfil() {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blue.shade700, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.1),
                blurRadius: 15,
                spreadRadius: 2,
              )
            ],
          ),
          child: CircleAvatar(
            radius: 65,
            backgroundColor: Colors.grey.shade100,
            backgroundImage: _fotoPerfilFile != null
                ? FileImage(_fotoPerfilFile!)
                : (_fotoPerfilUrl != null && File(_fotoPerfilUrl!).existsSync())
                    ? FileImage(File(_fotoPerfilUrl!))
                    : null,
            child: (_fotoPerfilFile == null && _fotoPerfilUrl == null)
                ? Icon(Icons.person, size: 70, color: Colors.blue.shade200)
                : null,
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: CircleAvatar(
            backgroundColor: Colors.blue.shade700,
            radius: 20,
            child: IconButton(
              icon: const Icon(Icons.camera_alt_rounded, size: 20, color: Colors.white),
              onPressed: _mostrarOpcionesImagen,
            ),
          ),
        ),
      ],
    );
  }

  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Foto de Perfil', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade900)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Biblioteca de Fotos'),
              onTap: () { Navigator.pop(context); _seleccionarImagenGaleria(); },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Colors.blue),
              title: const Text('Cámara en Vivo'),
              onTap: () { Navigator.pop(context); _tomarFoto(); },
            ),
            if (_fotoPerfilFile != null || _fotoPerfilUrl != null)
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: Colors.red),
                title: const Text('Eliminar Imagen Actual', style: TextStyle(color: Colors.red)),
                onTap: () { Navigator.pop(context); _eliminarFotoPerfil(); },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputNombre() {
    return TextFormField(
      controller: _nombreController,
      decoration: _inputDecoration('Nombre Completo', Icons.person_outline),
      validator: (v) => v!.isEmpty ? 'Ingresa tu nombre' : null,
    );
  }

  Widget _buildInputTelefono() {
    return TextFormField(
      controller: _telefonoController,
      keyboardType: TextInputType.phone,
      decoration: _inputDecoration('Número de Contacto', Icons.phone_android_rounded),
    );
  }

  Widget _buildInputEmail() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: _inputDecoration('Correo Electrónico', Icons.alternate_email_rounded),
    );
  }

  Widget _buildInputTaller() {
    return TextFormField(
      controller: _tallerController,
      decoration: _inputDecoration('Nombre de tu Negocio / Empresa', Icons.apartment_rounded),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icono) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icono, color: Colors.blue.shade400),
      filled: true,
      fillColor: Colors.blue.shade50.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.blue.shade100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.blue.shade50),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
      ),
    );
  }

  Widget _buildBotonAccion() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _guardarPerfil,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: _isSaving
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                'GUARDAR CAMBIOS EN RIO',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: responsiveFont(14, context),
                  letterSpacing: 1.1,
                ),
              ),
      ),
    );
  }
}
// FIN ARCHIVO PERFIL USUARIO SCREEN
