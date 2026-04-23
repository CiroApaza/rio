// ════════════════════════════════════════════════════════════
// [INICIO] Clase WallPanelScreen
// ════════════════════════════════════════════════════════════
// Interfaz de usuario para la calculadora de Wall Panel listonado.

import 'package:flutter/material.dart';
import 'wallpanel_model.dart';
import 'wallpanel_service.dart';
import '../captura_gobal/captura_service.dart';
import 'package:screenshot/screenshot.dart';

class WallPanelScreen extends StatefulWidget {
  const WallPanelScreen({super.key});

  @override
  State<WallPanelScreen> createState() => _WallPanelScreenState();
}

class _WallPanelScreenState extends State<WallPanelScreen> {
  // --- CONTROLADORES Y CONFIGURACIÓN ---
  final TextEditingController _anchoMuroCtrl = TextEditingController(text: '4.0');
  final TextEditingController _altoMuroCtrl = TextEditingController(text: '2.90');
  
  late WallPanelConfig _config;
  WallPanelResultados? _resultados;
  final CapturaService _capturaService = CapturaService();

  @override
  void initState() {
    super.initState();
    _config = WallPanelConfig(anchoMuro: 4.0, altoMuro: 2.90);
  }

  // --- LÓGICA DE INTERFAZ ---
  void _calcular() {
    setState(() {
      _config.anchoMuro = double.tryParse(_anchoMuroCtrl.text) ?? 0;
      _config.altoMuro = double.tryParse(_altoMuroCtrl.text) ?? 0;
      _resultados = WallPanelService.calcular(_config);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _capturaService.obtenerControlador(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calculadora Wall Panel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.blue[900],
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSeccionDimensiones(),
                  const SizedBox(height: 12),
                  _buildSeccionAvanzada(),
                  const SizedBox(height: 20),
                  _buildBotonCalcular(),
                  if (_resultados != null) ...[
                    const SizedBox(height: 24),
                    _buildResultadosPanel(),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
            // Botón flotante para compartir resultados
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                onPressed: () => _capturaService.compartirCaptura(context, 'wallpanel'),
                backgroundColor: Colors.blueAccent,
                icon: const Icon(Icons.share, color: Colors.white),
                label: const Text('Compartir Presupuesto', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════
  // [BLOQUE] UI Componentes: Entrada de Datos
  // ════════════════════════════════════════════════════════════
  Widget _buildSeccionDimensiones() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.expand, color: Colors.blue),
                SizedBox(width: 8),
                Text('Medidas del Muro', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildTextField(_anchoMuroCtrl, 'Ancho (m)')),
                const SizedBox(width: 10),
                Expanded(child: _buildTextField(_altoMuroCtrl, 'Alto (m)')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
    );
  }

  // ════════════════════════════════════════════════════════════
  // [BLOQUE] UI Componentes: Configuración Técnica
  // ════════════════════════════════════════════════════════════
  Widget _buildSeccionAvanzada() {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        title: const Text('Datos del Panel y Optimización', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        leading: const Icon(Icons.settings, size: 20),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Row(
            children: [
              _switchLabel('¿Usar Retazos?', _config.usarRetazos, (v) => setState(() => _config.usarRetazos = v)),
            ],
          ),
          const Divider(),
          _buildAvanzadoInput('Ancho Panel (m)', _config.anchoPanel, (v) => _config.anchoPanel = v),
          _buildAvanzadoInput('Ancho Útil (m)', _config.anchoUtil, (v) => _config.anchoUtil = v),
          _buildAvanzadoInput('Alto Panel (m)', _config.altoPanel, (v) => _config.altoPanel = v),
          _buildAvanzadoInput('Sep. Clips (m)', _config.separacionClips, (v) => _config.separacionClips = v),
          _buildAvanzadoInput('Tornillos/Clip', _config.tornillosPorClip.toDouble(), (v) => _config.tornillosPorClip = v.toInt()),
        ],
      ),
    );
  }

  Widget _switchLabel(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Switch(value: value, onChanged: onChanged, activeColor: Colors.blue),
      ],
    );
  }

  Widget _buildAvanzadoInput(String label, double original, ValueChanged<double> onValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          SizedBox(
            width: 80,
            child: TextField(
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: original.toString()),
              decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
              onChanged: (v) {
                final d = double.tryParse(v);
                if (d != null) onValid(d);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonCalcular() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _calcular,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text('GENERAR CÁLCULO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════
  // [BLOQUE] UI Componentes: Resultados
  // ════════════════════════════════════════════════════════════
  Widget _buildResultadosPanel() {
    return Column(
      children: [
        _buildResultadoCard('Paneles WPC Requeridos', _resultados!.panelesNecesarios.toString(), Icons.web_asset, Colors.blue),
        Row(
          children: [
            Expanded(child: _buildResultadoCard('Clips Sujeción', _resultados!.clipsTotales.toString(), Icons.architecture, Colors.green)),
            const SizedBox(width: 8),
            Expanded(child: _buildResultadoCard('Tornillos', _resultados!.tornillosTotales.toString(), Icons.adjust, Colors.blueGrey)),
          ],
        ),
        Row(
          children: [
            Expanded(child: _buildResultadoCard('Pegamento UV', _resultados!.tubosPegamento.toString(), Icons.format_paint, Colors.orange)),
            const SizedBox(width: 8),
            Expanded(child: _buildResultadoCard('Aprovechados', _resultados!.panelesAprovechados.toString(), Icons.recycling, Colors.teal)),
          ],
        ),
        _buildDetalleAccesorios(),
      ],
    );
  }

  Widget _buildResultadoCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetalleAccesorios() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text('NOTAS TÉCNICAS Y ACCESORIOS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue)),
            const Divider(),
            _detalleFila('Remates Inicial/Final', '2 unidades (1 de cada uno)'),
            _detalleFila('Área Total Muro', '${_resultados!.areaM2.toStringAsFixed(2)} m²'),
            _detalleFila('Metros de Retazo', '${_resultados!.retazoDesperdiciado.toStringAsFixed(2)} ml'),
          ],
        ),
      ),
    );
  }

  Widget _detalleFila(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 10)),
          Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
// [FIN] Clase WallPanelScreen
