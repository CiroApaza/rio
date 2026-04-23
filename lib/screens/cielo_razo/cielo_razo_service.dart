// [INICIO] Clase CieloRazoService
// Este servicio maneja la lógica técnica y matemática para techos suspendidos.

import 'dart:math';

/// Enumeración para los tipos de cobertura del techo
enum TipoCobertura {
  pvc_025_595, // Panel PVC 0.25 x 5.95m
  pvc_030_500, // Panel PVC 0.30 x 5.0m (Nuevo)
  pvc_025_425, // Panel PVC 0.25 x 4.25m
  placaYeso,   // Placa de Drywall / Yeso
  soloEstructura, // Solo perfiles metálicos
}

class CieloRazoService {
  
  /// Realiza el cálculo integral del cielo razo
  /// [largo] y [ancho] de la habitación en metros
  static Map<String, dynamic> calcular({
    required double largo,
    required double ancho,
    required TipoCobertura cobertura,
    double desperdicio = 5.0,
  }) {
    final area = largo * ancho;
    final perimetro = 2 * (largo + ancho);
    final factorD = 1 + (desperdicio / 100);

    // --- 1. ESTRUCTURA (RIEL Y PARANTE) ---
    // Rieles perimetrales (3 metros cada uno)
    final rieles = (perimetro / 3.0 * factorD).ceil();
    
    // Parantes (separación estándar cada 61cm para techos)
    final cantidadLineasParantes = (largo / 0.61).ceil() + 1;
    final mlParantes = cantidadLineasParantes * ancho;
    final parantes = (mlParantes / 3.0 * factorD).ceil();

    // --- 2. SUSPENSIÓN (VELAS / ALAMBRE) ---
    // Según instrucciones: 2 velas por m2
    final cantidadVelas = (area * 2).ceil();
    // Altura promedio de 1.25m por vela (proyectado)
    final metrosAlambre = cantidadVelas * 1.25;
    // Conversión a KG (según Rio Baldosas: 80m por kilo)
    final kilosAlambre = (metrosAlambre / 80).ceil();

    // --- 3. COBERTURA (TAPA) ---
    int cantidadPlacas = 0;
    String unidadTapa = "unidades";
    String nombreTapa = "";

    switch (cobertura) {
      case TipoCobertura.pvc_025_595:
        nombreTapa = "Panel PVC 0.25 x 5.95m";
        cantidadPlacas = (area / (0.25 * 5.95) * factorD).ceil();
        break;
      case TipoCobertura.pvc_030_500:
        nombreTapa = "Panel PVC 0.30 x 5.0m";
        cantidadPlacas = (area / (0.30 * 5.0) * factorD).ceil();
        break;
      case TipoCobertura.pvc_025_425:
        nombreTapa = "Panel PVC 0.25 x 4.25m";
        cantidadPlacas = (area / (0.25 * 4.25) * factorD).ceil();
        break;
      case TipoCobertura.placaYeso:
        nombreTapa = "Placa de Yeso 1.22 x 2.44m";
        cantidadPlacas = (area / (1.22 * 2.44) * factorD).ceil();
        break;
      case TipoCobertura.soloEstructura:
        nombreTapa = "Ninguno (Solo Hueso)";
        cantidadPlacas = 0;
        break;
    }

    // --- 4. FIJACIÓN Y REDONDEO (CAJAS DE 100) ---
    // Clavos fulminantes: 1 por metro de ángulo + 1 por vela
    final totalClavos = (perimetro + cantidadVelas).ceil();
    final cajasFulminantes = (totalClavos / 100).ceil();

    // Tornillos: Depende de la cobertura
    int tornillosRequeridos = 0;
    if (cobertura == TipoCobertura.placaYeso) {
      tornillosRequeridos = (cantidadPlacas * 30).ceil(); // ~30 por placa
    } else if (cobertura != TipoCobertura.soloEstructura) {
      tornillosRequeridos = (cantidadPlacas * 6).ceil(); // ~6 por panel PVC
    }
    // Tornillos para unir estructura (parante a riel)
    tornillosRequeridos += (parantes * 4); 

    final cajasTornillos = (tornillosRequeridos / 100).ceil();

    return {
      'area': area,
      'perimetro': perimetro,
      'materiales': {
        'Rieles metálicos (3m)': {'cantidad': rieles, 'unidad': 'uds'},
        'Parantes metálicos (3m)': {'cantidad': parantes, 'unidad': 'uds'},
        'Velas (Sujeción)': {'cantidad': cantidadVelas, 'unidad': 'puntos'},
        'Alambre #18': {'cantidad': kilosAlambre, 'unidad': 'kg'},
        if (cobertura != TipoCobertura.soloEstructura)
          nombreTapa: {'cantidad': cantidadPlacas, 'unidad': unidadTapa},
        'Cajas Fulminantes (x100)': {'cantidad': cajasFulminantes, 'unidad': 'cajas'},
        'Cajas Tornillos (x100)': {'cantidad': cajasTornillos, 'unidad': 'cajas'},
      },
      'resumen': {
        'cobertura': nombreTapa,
        'totalPuntos': cantidadVelas,
      }
    };
  }
}
// [FIN] Clase CieloRazoService
