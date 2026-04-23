// ════════════════════════════════════════════════════════════
// [INICIO] Clase WallPanelConfig
// ════════════════════════════════════════════════════════════
// Contiene todos los parámetros de entrada para el cálculo
class WallPanelConfig {
  double anchoMuro;
  double altoMuro;
  
  // Datos del panel (editables)
  double anchoPanel;
  double anchoUtil;
  double altoPanel;
  double separacionClips;
  int tornillosPorClip;
  
  // Opciones de instalación
  bool usarRetazos;
  bool instalacionVertical;

  WallPanelConfig({
    required this.anchoMuro,
    required this.altoMuro,
    this.anchoPanel = 0.16,
    this.anchoUtil = 0.155,
    this.altoPanel = 2.90,
    this.separacionClips = 0.50,
    this.tornillosPorClip = 1,
    this.usarRetazos = false,
    this.instalacionVertical = true,
  });
}
// [FIN] Clase WallPanelConfig

// ════════════════════════════════════════════════════════════
// [INICIO] Clase WallPanelResultados
// ════════════════════════════════════════════════════════════
// Almacena los resultados finales para ser mostrados en UI
class WallPanelResultados {
  final int panelesNecesarios;
  final int clipsTotales;
  final int tornillosTotales;
  final int tubosPegamento;
  final double areaM2;
  final double retazoDesperdiciado;
  final int panelesAprovechados;
  final int remateInicial;
  final int remateFinal;
  final int esquineros;

  WallPanelResultados({
    required this.panelesNecesarios,
    required this.clipsTotales,
    required this.tornillosTotales,
    required this.tubosPegamento,
    required this.areaM2,
    required this.retazoDesperdiciado,
    required this.panelesAprovechados,
    required this.remateInicial,
    required this.remateFinal,
    this.esquineros = 0,
  });
}
// [FIN] Clase WallPanelResultados
