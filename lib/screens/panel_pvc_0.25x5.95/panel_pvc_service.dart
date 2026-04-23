class FormulasCalculoPVC {
  static const double anchoPanel = 0.25;
  static const double largoPanel = 5.95;

  static Map<String, double> calcularMateriales(double largo, double ancho) {
    // CUADRO 1: Cálculo del área total (M2 APROX)
    double m2Aprox = largo * ancho;

    // CUADRO 2: Cálculo de paneles
    double areaPorPanel = largoPanel * anchoPanel;
    double divisionM2 = m2Aprox / areaPorPanel;
    double conPorcentaje = divisionM2 * 1.04;
    double cantidadPaneles = conPorcentaje.ceil().toDouble();  // Convertido a double

    // CUADRO 3: Cálculo de tornillos
    double tornillosPorM2 = m2Aprox * 10;
    double paquetesTornillos = tornillosPorM2 / 100;
    double paquetesRedondeados = paquetesTornillos.ceil().toDouble();  // Convertido a double
    double tornillosNecesarios = paquetesRedondeados * 100;

    return {
      'Metros cuadrados': m2Aprox,
      'Paneles necesarios': cantidadPaneles,
      'Tornillos (unidades)': tornillosNecesarios
    };
  }
}