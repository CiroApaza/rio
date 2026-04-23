// [INICIO] Clase MarmolService
// Lógica para el cálculo de láminas de mármol UV y sus insumos de instalación.

import 'dart:math';

class MarmolService {
  // Medidas estándar de la plancha (según usuario)
  static const double anchoPlancha = 1.20;
  static const double largoPlancha = 2.90;
  static const double areaPlancha = anchoPlancha * largoPlancha; 

  /// Calcula los materiales necesarios para el revestimiento
  static Map<String, dynamic> calcular({
    required double anchoPared,
    required double altoPared,
    required int esquinas,
    double desperdicio = 5.0,
  }) {
    final areaTotal = anchoPared * altoPared;
    if (areaTotal <= 0) return {};

    final factorD = 1 + (desperdicio / 100);

    // 1. Cálculo de Láminas
    // Dividimos el área total con desperdicio entre el área de la plancha
    final cantidadLaminas = (areaTotal * factorD / areaPlancha).ceil();

    // 2. Cálculo de Adhesivo (Silicona en tubo)
    // Regla: 2 tubos de silicona por cada lámina calculada
    final cantidadSiliconas = cantidadLaminas * 2;

    // 3. Accesorios (Esquineros / Perfiles terminales)
    // Se asume un perfil por cada esquina (altura estándar 2.90m concuerda con la plancha)
    final cantidadPerfiles = esquinas;

    return {
      'areaTotal': areaTotal,
      'materiales': {
        'Láminas de Mármol (1.20x2.90m)': {
          'cantidad': cantidadLaminas,
          'unidad': 'planchas',
          'descripcion': 'Lámina UV decorativa'
        },
        'Silicona en Tubo (Adhesivo)': {
          'cantidad': cantidadSiliconas,
          'unidad': 'tubos',
          'descripcion': '2 tubos por cada lámina'
        },
        'Perfiles / Esquineros (2.90m)': {
          'cantidad': cantidadPerfiles,
          'unidad': 'unidades',
          'descripcion': 'Para terminaciones de esquinas'
        },
      },
      'datosIngresados': {
        'ancho': anchoPared,
        'alto': altoPared,
        'esquinas': esquinas
      }
    };
  }
}
// [FIN] Clase MarmolService
