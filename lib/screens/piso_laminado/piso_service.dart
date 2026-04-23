class FormulasCalculoPiso {
  static Map<String, double> calcularMateriales(double largo, double ancho) {
    // CUADRO 1: Medidas y M2 APROX
    double medidaMasLargo = largo;
    double medidaCorto = ancho;
    double m2Aprox = medidaMasLargo * medidaCorto;

    // CUADRO 2: Cálculo de piso laminado
    double d8 = 1.22;           // VALOR FIJO
    double e8 = 0.20;           // VALOR FIJO
    double f8 = e8 * d8;        // E8*D8
    double g8 = m2Aprox / f8;   // H3/F8
    double h8 = g8.floor().toDouble();  // REDONDEAR.MENOS(G8;0)

    // CUADRO 3...
    double medidaFijaLargo = 1.22;  // Medida fija largo de piso
    double medidaFijaCorto = 0.2;   // Medida fija corto piso
    double m2PorUnidad = medidaFijaLargo * medidaFijaCorto;  // Se convierte en M2
    double cantidadPisos = m2Aprox / m2PorUnidad;  // Se divide M2 APROX a lo que cubre cada piso
    double pisosRedondeados = cantidadPisos.roundToDouble();  // Se redondea siempre para menos número entero

    // CUADRO 2 sin cambios...

        // CUADRO 3: Cálculo de cajas
        double d13 = h8 / 10;                // H8/10
        double e13 = d13.ceil().toDouble();  // REDONDEAR.MAS(D13;0)

        // CUADRO 4: Cálculo de zócalo
        double d18 = (medidaMasLargo + medidaCorto) * 2;  // (F3+G3)*2
        double e18 = 2.4;                                  // VALOR FIJO
        double f18 = d18 / e18;                           // D18/E18
        double g18 = f18 * 1.08;                          // F18*1.08
        double h18 = g18.ceil().toDouble();               // REDONDEAR.MAS(G18;0)
    
        return {
          'Metros cuadrados': m2Aprox,
          'Cajas necesarias': e13,
          'Zócalos necesarios': h18,
        };
  }
}