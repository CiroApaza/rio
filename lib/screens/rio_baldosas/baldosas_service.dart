class FormulasCalculo {
  // Constantes para cálculos (en metros)
  static const double espaciamientoBase = 0.61;
  static const double teePrimario = 3.66;

  // CUADRO 1: Medidas y Área Aproximada
  // F4: Medida más larga, G4: Medida más corta, H4: M2 APROX (F4 * G4)
  // CUADRO 1: Medidas y Área Aproximada
  static Map<String, double> calcularCuadro1(double medidaLarga, double medidaCorta) {
    // F4 * G4 = 6 * 5 = 30
    double h2Aprox = medidaLarga * medidaCorta;
    
    return {
      'medidaLarga': medidaLarga,     // 6 metros
      'medidaCorta': medidaCorta,     // 5 metros
      'h2Aprox': h2Aprox              // 30 m²
    };
  }

  // CUADRO 2: Múltiplos de 0.61m
  // F8: MULT(0.SUPERIOR(F4,0.61)), G8: MULT(0.SUPERIOR(G4,0.61))
  // CUADRO 2: Múltiplos de 0.61m
  static Map<String, double> calcularCuadro2(double largo, double ancho) {
    // F8: Encontrar múltiplo superior más cercano de 0.61m para largo
    double multiplo1 = (largo / 0.61).ceil() * 0.61;    // 6.10
    
    // G8: Encontrar múltiplo superior más cercano de 0.61m para ancho
    double multiplo2 = (ancho / 0.61).ceil() * 0.61;    // 5.49
    
    // H8: Multiplicación de F8 x G8
    double h2Presiso = multiplo1 * multiplo2;           // 33.489
    
    return {
      'multiplo1': multiplo1,      // F8: 6.10
      'multiplo2': multiplo2,      // G8: 5.49
      'h2Presiso': h2Presiso      // H8: 33.489
    };
  }

  // CUADRO 3: Cantidad de Baldosas
  static Map<String, double> calcularCuadro3(double largo, double ancho) {
    final medidasCuadro2 = calcularCuadro2(largo, ancho);
    // Obtenemos los valores del cuadro 2
    final largoAjustado = medidasCuadro2['multiplo1'] ?? largo;    // F8: 6.10
    final anchoAjustado = medidasCuadro2['multiplo2'] ?? ancho;    // G8: 5.49
    
    // F12 = F8/0.61 (6.10/0.61 = 10)
    double cantidadLargo = largoAjustado / 0.61;
    
    // G12 = G8/0.61 (5.49/0.61 = 9)
    double cantidadAncho = anchoAjustado / 0.61;
    
    // H12 = F12 * G12 (10 * 9 = 90)
    double cantidadTotal = cantidadLargo * cantidadAncho;
    
    return {
      'cantidadLargo': cantidadLargo,        // 10 baldosas
      'cantidadAncho': cantidadAncho,        // 9 baldosas
      'cantidadBaldosas': cantidadTotal      // 90 baldosas totales
    };
  }

  // CUADRO 4: Ángulo Perimetral
  static Map<String, double> calcularCuadro4(double largo, double ancho) {
    // F16: Perímetro = (largo + ancho) × 2
    double perimetro = 2 * (largo + ancho);              // 22 metros
    
    // G16: Perímetro dividido entre 3m (longitud del ángulo)
    double divisionPorTres = perimetro / 3;              // 7.333333
    
    // H16: Agregar 4% para faltante
    double conCuatroPorciento = divisionPorTres * 1.04;  // 7.63
    
    // I16: Redondear hacia arriba para obtener cantidad de ángulos
    double cantidadAngulos = conCuatroPorciento.ceil().toDouble(); // 8
    
    return {
      'perimetro': perimetro,                // 22
      'divisionPorTres': divisionPorTres,    // 7.333333
      'conCuatroPorciento': conCuatroPorciento, // 7.63
      'cantidadAngulos': cantidadAngulos     // 8
    };
  }

  // CUADRO 5: TEE Primario
  static Map<String, double> calcularTeePrimario(double largo, double ancho) {
    final medidasCuadro2 = calcularCuadro2(largo, ancho);
    final largoAjustado = medidasCuadro2['multiplo1'] ?? largo;    // F8: 6.10
    final anchoAjustado = medidasCuadro2['multiplo2'] ?? ancho;    // G8: 5.49
    
    // E20: (F8/1.22)-1
    double divisionInicial = (largoAjustado / 1.22) - 1;           // 4.0
    
    // F20: REDONDEAR.MENOS(E20)
    double divisionLargo = divisionInicial.floor().toDouble();      // 4
    
    // G20: G8/3.66
    double divisionAncho = anchoAjustado / 3.66;                   // 1.50
    
    // H20: REDONDEAR.MAS(G20)
    double cantidadTeePrimario = divisionAncho.ceil().toDouble();  // 2
    
    // I20: H20 * F20
    double cantidadTotal = cantidadTeePrimario * divisionLargo;    // 8
    
    return {
      'divisionInicial': divisionInicial,       // 4.0
      'divisionLargo': divisionLargo,           // 4
      'divisionAncho': divisionAncho,           // 1.50
      'cantidadTeePrimario': cantidadTeePrimario, // 2
      'cantidadTotal': cantidadTotal            // 8
    };
  }

  // Ajustes similares para los demás métodos...
  // CUADRO 6: TEE Secundario 1.22m
  static Map<String, double> calcularTeeSecundario(double largo, double ancho) {
    final medidasCuadro2 = calcularCuadro2(largo, ancho);
    final largoAjustado = medidasCuadro2['multiplo1'] ?? largo;    // F8: 6.10
    final anchoAjustado = medidasCuadro2['multiplo2'] ?? ancho;    // G8: 5.49
    
    // E24: F8/1.22
    double divisionInicial = largoAjustado / 1.22;                 // 5
    
    // F24: REDONDEAR.MAS(E24)
    double largoRedondeado = divisionInicial.ceil().toDouble();    // 5
    
    // G24: (G8/0.61)-1
    double divisionCorto = (anchoAjustado / 0.61) - 1;            // 8
    
    // I24: G24 * F24
    double cantidadTotal = divisionCorto * largoRedondeado;       // 40
    
    return {
      'divisionInicial': divisionInicial,     // 5
      'largoRedondeado': largoRedondeado,     // 5
      'divisionCorto': divisionCorto,         // 8
      'cantidadTotal': cantidadTotal          // 40
    };
  }

  // CUADRO 7: TEE Terciario 0.61m
  static Map<String, double> calcularTeeTerciario(double largo, double ancho) {
    final medidasCuadro2 = calcularCuadro2(largo, ancho);
    final largoAjustado = medidasCuadro2['multiplo1'] ?? largo;    // F8: 6.10
    final anchoAjustado = medidasCuadro2['multiplo2'] ?? ancho;    // G8: 5.49
    
    // E28: F8/1.22
    double divisionInicial = largoAjustado / 1.22;                 // 5
    
    // F28: REDONDEAR.MENOS(E28)
    double largoRedondeado = divisionInicial.floor().toDouble();   // 4
    
    // G28: G8/0.61
    double divisionCorto = anchoAjustado / 0.61;                  // 9
    
    // I28: G28 * F28
    double cantidadTotal = divisionCorto * largoRedondeado;       // 36
    
    return {
      'divisionInicial': divisionInicial,     // 5
      'largoRedondeado': largoRedondeado,     // 4
      'divisionCorto': divisionCorto,         // 9
      'cantidadTotal': cantidadTotal          // 36
    };
  }

  // CUADRO 8: Clavo y Fulminante
  static Map<String, double> calcularInsumosFijacion(double anguloPerimetral) {
    // E32: I16 * 3 (cantidad de ángulos × 3)
    double puntosFijacion = anguloPerimetral * 3;           // 24 puntos
    
    // F32: E32/0.45
    double divisionCm = puntosFijacion / 0.45;             // 53.33 cm
    
    // G32: F32/100
    double cantidadCajasSinRedondear = divisionCm / 100;   // 0.5333
    
    // H32: REDONDEAR.MAS(G32)
    double cantidadCajas = cantidadCajasSinRedondear.ceil().toDouble(); // 1
    
    return {
      'puntosFijacion': puntosFijacion,              // 24
      'divisionCm': divisionCm,                      // 53.33
      'cantidadCajasSinRedondear': cantidadCajasSinRedondear, // 0.5333
      'cantidadCajas': cantidadCajas                 // 1
    };
  }

  // CUADRO 9: Alambre N°18
  static Map<String, double> calcularAlambre(double areaAprox) {
    // E36: H4 * 3 (área aproximada × 3)
    double areaPorTres = areaAprox * 3;                    // 90 metros
    
    // F36: E36/80
    double kilosAlambre = areaPorTres / 80;                // 1.125 kilos
    
    // G36: REDONDEAR.MAS(F36)
    double kilosRedondeado = kilosAlambre.ceil().toDouble(); // 2 kilos
    
    return {
      'areaPorTres': areaPorTres,         // 90
      'kilosAlambre': kilosAlambre,       // 1.125
      'kilosRedondeado': kilosRedondeado  // 2
    };
  }
}