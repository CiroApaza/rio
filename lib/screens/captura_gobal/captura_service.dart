import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:typed_data';

// SERVICIO DE CAPTURA DE PANTALLA
class CapturaService {
  // Controlador para captura de pantalla
  final ScreenshotController _controladorCaptura = ScreenshotController();

  // Obtener el controlador para usarlo en las pantallas
  ScreenshotController obtenerControlador() {
    return _controladorCaptura;
  }

  // Compartir la captura de los resultados
  Future<void> compartirCaptura(BuildContext context, String tipoCalculo) async {
    try {
      // Captura la pantalla actual de los resultados
      final Uint8List? bytes = await _controladorCaptura.capture();
      if (bytes != null) {
        // Crea un archivo temporal con la captura
        final tempFile = XFile.fromData(
          bytes,
          mimeType: 'image/png',
          name: 'resultado_${tipoCalculo.toLowerCase()}.png',
        );
        
        // Texto personalizado según el tipo de cálculo
        String textoCompartir = '';
        switch (tipoCalculo.toLowerCase()) {
          case 'baldosas':
            textoCompartir = '🔩 Resultado de mi cálculo de baldosas. ¡Calcula el tuyo también!';
            break;
          case 'panel_pvc':
            textoCompartir = '📋 Resultado de mi cálculo de Panel PVC. ¡Calcula el tuyo también!';
            break;
          case 'piso':
            textoCompartir = '🏠 Resultado de mi cálculo de Piso Premium. ¡Calcula el tuyo también!';
            break;
          default:
            textoCompartir = '📊 Resultado de mi cálculo de materiales. ¡Calcula el tuyo también!';
        }
        
        // Comparte el archivo
        await Share.shareXFiles(
          [tempFile],
          text: textoCompartir
        );
      }
    } catch (e) {
      // Muestra mensaje de error si falla el compartir
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al compartir el resultado de $tipoCalculo')),
        );
      }
    }
  }
} 