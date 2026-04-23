class FormulasCalculoPVC {
  static const double anchoPanel = 0.25;
  static const double largoPanel = 4.25;

  static Map<String, double> calcularMateriales(double largo, double ancho) {
    // CUADRO 1: Cálculo del área total
    double m2Aprox = largo * ancho;

    // CUADRO 2
    double areaPorPanel = anchoPanel * largoPanel; // Actualizado
    double divisionM2 = m2Aprox / areaPorPanel;
    double conPorcentaje = divisionM2 * 1.09;
    double cantidadPaneles = conPorcentaje.ceil().toDouble();

    // CUADRO 3
    double tornillosPorM2 = m2Aprox * 10;
    double paquetesTornillos = tornillosPorM2 / 100;
    double paquetesRedondeados = paquetesTornillos.ceil().toDouble();
    double tornillosNecesarios = paquetesRedondeados * 100;

    return {
      'Metros cuadrados': m2Aprox,
      'Paneles necesarios': cantidadPaneles,
      'Tornillos (unidades)': tornillosNecesarios  // Changed back to match screen's expected name
    };
  }
}