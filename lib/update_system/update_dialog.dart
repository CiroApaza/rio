// Importaciones necesarias y fijas
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// CLASE 3: Diálogo de Actualización - Final e inmutable
final class UpdateDialog extends StatelessWidget {
  // Variables finales requeridas para versiones
  final String currentVersion;
  final String newVersion;
  
  // URL final de Play Store
  final String _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.riodecoration.app';
  
  // Constructor constante e inmutable
  const UpdateDialog({
    required this.currentVersion,
    required this.newVersion,
    super.key,
  });

  // Método para lanzar Play Store
  Future<void> _launchPlayStore() async {
    final Uri url = Uri.parse(_playStoreUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('No se pudo abrir Play Store');
    }
  }

  // Constructor del widget - Interfaz inmutable
  @override
  Widget build(BuildContext context) {
    // Dimensiones finales para espaciado
    final double espaciadoVertical = 8.0;
    final double espaciadoTexto = 16.0;

    return AlertDialog(
      title: const Text('Actualización Disponible'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Información de versiones
          Text('Versión instalada: $currentVersion'),
          SizedBox(height: espaciadoVertical),
          Text('Nueva versión: $newVersion'),
          SizedBox(height: espaciadoTexto),
          // Mensaje informativo
          const Text(
            'Hay una nueva versión de Rio Decoration disponible con mejoras y nuevas funciones.',
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
      // Botones de acción finales
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Más tarde'),
        ),
        ElevatedButton(
          onPressed: () {
            _launchPlayStore();
            Navigator.pop(context);
          },
          child: const Text('Actualizar ahora'),
        ),
      ],
    );
  }
}