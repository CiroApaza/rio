// [INICIO] Clase CieloRazoScreen
// Interfaz de usuario para el cálculo de techos suspendidos.

import 'package:flutter/material.dart';
import 'cielo_razo_service.dart';
import '../captura_gobal/captura_service.dart';
import 'package:screenshot/screenshot.dart';

class CieloRazoScreen extends StatefulWidget {
  const CieloRazoScreen({super.key});

  @override
  State<CieloRazoScreen> createState() => _CieloRazoScreenState();
}

class _CieloRazoScreenState extends State<CieloRazoScreen> {
  // Controladores de entrada
  final TextEditingController _largoController = TextEditingController(text: '4.0');
  final TextEditingController _anchoController = TextEditingController(text: '3.0');
  
  // Servicios
  final CapturaService _capturaService = CapturaService();
  
  // Estado local
  TipoCobertura _coberturaSeleccionada = TipoCobertura.pvc_025_595;
  Map<String, dynamic>? _resultados;

  /// Ejecuta el proceso de cálculo invocando al servicio
  void _procesarCalculo() {
    final largo = double.tryParse(_largoController.text) ?? 0;
    final ancho = double.tryParse(_anchoController.text) ?? 0;

    if (largo > 0 && ancho > 0) {
      setState(() {
        _resultados = CieloRazoService.calcular(
          largo: largo,
          ancho: ancho,
          cobertura: _coberturaSeleccionada,
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingrese medidas válidas')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _capturaService.obtenerControlador(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cielo Razo Estructural', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.blue[800],
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // --- SECCIÓN: ENTRADA DE DATOS ---
                  _buildEntradaDatos(),
                  const SizedBox(height: 16),
                  
                  // --- SECCIÓN: SELECCIÓN DE COBERTURA ---
                  _buildSelectorCobertura(),
                  const SizedBox(height: 20),
                  
                  // --- BOTÓN DE CÁLCULO ---
                  _buildBotonCalcular(),
                  
                  // --- SECCIÓN: RESULTADOS ---
                  if (_resultados != null) ...[
                    const SizedBox(height: 24),
                    _buildTablaResultados(),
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
                onPressed: () => _capturaService.compartirCaptura(context, 'cielo_razo'),
                backgroundColor: Colors.redAccent,
                icon: const Icon(Icons.message, color: Colors.white),
                label: const Text('Compartir Presupuesto', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye los campos de texto para las dimensiones
  Widget _buildEntradaDatos() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.photo_size_select_small, color: Colors.blue),
                SizedBox(width: 8),
                Text('Medidas del Ambiente (Metros)', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _largoController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Largo (m)', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _anchoController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Ancho (m)', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Menú desplegable para elegir el tipo de tapa/cobertura
  Widget _buildSelectorCobertura() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('¿Con qué piensa tapar el techo?', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
            DropdownButton<TipoCobertura>(
              value: _coberturaSeleccionada,
              isExpanded: true,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: TipoCobertura.pvc_025_595, child: Text('Panel PVC 0.25 x 5.95m')),
                DropdownMenuItem(value: TipoCobertura.pvc_030_500, child: Text('Panel PVC 0.30 x 5.0m')),
                DropdownMenuItem(value: TipoCobertura.pvc_025_425, child: Text('Panel PVC 0.25 x 4.25m')),
                DropdownMenuItem(value: TipoCobertura.placaYeso, child: Text('Placa de Yeso (Drywall)')),
                DropdownMenuItem(value: TipoCobertura.soloEstructura, child: Text('Solo Estructura (Hueso)')),
              ],
              onChanged: (v) => setState(() => _coberturaSeleccionada = v!),
            ),
          ],
        ),
      ),
    );
  }

  /// Botón principal con estilo Rio
  Widget _buildBotonCalcular() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _procesarCalculo,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[800],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text('CALCULAR ESTRUCTURA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  /// Tabla detallada con los materiales y el redondeo aplicado
  Widget _buildTablaResultados() {
    final materiales = _resultados!['materiales'] as Map<String, dynamic>;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.blue[900], borderRadius: const BorderRadius.vertical(top: Radius.circular(10))),
          child: const Text('LISTA DE MATERIALES REQUERIDOS', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        Table(
          border: TableBorder.all(color: Colors.grey[300]!),
          columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1.5)},
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.grey[100]),
              children: [
                _cellHeader('Concepto'),
                _cellHeader('Cant.'),
                _cellHeader('Unidad'),
              ],
            ),
            ...materiales.entries.map((e) => TableRow(
              children: [
                _cellText(e.key),
                _cellText(e.value['cantidad'].toString(), negrita: true),
                _cellText(e.value['unidad']),
              ],
            )),
          ],
        ),
        const SizedBox(height: 12),
        _buildNotasInformativas(),
      ],
    );
  }

  Widget _cellHeader(String text) => Padding(padding: const EdgeInsets.all(8.0), child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)));
  Widget _cellText(String text, {bool negrita = false}) => Padding(padding: const EdgeInsets.all(8.0), child: Text(text, style: TextStyle(fontWeight: negrita ? FontWeight.bold : FontWeight.normal, fontSize: 11)));

  /// Notas aclaratorias sobre el cálculo de Velas y Alambre
  Widget _buildNotasInformativas() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.yellow[50], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.yellow[700]!)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NOTAS TÉCNICAS RIO:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.yellow[900])),
          const SizedBox(height: 4),
          const Text('• Sujeción: 2 Velas por cada m² proyectado.', style: TextStyle(fontSize: 10)),
          const Text('• Alambre #18: Calculado a una altura promedio de 1.25m por vela.', style: TextStyle(fontSize: 10)),
          const Text('• Ferretería: Redondeado automáticamente a cajas de 100 unidades.', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}
// [FIN] Clase CieloRazoScreen
