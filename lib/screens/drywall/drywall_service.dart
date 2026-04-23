import 'dart:math';

// Enumeraciones necesarias para el cálculo
enum ModoDrywall {
  tabique,   // Pared / muro divisorio
  cieloRaso, // Techo falso / cielo raso
}

enum TipoTabique {
  gyplacContraplacado,    
  gyplacSuperboard,       
  gyplacAquapanel,        
}

enum RefuerzoEsquinas {
  regular,     
  reforzado,   
  estructural, 
}

class ConfiguracionMateriales {
  double anchoPlancha = 1.22;
  double largoPlancha = 2.44;
  double espesorPlancha = 12.5; 
  double largoRiel = 3.0;
  double anchoRiel = 25.0; 
  double espesorRiel = 0.45; 
  double largoParante = 3.0;
  double anchoParante = 38.0; 
  double espesorParante = 0.45; 
  double rendimientoPintura = 40.0; 
  double rendimientoMasilla = 0.5; 
  int tornillosPorPlancha = 32;
  int tornillosEstructura = 8; 
  double cintaPorMetro = 1.5; 
  double masillaPorMetro = 0.3; 

  ConfiguracionMateriales();
}

class CalculadoraDrywallService {
  static Map<String, dynamic> calcularTabique({
    required double largo,
    required double alto,
    required TipoTabique tipoTabique,
    required ConfiguracionMateriales config,
    required double separacionParantes,
    required double desperdicios,
    required int cantidadEsquinas,
    required RefuerzoEsquinas refuerzoEsquinas,
    required bool panelUnSoloLado,
    required bool conAislante,
    required double rendimientoAislante,
  }) {
    final area = largo * alto;
    if (area <= 0) return {};

    final factorDesperdicio = 1 + desperdicios / 100;
    final areaPlancha = config.anchoPlancha * config.largoPlancha;

    final planchasUnLado = (area * factorDesperdicio / areaPlancha).ceil();
    final lados = panelUnSoloLado ? 1 : 2;
    final planchasTotal = planchasUnLado * lados;

    final largoRielesTotal = 2 * largo;
    final rielesNecesarios = (largoRielesTotal / config.largoRiel).ceil();

    final separacionM = separacionParantes / 100;
    final parantesBase = (largo / separacionM).ceil() + 1;

    int factorEsquina = 1;
    if (refuerzoEsquinas == RefuerzoEsquinas.reforzado) factorEsquina = 2;
    if (refuerzoEsquinas == RefuerzoEsquinas.estructural) factorEsquina = 3;
    
    final parantesEsquinas = cantidadEsquinas * factorEsquina;
    final parantesTotal = parantesBase + parantesEsquinas;

    final tornillosPlancha = planchasTotal * config.tornillosPorPlancha;
    final tornillosEstructura = parantesTotal * config.tornillosEstructura;
    final clavosRieles = (largoRielesTotal / 0.6).ceil();

    final juntasHorizontales = largo * 2;
    final juntasVerticales = (planchasUnLado - 1) * alto;
    final longitudJuntas = (juntasHorizontales + juntasVerticales) * factorDesperdicio;

    final cintaMetros = longitudJuntas * config.cintaPorMetro;
    final masillaKg = longitudJuntas * config.masillaPorMetro;
    final areaTotalPintura = area * lados;

    Map<String, dynamic> materiales = _generarMaterialesTabique(
      tipoTabique: tipoTabique,
      planchasTotal: planchasTotal,
      planchasUnLado: planchasUnLado,
      parantesTotal: parantesTotal,
      rielesNecesarios: rielesNecesarios,
      tornillosPlancha: tornillosPlancha,
      tornillosEstructura: tornillosEstructura,
      clavosRieles: clavosRieles,
      cintaMetros: cintaMetros,
      masillaKg: masillaKg,
      areaTotalPintura: areaTotalPintura,
      config: config
    );

    if (conAislante && rendimientoAislante > 0) {
      materiales['Aislante térmico/acústico'] = {
        'cantidad': (area / rendimientoAislante).ceil(),
        'unidad': 'rollos',
        'descripcion': 'Aislante térmico y acústico',
      };
    }

    materiales['Pintura'] = {
      'cantidad': (areaTotalPintura / config.rendimientoPintura).ceil(),
      'unidad': 'galones',
      'descripcion': 'Pintura para acabado final',
    };

    return {
      'modo': 'tabique',
      'largo': largo,
      'alto': alto,
      'area': area,
      'areaPlancha': areaTotalPintura,
      'desperdicios': desperdicios,
      'lados': lados,
      'materiales': materiales,
      'notasTecnicas': _notasTabique(tipoTabique),
    };
  }

