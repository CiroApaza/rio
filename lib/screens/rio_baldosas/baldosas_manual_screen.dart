import 'package:flutter/material.dart';

class BaldosasManualScreen extends StatelessWidget {
  const BaldosasManualScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('MANUAL DE BALDOSAS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  _buildSectionTitle('🟡 ¿Cómo usar este sistema de baldosas?'),
                  _buildParagraph(
                    'Esta herramienta te ayuda a calcular los materiales necesarios para instalar baldosas de 60 x 60 cm de forma precisa. Las baldosas de 60x60 cm son ideales para áreas comerciales, industriales y residenciales que requieren durabilidad y fácil mantenimiento.'
                  ),
                  
                  _buildSectionTitle('📏 PASO 1: Ingresa las medidas del área'),
                  _buildChecklistItem('Medida más largo:', 'Es la dimensión más larga del área a cubrir (en metros).'),
                  _buildChecklistItem('Medida corto:', 'Es la dimensión más corta del área a cubrir (en metros).'),
                  _buildParagraph(
                    'Asegúrate de medir correctamente el área donde vas a instalar las baldosas. Las medidas deben ser en metros.'
                  ),

                  _buildSectionTitle('🧮 PASO 2: Calcula los materiales'),
                  _buildParagraph(
                    'Al presionar "Calcular Materiales" obtendrás:'
                  ),
                  _buildChecklistItem('Baldosas necesarias:', 'Cantidad exacta de baldosas de 60 x 60 cm para tu área.'),
                  _buildChecklistItem('Ángulo Perimetral:', 'Metros de ángulo para el perímetro del área.'),
                  _buildChecklistItem('TEE Primario:', 'Cantidad de conectores TEE principales para la estructura.'),
                  _buildChecklistItem('TEE Secundario:', 'Cantidad de conectores TEE secundarios de 1.22m.'),
                  _buildChecklistItem('TEE Terciario:', 'Cantidad de conectores TEE terciarios de 0.61m.'),
                  _buildChecklistItem('Cajas de Clavos:', 'Cantidad de cajas de clavos necesarias para la fijación.'),
                  _buildChecklistItem('Cajas de Fulminante:', 'Cantidad de cajas de fulminantes para la instalación.'),
                  _buildChecklistItem('Kilos de Alambre:', 'Cantidad de alambre N°18 en kilos para la estructura.'),

                  _buildSectionTitle('📤 PASO 3: Comparte tus resultados'),
                  _buildParagraph(
                    'Usa el botón de compartir en la esquina inferior derecha para enviar tus cálculos por WhatsApp, correo o guardarlos como imagen.'
                  ),
                  
                  _buildSectionTitle('🔧 Accesorios incluidos en el cálculo:'),
                  _buildParagraph(
                    '• Baldosas de 60x60 cm: Material principal de revestimiento\n• Ángulos perimetrales: Para los bordes del área\n• TEEs Primarios: Conectores principales de 3.66m\n• TEEs Secundarios: Conectores de 1.22m\n• TEEs Terciarios: Conectores de 0.61m\n• Clavos: Para fijación de ángulos perimetrales\n• Fulminantes: Para fijación de estructura\n• Alambre N°18: Para amarre de estructura'
                  ),
                  
                  _buildSectionTitle('💡 ¿Para qué sirve esta herramienta?'),
                  _buildParagraph(
                    '• Calcular materiales para proyectos de construcción\n• Hacer presupuestos precisos de instalación\n• Evitar desperdicios de materiales\n• Planificar compras de insumos\n• Optimizar costos en proyectos de baldosas\n• Garantizar que tengas todos los materiales necesarios'
                  ),
                  
                  _buildSectionTitle('📋 Características de las baldosas 60x60 cm:'),
                  _buildParagraph(
                    '• Dimensiones: 60 centímetros x 60 centímetros\n• Espesor: Variable según el modelo\n• Material: PVC de alta resistencia\n• Uso: Pisos comerciales, industriales y residenciales\n• Instalación: Sistema de encaje tipo puzzle\n• Mantenimiento: Fácil limpieza y resistencia a químicos'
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
                      label: const Text('VOLVER A BALDOSAS'),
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
                  'assets/baldosas.png', // Imagen de referencia de baldosas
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