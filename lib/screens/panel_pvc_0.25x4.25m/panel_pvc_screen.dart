import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:screenshot/screenshot.dart';
import 'panel_pvc_service.dart';
import '../captura_gobal/captura_service.dart';
import 'panel_pvc_manual_screen.dart';

class PanelPVCScreen extends StatefulWidget {
  const PanelPVCScreen({super.key});

  @override
  State<PanelPVCScreen> createState() => _PanelPVCScreenState();
}

class _PanelPVCScreenState extends State<PanelPVCScreen> {
  final TextEditingController _largoController = TextEditingController();
  final TextEditingController _anchoController = TextEditingController();
  final CapturaService _capturaService = CapturaService();
  Map<String, double> resultados = {};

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

  void _calcularMateriales() {
    double largo = double.tryParse(_largoController.text) ?? 0;
    double ancho = double.tryParse(_anchoController.text) ?? 0;

    double metrosCuadrados = largo * ancho;
    double panelesNecesarios = (metrosCuadrados / 1.0625).ceil().toDouble();
    double tornillosTotales = panelesNecesarios * 12;

    setState(() {
      resultados = {
        'Metros cuadrados': metrosCuadrados,
        'Paneles necesarios': panelesNecesarios,
        'Tornillos totales': tornillosTotales,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 400;
    final isLargeScreen = screenSize.width > 600;
    
    return Screenshot(
      controller: _capturaService.obtenerControlador(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue,
          title: Text(
            'Panel PVC 0.25 x 4.25m',
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmallScreen ? 16 : 18,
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
                  MaterialPageRoute(builder: (_) => const PanelPVCManualScreen()),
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
                      16.0
                    ),
                    child: Column(
                      children: [
                        Card(
                          elevation: 4,
                          child: Padding(
                            padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                            child: Column(
                              children: [
                                TextField(
                                  controller: _largoController,
                                  decoration: InputDecoration(
                                    labelText: 'Medida más largo (metros)',
                                    prefixIcon: const Icon(Icons.straighten),
                                    labelStyle: TextStyle(fontSize: isSmallScreen ? 14 : 16),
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
                                    labelStyle: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                                  ),
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                                ),
                                SizedBox(height: isSmallScreen ? 16 : 20),
                                ElevatedButton.icon(
                                  onPressed: _calcularMateriales,
                                  icon: const Icon(Icons.calculate),
                                  label: Text('Calcular Materiales', style: TextStyle(fontSize: isSmallScreen ? 14 : 16)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (resultados.isNotEmpty) ...[
                          SizedBox(height: isSmallScreen ? 16 : 20),
                          Card(
                            elevation: 4,
                            child: Padding(
                              padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Resultados:',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 16 : 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  SizedBox(height: isSmallScreen ? 8 : 10),
                                  ...resultados.entries.map((entry) => Padding(
                                    padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 2.0 : 4.0),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_circle, color: Colors.green),
                                        SizedBox(width: isSmallScreen ? 6 : 8),
                                        Expanded(
                                          child: Text(
                                            '${entry.key}: ${entry.value.toStringAsFixed(2)}',
                                            style: TextStyle(fontSize: isSmallScreen ? 13 : 15),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 60 : 80),
                        ],
                      ],
                    ),
                  ),
                ),
                // Botón de compartir adaptativo
                Positioned(
                  bottom: isSmallScreen ? 8 : 16,
                  right: isSmallScreen ? 8 : 16,
                  child: FloatingActionButton(
                    onPressed: () => _capturaService.compartirCaptura(context, 'panel_pvc'),
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.share, size: isSmallScreen ? 20 : 24),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}