  static Map<String, dynamic> calcularCieloRaso({
    required double largoHab,
    required double anchoHab,
    required ConfiguracionMateriales config,
    required double separacionParantes,
    required double desperdicios,
    required bool conAislante,
    required double rendimientoAislante,
  }) {
    final area = largoHab * anchoHab;
    if (area <= 0) return {};

    final perimetro = 2 * (largoHab + anchoHab);
    final factorDesperdicio = 1 + desperdicios / 100;
    final areaPlancha = config.anchoPlancha * config.largoPlancha;

    final planchas = (area * factorDesperdicio / areaPlancha).ceil();
    final angulosPerimetrales = (perimetro / config.largoRiel).ceil();

    final separacionPrimarios = 1.22;
    final cantidadLineasPrimarias = (anchoHab / separacionPrimarios).ceil() + 1;
    final mlPrimarios = cantidadLineasPrimarias * largoHab;
    final perfilesPrimarios = (mlPrimarios / config.largoParante).ceil();

    final separacionSecM = separacionParantes / 100;
    final cantidadLineasSecundarias = (largoHab / separacionSecM).ceil() + 1;
    final mlSecundarios = cantidadLineasSecundarias * anchoHab;
    final perfilesSecundarios = (mlSecundarios / config.largoRiel).ceil();

    final colgantes = ((area / 1.44) * factorDesperdicio).ceil();
    final tornillosPlancha = planchas * config.tornillosPorPlancha;
    final tornillosEstructura = (perfilesPrimarios + perfilesSecundarios) * config.tornillosEstructura;
    final clavosAngulos = (perimetro / 0.6).ceil();

    final longitudJuntas = (cantidadLineasPrimarias * largoHab + (planchas / cantidadLineasPrimarias).ceil() * anchoHab) * factorDesperdicio;
    final cintaMetros = longitudJuntas * config.cintaPorMetro;
    final masillaKg = longitudJuntas * config.masillaPorMetro;

    Map<String, dynamic> materiales = {
      'Planchas GYPLAC ST': {
        'cantidad': planchas,
        'unidad': 'unidades',
        'descripcion': 'Placa GYPLAC ST ${config.anchoPlancha} x ${config.largoPlancha} m',
      },
      'Ángulos perimetrales': {
        'cantidad': angulosPerimetrales,
        'unidad': 'unidades',
        'descripcion': 'Ángulo perimetral ${config.largoRiel}m',
      },
      'Perfiles primarios': {
        'cantidad': perfilesPrimarios,
        'unidad': 'unidades',
        'descripcion': 'Parante como perfil primario',
      },
      'Perfiles secundarios': {
        'cantidad': perfilesSecundarios,
        'unidad': 'unidades',
        'descripcion': 'Riel como perfil secundario',
      },
      'Colgantes': {
        'cantidad': colgantes,
        'unidad': 'unidades',
        'descripcion': 'Varilla roscada con fijación',
      },
      'Tornillos plancha': {'cantidad': tornillosPlancha, 'unidad': 'unidades'},
      'Tornillos estructura': {'cantidad': tornillosEstructura, 'unidad': 'unidades'},
      'Fijaciones rápidas': {'cantidad': clavosAngulos, 'unidad': 'unidades'},
      'Cinta papel': {'cantidad': (cintaMetros / 75).ceil(), 'unidad': 'rollos'},
      'Masilla juntas': {'cantidad': masillaKg.ceil(), 'unidad': 'kg'},
    };

    return {
      'modo': 'cieloRaso',
      'largo': largoHab,
      'ancho': anchoHab,
      'area': area,
      'materiales': materiales,
      'notasTecnicas': [
        '• Perfiles primarios paralelos al lado más largo',
        '• Colgantes cada 1.2m aproximadamente',
        '• Ángulo perimetral en todo el contorno'
      ],
    };
  }

  static Map<String, dynamic> _generarMaterialesTabique({
    required TipoTabique tipoTabique,
    required int planchasTotal,
    required int planchasUnLado,
    required int parantesTotal,
    required int rielesNecesarios,
    required int tornillosPlancha,
    required int tornillosEstructura,
    required int clavosRieles,
    required double cintaMetros,
    required double masillaKg,
    required double areaTotalPintura,
    required ConfiguracionMateriales config,
  }) {
    Map<String, dynamic> res = {
      'Parantes metálicos': {'cantidad': parantesTotal, 'unidad': 'unidades'},
      'Rieles metálicos': {'cantidad': rielesNecesarios, 'unidad': 'unidades'},
      'Tornillos plancha': {'cantidad': tornillosPlancha, 'unidad': 'unidades'},
      'Tornillos estructura': {'cantidad': tornillosEstructura, 'unidad': 'unidades'},
      'Clavos fulminantes': {'cantidad': clavosRieles, 'unidad': 'unidades'},
      'Cinta papel': {'cantidad': (cintaMetros / 75).ceil(), 'unidad': 'rollos'},
      'Masilla juntas': {'cantidad': masillaKg.ceil(), 'unidad': 'kg'},
    };

    if (tipoTabique == TipoTabique.gyplacContraplacado) {
      res['Planchas GYPLAC ST'] = {'cantidad': planchasTotal, 'unidad': 'unidades'};
    } else if (tipoTabique == TipoTabique.gyplacSuperboard) {
      res['Planchas GYPLAC ST'] = {'cantidad': planchasUnLado, 'unidad': 'unidades'};
      res['Planchas SUPERBOARD'] = {'cantidad': planchasUnLado, 'unidad': 'unidades'};
    } else {
      res['Planchas GYPLAC ST'] = {'cantidad': planchasUnLado, 'unidad': 'unidades'};
      res['AQUAPANEL'] = {'cantidad': planchasUnLado, 'unidad': 'unidades'};
    }
    return res;
  }

  static List<String> _notasTabique(TipoTabique tipo) {
    return [
      '• Se recomienda espaciamiento de parantes cada 40cm',
      '• Las esquinas llevan parantes adicionales para refuerzo',
      '• Aplicar cinta y masilla solo en juntas de Gyplac'
    ];
  }
}
