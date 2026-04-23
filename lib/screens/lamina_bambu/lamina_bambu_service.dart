// [INICIO] Clase LaminaBambuService
// Lógica para el cálculo de láminas de Bambú/Espejo e insumos.

import 'dart:math';

class LaminaBambuService {
  static const double anchoPlancha = 1.20;
  static const double largoPlancha = 2.90;
  static const double areaPlancha = anchoPlancha * largoPlancha; 

  static Map<String, dynamic> calcular({
    required double anchoPared,
    required double altoPared,
    double desperdicio = 5.0,
  }) {
    final areaTotal = anchoPared * altoPared;
    if (areaTotal <= 0) return {};

    final factorD = 1 + (desperdicio / 100);
    final cantidadLaminas = (areaTotal * factorD / areaPlancha).ceil();
    final cantidadSiliconas = cantidadLaminas * 2; // Regla 2:1

    return {
      'areaTotal': areaTotal,
      'materiales': {
        'Láminas de Bambú (1.20x2.90m)': {
          'cantidad': cantidadLaminas,
          'unidad': 'planchas',
          'descripcion': 'Material decorativo premium'
        },
        'Silicona (Adhesivo)': {
          'cantidad': cantidadSiliconas,
          'unidad': 'tubos',
          'descripcion': 'Fijación de alta resistencia'
        },
      }
    };
  }
}
// [FIN] Clase LaminaBambuService
