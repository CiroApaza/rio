// INICIO: archivo baldosas_screen.dart
// Pantalla de ingreso de medidas para calcular materiales de cielorraso
// con baldosas. Al presionar "Calcular" arma la lista de ItemCalculadora
// jalando los precios y descripciones del catálogo Rio y navega a la
// pantalla-resultado unificada (CotizacionDesdeCalculadora).

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../catalogo_rio/catalogo_servicio.dart';
import '../../catalogo_rio/producto_modelo.dart';
import '../../cotizador_rio/cotizacion_desde_calculadora.dart';
import 'baldosas_service.dart';
import 'baldosas_manual_screen.dart';

// INICIO: constantes - códigos fijos del catálogo para esta calculadora
// Si algún día estos códigos cambian en el catálogo Rio se actualizan acá.
const String _codigoBaldosaReferencia = 'CI014';
const String _codigoAnguloPerimetral = 'CI032';
const String _codigoTeePrimario     = 'CI033';
const String _codigoTeeSecundario   = 'CI034';
const String _codigoTeeTerciario    = 'CI035';
const String _codigoCajaFulminantes = 'CI036';
const String _codigoCajaClavos      = 'CI037';
const String _codigoAlambreN18      = 'CI039';
// FIN: constantes

class BaldosasScreen extends StatefulWidget {
  const BaldosasScreen({super.key});

  @override
  State<BaldosasScreen> createState() => _BaldosasScreenState();
}

class _BaldosasScreenState extends State<BaldosasScreen> {
  // INICIO: controladores de campos
  final TextEditingController _codigoBaldosaController =
      TextEditingController(text: _codigoBaldosaReferencia);
  final TextEditingController _largoController = TextEditingController();
  final TextEditingController _anchoController = TextEditingController();
  // FIN

  bool _calculando = false;

  @override
  void dispose() {
    _codigoBaldosaController.dispose();
    _largoController.dispose();
    _anchoController.dispose();
    super.dispose();
  }

  Widget _buildWebLink() {
    return InkWell(
      onTap: () async {
        final Uri url = Uri.parse('https://www.riodecoration.com');
        if (!await launchUrl(url)) {
          throw Exception('Could not launch URL');
        }
      },
      child: const Text(
        'www.riodecoration.com',
        style: TextStyle(
          color: Colors.blue,
          decoration: TextDecoration.underline,
          fontSize: 16,
        ),
      ),
    );
  }

  // INICIO: acción principal: calcular y navegar
  Future<void> _calcularYNavegar() async {
    final double largo = double.tryParse(_largoController.text) ?? 0;
    final double ancho = double.tryParse(_anchoController.text) ?? 0;
    final String codigoBaldosaIngresado =
        _codigoBaldosaController.text.trim().toUpperCase();

    // Validación mínima de medidas
    if (largo <= 0 || ancho <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa medidas válidas (largo y ancho en metros)')),
      );
      return;
    }

    setState(() => _calculando = true);

    // Cálculos matemáticos (sin tocar el service existente)
    final cuadro1 = FormulasCalculo.calcularCuadro1(largo, ancho);
    final cuadro3 = FormulasCalculo.calcularCuadro3(largo, ancho);
    final cuadro4 = FormulasCalculo.calcularCuadro4(largo, ancho);
    final cuadro5 = FormulasCalculo.calcularTeePrimario(largo, ancho);
    final cuadro6 = FormulasCalculo.calcularTeeSecundario(largo, ancho);
    final cuadro7 = FormulasCalculo.calcularTeeTerciario(largo, ancho);
    final cuadro8 = FormulasCalculo.calcularInsumosFijacion(
      cuadro4['cantidadAngulos'] ?? 0,
    );
    final cuadro9 = FormulasCalculo.calcularAlambre(cuadro1['h2Aprox'] ?? 0);

    // Armar la lista de ítems jalando del catálogo
    final List<ItemCalculadora> items = await _armarItems(
      codigoBaldosa: codigoBaldosaIngresado.isEmpty
          ? _codigoBaldosaReferencia
          : codigoBaldosaIngresado,
      cantidadBaldosas:  cuadro3['cantidadBaldosas'] ?? 0,
      cantidadAngulos:   cuadro4['cantidadAngulos']   ?? 0,
      cantidadTeePrim:   cuadro5['cantidadTotal']     ?? 0,
      cantidadTeeSec:    cuadro6['cantidadTotal']     ?? 0,
      cantidadTeeTerc:   cuadro7['cantidadTotal']     ?? 0,
      cantidadCajaClavos: cuadro8['cantidadCajas']    ?? 0,
      cantidadCajaFulm:   cuadro8['cantidadCajas']    ?? 0,
      kilosAlambre:       cuadro9['kilosRedondeado']  ?? 0,
    );

    if (!mounted) return;
    setState(() => _calculando = false);

