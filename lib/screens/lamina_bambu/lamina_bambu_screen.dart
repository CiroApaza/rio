// [INICIO] Clase LaminaBambuScreen
// Interfaz para el cálculo de láminas de Bambú.

import 'package:flutter/material.dart';
import 'lamina_bambu_service.dart';
import '../captura_gobal/captura_service.dart';
import 'package:screenshot/screenshot.dart';

class LaminaBambuScreen extends StatefulWidget {
  const LaminaBambuScreen({super.key});

  @override
  State<LaminaBambuScreen> createState() => _LaminaBambuScreenState();
}

class _LaminaBambuScreenState extends State<LaminaBambuScreen> {
  final TextEditingController _anchoCtrl = TextEditingController(text: '3.0');
  final TextEditingController _altoCtrl = TextEditingController(text: '2.90');
  final CapturaService _capturaService = CapturaService();
  Map<String, dynamic>? _resultados;

  void _calcular() {
    final ancho = double.tryParse(_anchoCtrl.text) ?? 0;
    final alto = double.tryParse(_altoCtrl.text) ?? 0;

    if (ancho > 0 && alto > 0) {
      setState(() {
        _resultados = LaminaBambuService.calcular(
          anchoPared: ancho,
          altoPared: alto,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _capturaService.obtenerControlador(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lámina de Bambú', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.brown[700],
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildPanelMedidas(),
                  const SizedBox(height: 20),
                  _buildBotonAccion(),
                  if (_resultados != null) ...[
                    const SizedBox(height: 24),
                    _buildTablaMateriales(),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                onPressed: () => _capturaService.compartirCaptura(context, 'bambu'),
                backgroundColor: Colors.brown,
                child: const Icon(Icons.share, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanelMedidas() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: TextField(controller: _anchoCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Ancho (m)', border: OutlineInputBorder()))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _altoCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Alto (m)', border: OutlineInputBorder()))),
          ],
        ),
      ),
    );
  }

  Widget _buildBotonAccion() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _calcular,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.brown[700], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: const Text('CALCULAR LÁMINAS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTablaMateriales() {
    final materiales = _resultados!['materiales'] as Map<String, dynamic>;
    return Card(
      elevation: 5,
      child: Column(
        children: materiales.entries.map((e) => ListTile(
          title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Text('${e.value['cantidad']} ${e.value['unidad']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.brown)),
        )).toList(),
      ),
    );
  }
}
// [FIN] Clase LaminaBambuScreen
