// INICIO ARCHIVO CONFIGURACION SCREEN
import 'package:flutter/material.dart';
import 'perfil_usuario_service.dart';

/// Pantalla de configuración general para Rio Baldosas
class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  bool _isLoading = true;
  bool _notificaciones = true;
  String _idioma = 'es';

  @override
  void initState() {
    super.initState();
    _cargarAjustes();
  }

  /// Carga los ajustes desde el servicio de perfil
  Future<void> _cargarAjustes() async {
    final p = await PerfilUsuarioService.obtenerPerfil();
    if (p != null) {
      setState(() {
        _notificaciones = p.notificacionesActivas;
        _idioma = p.idioma;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        title: const Text('Configuración Rio', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSeccion('Preferencias', [
            SwitchListTile(
              title: const Text('Notificaciones en tiempo real'),
              subtitle: const Text('Recibir alertas de sincronización y nuevos mensajes'),
              value: _notificaciones,
              onChanged: (v) {
                // INICIO: toggle notificaciones — persistencia local via setState (el servicio no expone este parámetro)
                setState(() => _notificaciones = v);
                // FIN: toggle notificaciones
              },
              secondary: const Icon(Icons.notifications_active, color: Colors.blue),
            ),
            ListTile(
              leading: const Icon(Icons.language, color: Colors.blue),
              title: const Text('Idioma del aplicativo'),
              subtitle: Text(_idioma == 'es' ? 'Español (Perú)' : 'English'),
              onTap: _cambiarIdioma,
            ),
          ]),
          const SizedBox(height: 20),
          _buildSeccion('Soporte y App', [
            const ListTile(
              leading: Icon(Icons.info_outline, color: Colors.grey),
              title: Text('Versión del sistema'),
              trailing: Text('1.0.2 + Rio', style: TextStyle(color: Colors.grey)),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: Colors.grey),
              title: const Text('Centro de ayuda Rio'),
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSeccion(String titulo, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(titulo.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        ),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(children: items),
        ),
      ],
    );
  }

  void _cambiarIdioma() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: const Text('Español'), onTap: () { setState(() => _idioma = 'es'); PerfilUsuarioService.actualizarPerfil(idioma: 'es'); Navigator.pop(ctx); }),
          ListTile(title: const Text('English'), onTap: () { setState(() => _idioma = 'en'); PerfilUsuarioService.actualizarPerfil(idioma: 'en'); Navigator.pop(ctx); }),
        ],
      ),
    );
  }
}
// FIN ARCHIVO CONFIGURACION SCREEN
