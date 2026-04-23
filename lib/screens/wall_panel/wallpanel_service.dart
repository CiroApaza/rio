// ════════════════════════════════════════════════════════════
// [INICIO] Clase WallPanelService
// ════════════════════════════════════════════════════════════
// Procesa toda la lógica matemática del módulo Wall Panel.

import 'dart:math';
import 'wallpanel_model.dart';

class WallPanelService {
  
  /// Realiza el cálculo integral basándose en la configuración provista
  static WallPanelResultados calcular(WallPanelConfig config) {
    
    // --- 1. CÁLCULO DE ÁREA ---
    final areaM2 = config.anchoMuro * config.altoMuro;

    // --- 2. CÁLCULO DE PANELES (BASADO EN ANCHO ÚTIL) ---
    // Determinamos cuántas tiras verticales caben en el ancho del muro
    final panelesPorAncho = (config.anchoMuro / config.anchoUtil).ceil();
    
    int panelesTotales = panelesPorAncho;
    int panelesAprovechados = 0;
    double metrosSobrantesTotales = 0.0;

    // --- 3. LÓGICA DE APROVECHAMIENTO DE RETAZOS ---
    if (config.usarRetazos && config.altoPanel > config.altoMuro) {
      // Metros que sobran de cada panel entero
      final sobrantePorPanel = config.altoPanel - config.altoMuro;
      metrosSobrantesTotales = panelesPorAncho * sobrantePorPanel;
      
      // Cuántos tramos completos de muro podemos cubrir con esos retazos unidos
      panelesAprovechados = (metrosSobrantesTotales / config.altoMuro).floor();
      
      // Restamos los paneles que ahorramos gracias a los retazos
      panelesTotales = panelesPorAncho - panelesAprovechados;
    }

    // --- 4. CÁLCULO DE FIJACIÓN (CLIPS Y TORNILLOS) ---
    // Determinamos cuántos clips lleva cada panel según la altura del muro
    // +1 para asegurar el clip inicial/inferior
    final clipsPorFila = (config.altoMuro / config.separacionClips).ceil() + 1;
    
    final clipsTotales = panelesPorAncho * clipsPorFila;
    final tornillosTotales = clipsTotales * config.tornillosPorClip;

    // --- 5. CÁLCULO DE PEGAMENTO ---
    // Instrucción: 0.25 tubos por panel (1 tubo para cada 4 paneles)
    final tubosPegamento = (panelesTotales * 0.25).ceil();

    // --- 6. ACCESORIOS DE REMATE ---
    const remateInicial = 1;
    const remateFinal = 1;

    return WallPanelResultados(
      panelesNecesarios: panelesTotales,
      clipsTotales: clipsTotales,
      tornillosTotales: tornillosTotales,
      tubosPegamento: tubosPegamento,
      areaM2: areaM2,
      retazoDesperdiciado: config.usarRetazos ? (metrosSobrantesTotales % config.altoMuro) : 0.0,
      panelesAprovechados: panelesAprovechados,
      remateInicial: remateInicial,
      remateFinal: remateFinal,
    );
  }
}
// [FIN] Clase WallPanelService
