import 'package:flutter/material.dart';

class PanelPVCManualScreen extends StatelessWidget {
  const PanelPVCManualScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('MANUAL DE PANEL PVC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Sección superior con el texto de ayuda
          Expanded(
            flex: 3, // Más espacio para el texto
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('🟡 ¿Cómo usar este sistema de Panel PVC?'),
                  _buildParagraph(
                    'Esta herramienta te ayuda a calcular los materiales necesarios para instalar paneles PVC de forma precisa. Los paneles PVC son ideales para revestimientos de paredes y techos, ofreciendo durabilidad, fácil mantenimiento y excelente acabado.'
                  ),
                  
                  _buildSectionTitle('📏 PASO 1: Ingresa las medidas del área'),
                  _buildChecklistItem('Medida más largo:', 'Es la dimensión más larga del área a cubrir (en metros).'),
                  _buildChecklistItem('Medida corto:', 'Es la dimensión más corta del área a cubrir (en metros).'),
                  _buildParagraph(
                    'Asegúrate de medir correctamente el área donde vas a instalar los paneles PVC. Las medidas deben ser en metros.'
                  ),

                  _buildSectionTitle('🧮 PASO 2: Calcula los materiales'),
                  _buildParagraph(
                    'Al presionar "Calcular Materiales" obtendrás:'
                  ),
                  _buildChecklistItem('Metros cuadrados:', 'Área total a cubrir con paneles PVC.'),
                  _buildChecklistItem('Paneles necesarios:', 'Cantidad exacta de paneles PVC requeridos.'),
                  _buildChecklistItem('Tornillos totales:', 'Cantidad de tornillos necesarios para la instalación.'),

                  _buildSectionTitle('📤 PASO 3: Comparte tus resultados'),
                  _buildParagraph(
                    'Usa el botón de compartir en la esquina inferior derecha para enviar tus cálculos por WhatsApp, correo o guardarlos como imagen.'
                  ),
                  
                  _buildSectionTitle('🔧 Características de los Paneles PVC:'),
                  _buildParagraph(
                    '• Dimensiones: 0.25m x 4.25m (Panel PVC Estándar)\n• Material: PVC de alta calidad\n• Uso: Revestimiento de paredes y techos\n• Instalación: Sistema de encaje y tornillos\n• Resistencia: A la humedad y cambios de temperatura\n• Mantenimiento: Fácil limpieza con agua y jabón'
                  ),
                  
                  _buildSectionTitle('💡 ¿Para qué sirve esta herramienta?'),
                  _buildParagraph(
                    '• Calcular materiales para proyectos de revestimiento\n• Hacer presupuestos precisos de instalación\n• Evitar desperdicios de materiales\n• Planificar compras de insumos\n• Optimizar costos en proyectos de Panel PVC\n• Garantizar que tengas todos los materiales necesarios'
                  ),
                  
                  _buildSectionTitle('📋 Tipos de Panel PVC disponibles:'),
                  _buildParagraph(
                    '• Panel PVC 0.25 x 4.25m: Para áreas estándar\n• Panel PVC 0.25 x 5.95m: Para áreas más grandes\n• Diferentes acabados: Liso, texturizado, con relieve\n• Variedad de colores: Blanco, gris, beige y más\n• Resistencia UV: Para uso exterior e interior'
                  ),
                  
                  _buildSectionTitle('🔨 Instalación recomendada:'),
                  _buildParagraph(
                    '• Superficie: Debe estar limpia y seca\n• Estructura: Bastidores de madera o metal\n• Tornillos: Cada 30-40 cm de distancia\n• Juntas: Dejar 2-3mm entre paneles\n• Herramientas: Taladro, destornillador, nivel\n• Acabado: Tapajuntas y molduras decorativas'
                  ),
                  
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('VOLVER A PANEL PVC'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Sección inferior con la imagen de referencia
          const Divider(height: 1, color: Colors.grey),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: Image.asset(
                  'assets/panel_pvc.png', // Imagen de referencia de panel PVC
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Widgets de ayuda para construir el manual de forma consistente ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
    );
  }

  Widget _buildChecklistItem(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, left: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.bold)),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
                children: [
                  TextSpan(text: title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: ' $subtitle'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 