    // Subtítulo con las medidas ingresadas para mostrar en la tarjeta
    final String subtitulo =
        'Área ${largo.toStringAsFixed(largo.truncateToDouble() == largo ? 0 : 2)} × '
        '${ancho.toStringAsFixed(ancho.truncateToDouble() == ancho ? 0 : 2)} m '
        '= ${(cuadro1['h2Aprox'] ?? 0).toStringAsFixed(2)} m²';

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CotizacionDesdeCalculadora(
          tituloCalculo: 'Construcción de cielorraso con baldosas',
          subtituloArea: subtitulo,
          items: items,
        ),
      ),
    );
  }
  // FIN: acción principal

  // INICIO: construir List<ItemCalculadora> a partir del catálogo
  /// Para cada código, jala el producto del catálogo para obtener
  /// descripción, unidad de medida y precio_venta. Si el código no
  /// existe en el catálogo se crea un ítem visible con precio 0 y
  /// descripción "[No encontrado en catálogo]" para que el problema
  /// sea evidente y no se oculte.
  Future<List<ItemCalculadora>> _armarItems({
    required String codigoBaldosa,
    required double cantidadBaldosas,
    required double cantidadAngulos,
    required double cantidadTeePrim,
    required double cantidadTeeSec,
    required double cantidadTeeTerc,
    required double cantidadCajaClavos,
    required double cantidadCajaFulm,
    required double kilosAlambre,
  }) async {
    final catalogo = CatalogoServicio.instancia;

    // Determina si el usuario usó el código de referencia sin cambiarlo
    final bool esReferencia =
        codigoBaldosa.toUpperCase() == _codigoBaldosaReferencia;

    Future<ItemCalculadora> item(String codigo, double cantidad, {bool refBaldosa = false}) async {
      final Producto? p = await catalogo.buscarPorCodigo(codigo);
      if (p == null) {
        return ItemCalculadora(
          codigo: codigo,
          descripcion: '[$codigo no encontrado en catálogo]',
          unidadMedida: 'UNID',
          cantidad: cantidad,
          precioUnitario: 0,
          esReferencia: refBaldosa,
        );
      }
      return ItemCalculadora(
        codigo: p.codigo,
        descripcion: p.descripcion,
        unidadMedida: p.unidadMedida,
        cantidad: cantidad,
        precioUnitario: p.precioVenta,
        esReferencia: refBaldosa,
      );
    }

    return <ItemCalculadora>[
      await item(codigoBaldosa,          cantidadBaldosas,  refBaldosa: esReferencia),
      await item(_codigoAnguloPerimetral, cantidadAngulos),
      await item(_codigoTeePrimario,      cantidadTeePrim),
      await item(_codigoTeeSecundario,    cantidadTeeSec),
      await item(_codigoTeeTerciario,     cantidadTeeTerc),
      await item(_codigoCajaClavos,       cantidadCajaClavos),
      await item(_codigoCajaFulminantes,  cantidadCajaFulm),
      await item(_codigoAlambreN18,       kilosAlambre),
    ];
  }
  // FIN: construir items

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 400;
    final isLargeScreen = screenSize.width > 600;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          'Rio Baldosas',
          style: TextStyle(
            color: Colors.white,
            fontSize: isSmallScreen ? 18 : 20,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: Icon(Icons.help_outline, color: Colors.red, size: isSmallScreen ? 18 : 20),
            label: Text('MANUAL', style: TextStyle(fontSize: isSmallScreen ? 12 : 14)),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BaldosasManualScreen()),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Logo adaptativo
              Positioned(
                left: isSmallScreen ? -30 : -20,
                top: isSmallScreen ? -80 : -60,
                child: Image.asset(
                  'assets/logo.png',
                  width: isSmallScreen ? 180 : (isLargeScreen ? 250 : 220),
                  height: isSmallScreen ? 180 : (isLargeScreen ? 250 : 220),
                  fit: BoxFit.contain,
                ),
              ),
              // Enlace web adaptativo
              Positioned(
                right: isSmallScreen ? 8 : 16,
                top: isSmallScreen ? 60 : 90,
                child: _buildWebLink(),
              ),
              // Contenido principal adaptativo
              Padding(
                padding: EdgeInsets.only(top: isSmallScreen ? 130 : 150),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    isSmallScreen ? 8.0 : 16.0,
                    5.0,
                    isSmallScreen ? 8.0 : 16.0,
                    16.0,
                  ),
                  child: Column(
                    children: [
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // INICIO: campo código de baldosa (cuadrito superior)
                              TextField(
                                controller: _codigoBaldosaController,
                                decoration: InputDecoration(
                                  labelText: 'Código de baldosa',
                                  hintText: 'Ej: $_codigoBaldosaReferencia',
                                  helperText:
                                      'Opcional en modo referencia. '
                                      'Para cotizar es obligatorio el código real.',
                                  prefixIcon: const Icon(Icons.qr_code_2),
                                  labelStyle:
                                      TextStyle(fontSize: isSmallScreen ? 14 : 16),
                                ),
                                textCapitalization: TextCapitalization.characters,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 14 : 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: isSmallScreen ? 12 : 16),
                              // FIN: campo código baldosa
                              TextField(
                                controller: _largoController,
                                decoration: InputDecoration(
                                  labelText: 'Medida más largo (metros)',
                                  prefixIcon: const Icon(Icons.straighten),
                                  labelStyle:
                                      TextStyle(fontSize: isSmallScreen ? 14 : 16),
                                ),
                                keyboardType: TextInputType.number,
                                style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                              ),
                              SizedBox(height: isSmallScreen ? 12 : 16),
                              TextField(
                                controller: _anchoController,
                                decoration: InputDecoration(
                                  labelText: 'Medida corto (metros)',
                                  prefixIcon: const Icon(Icons.straighten),
                                  labelStyle:
                                      TextStyle(fontSize: isSmallScreen ? 14 : 16),
                                ),
                                keyboardType: TextInputType.number,
                                style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                              ),
                              SizedBox(height: isSmallScreen ? 16 : 20),
                              ElevatedButton.icon(
                                onPressed: _calculando ? null : _calcularYNavegar,
                                icon: _calculando
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Icon(Icons.calculate),
                                label: Text(
                                  _calculando ? 'Calculando...' : 'Calcular Materiales',
                                  style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
// FIN: archivo baldosas_screen.dart
