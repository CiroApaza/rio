// [INICIO] Clase MarmolScreen
// Interfaz para el cálculo de revestimientos con planchas de mármol decorativo.

import 'package:flutter/material.dart';
import 'marmol_service.dart';
import '../captura_gobal/captura_service.dart';
import 'package:screenshot/screenshot.dart';

class MarmolScreen extends StatefulWidget {
  const MarmolScreen({super.key});

  @override
  State<MarmolScreen> createState() => _MarmolScreenState();
}

class _MarmolScreenState extends State<MarmolScreen> {
  // Controladores de Dimensiones
  final TextEditingController _anchoController = TextEditingController(text: '3.0');
  final TextEditingController _altoController = TextEditingController(text: '2.90');
  
  // Contador de esquinas
  int _cantidadEsquinas = 0;
  
  // Servicios
  final CapturaService _capturaService = CapturaService();
  
  // Estado de resultados
  Map<String, dynamic>? _resultados;

  /// Realiza el cálculo usando el servicio de mármol
  void _ejecutarCalculo() {
    final ancho = double.tryParse(_anchoController.text) ?? 0;
    final alto = double.tryParse(_altoController.text) ?? 0;

    if (ancho > 0 && alto > 0) {
      setState(() {
        _resultados = MarmolService.calcular(
          anchoPared: ancho,
          altoPared: alto,
          esquinas: _cantidadEsquinas,
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingrese dimensiones válidas')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _capturaService.obtenerControlador(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calculadora de Mármol', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.blueGrey[800],
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // --- SECCIÓN: MEDIDAS DE LA PARED ---
                  _buildPanelMedidas(),
                  const SizedBox(height: 16),
                  
                  // --- SECCIÓN: CONFIGURACIÓN DE ESQUINAS ---
                  _buildSelectorEsquinas(),
                  const SizedBox(height: 20),
                  
                  // --- BOTÓN PRINCIPAL ---
                  _buildBotonAccion(),
                  
                  // --- SECCIÓN: RESULTADOS ---
                  if (_resultados != null) ...[
                    const SizedBox(height: 24),
                    _buildTablaMateriales(),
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
                onPressed: () => _capturaService.compartirCaptura(context, 'marmol'),
                backgroundColor: Colors.blueAccent,
                icon: const Icon(Icons.share, color: Colors.white),
                label: const Text('Enviar Presupuesto', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye el panel para ingresar dimensiones
  Widget _buildPanelMedidas() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.dashboard_customize, color: Colors.blueGrey),
                SizedBox(width: 8),
                Text('Dimensiones de la Pared', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _anchoController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Ancho (m)', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _altoController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Alto (m)', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Selector de cantidad de esquinas mediante switch o contador
  Widget _buildSelectorEsquinas() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey[300]!)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Número de Esquinas', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Incluye perfiles terminales', style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          Row(
            children: [
              IconButton(onPressed: () => setState(() { if(_cantidadEsquinas > 0) _cantidadEsquinas--; }), icon: const Icon(Icons.remove_circle_outline)),
              Text('$_cantidadEsquinas', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => setState(() => _cantidadEsquinas++), icon: const Icon(Icons.add_circle_outline)),
            ],
          ),
        ],
      ),
    );
  }

  /// Botón con estilo Rio
  Widget _buildBotonAccion() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _ejecutarCalculo,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey[800],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('CALCULAR LÁMINAS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  /// Visualización de resultados con énfasis en el pegamento
  Widget _buildTablaMateriales() {
    final materiales = _resultados!['materiales'] as Map<String, dynamic>;

    return Card(
      elevation: 5,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.blueGrey[900], borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.list_alt, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('RESUMEN DE MATERIALES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ...materiales.entries.map((e) => ListTile(
            title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(e.value['descripcion'], style: const TextStyle(fontSize: 10)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(e.value['cantidad'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueAccent)),
                Text(e.value['unidad'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          )),
          _buildNotaAdicional(),
        ],
      ),
    );
  }

  /// Bloque informativo sobre la aplicación de silicona
  Widget _buildNotaAdicional() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Importante: Se han calculado 2 tubos de silicona por cada plancha de mármol para garantizar adherencia total.',
              style: TextStyle(fontSize: 10, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}
// [FIN] Clase MarmolScreen
