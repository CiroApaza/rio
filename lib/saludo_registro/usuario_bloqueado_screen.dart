// INICIO: archivo usuario_bloqueado_screen.dart
// Pantalla que se muestra cuando el super admin desactivo (activo=0) al
// usuario desde el panel web. La app queda inutilizable hasta que el
// super admin lo reactive. La unica accion disponible es contactar al
// equipo tecnico por WhatsApp.

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../usuario_rio/usuario_servicio.dart';

// INICIO: constante numero del equipo tecnico
// Numero del equipo de programacion (clave.pe / Rio Decoration). Es el
// que aparece en la pagina web como soporte tecnico.
const String _kCelularSoporte = '51925251004';
// FIN: constante numero del equipo tecnico

// INICIO: clase UsuarioBloqueadoScreen
class UsuarioBloqueadoScreen extends StatelessWidget {
  const UsuarioBloqueadoScreen({super.key});

  Future<void> _abrirWhatsApp(BuildContext context) async {
    final usuario = UsuarioServicio.instancia.actual;
    final celular = usuario?.celular ?? '';
    final nombre = usuario?.nombre ?? '';
    final mensaje = Uri.encodeComponent(
      'Hola, soy $nombre (celular $celular). '
      'Mi aplicativo Rio esta bloqueado y quisiera habilitarlo.',
    );
    final url = Uri.parse('https://wa.me/$_kCelularSoporte?text=$mensaje');
    try {
      final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir WhatsApp')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir WhatsApp')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // bloquea el back fisico
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/logo.png', height: 110),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline,
                          color: Colors.red.shade700, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Cuenta bloqueada',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Tu acceso a Rio Decoration esta\ntemporalmente suspendido',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Para reactivar tu cuenta comunicate con\n'
                  'nuestro equipo de soporte tecnico.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 2,
                    ),
                    icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 24),
                    label: const Text(
                      'Contactar soporte tecnico',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => _abrirWhatsApp(context),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '+$_kCelularSoporte',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  'Rio Decoration  -  by clave.pe',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// FIN: clase UsuarioBloqueadoScreen
// FIN: archivo usuario_bloqueado_screen.dart
