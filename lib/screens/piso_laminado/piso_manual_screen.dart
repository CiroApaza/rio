import 'package:flutter/material.dart';

class PisoManualScreen extends StatelessWidget {
  const PisoManualScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('MANUAL DE PISO PREMIUM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  _buildSectionTitle('🟡 ¿Cómo usar este sistema de Piso Premium?'),
                  _buildParagraph(
                    'Esta herramienta te ayuda a calcular los materiales necesarios para instalar piso laminado premium de forma precisa. El piso laminado premium ofrece durabilidad, belleza natural y fácil mantenimiento para cualquier espacio.'
                  ),
                  
                  _buildSectionTitle('📏 PASO 1: Ingresa las medidas del área'),
                  _buildChecklistItem('Medida más largo:', 'Es la dimensión más larga del área a cubrir (en metros).'),
                  _buildChecklistItem('Medida corto:', 'Es la dimensión más corta del área a cubrir (en metros).'),
                  _buildParagraph(
                    'Asegúrate de medir correctamente el área donde vas a instalar el piso laminado. Las medidas deben ser en metros.'
                  ),

                  _buildSectionTitle('🧮 PASO 2: Calcula los materiales'),
                  _buildParagraph(
                    'Al presionar "Calcular Materiales" obtendrás:'
                  ),
                  _buildChecklistItem('Metros cuadrados:', 'Área total a cubrir con piso laminado.'),
                  _buildChecklistItem('Cajas necesarias:', 'Cantidad exacta de cajas de piso laminado.'),
                  _buildChecklistItem('Cinta adhesiva:', 'Metros de cinta adhesiva para juntas.'),
                  _buildChecklistItem('Espaciadores:', 'Cantidad de espaciadores para expansión.'),

                  _buildSectionTitle('📤 PASO 3: Comparte tus resultados'),
                  _buildParagraph(
                    'Usa el botón de compartir en la esquina inferior derecha para enviar tus cálculos por WhatsApp, correo o guardarlos como imagen.'
                  ),
                  
                  _buildSectionTitle('🔧 Características del Piso Premium 1220x200x8MM:'),
                  _buildParagraph(
                    '• Dimensiones: 1220mm x 200mm x 8mm\n• Material: Laminado de alta densidad\n• Acabado: Simulación de madera natural\n• Resistencia: A rayones, humedad y desgaste\n• Instalación: Sistema de encaje tipo click\n• Mantenimiento: Fácil limpieza con productos suaves'
                  ),
                  
                  _buildSectionTitle('💡 ¿Para qué sirve esta herramienta?'),
                  _buildParagraph(
                    '• Calcular materiales para proyectos de pisos\n• Hacer presupuestos precisos de instalación\n• Evitar desperdicios de materiales\n• Planificar compras de insumos\n• Optimizar costos en proyectos de piso laminado\n• Garantizar que tengas todos los materiales necesarios'
                  ),
                  
                  _buildSectionTitle('📋 Ventajas del Piso Premium:'),
                  _buildParagraph(
                    '• Durabilidad: Resistente al desgaste y rayones\n• Belleza: Acabado que simula madera natural\n• Fácil instalación: Sistema click sin pegamento\n• Mantenimiento: Limpieza fácil con agua y jabón\n• Resistencia: A la humedad y cambios de temperatura\n• Versatilidad: Ideal para cualquier ambiente'
                  ),
                  
                  _buildSectionTitle('🔨 Instalación recomendada:'),
                  _buildParagraph(
                    '• Superficie: Debe estar nivelada y seca\n• Subpiso: Limpio y sin irregularidades\n• Dirección: Instalar perpendicular a las ventanas\n• Espaciadores: Dejar 10-15mm en perímetros\n• Herramientas: Sierra, martillo, nivel, espaciadores\n• Acabado: Zócalos y molduras decorativas'
                  ),
                  
                  _buildSectionTitle('🏠 Aplicaciones recomendadas:'),
                  _buildParagraph(
                    '• Residencial: Salas, dormitorios, pasillos\n• Comercial: Oficinas, tiendas, restaurantes\n• Industrial: Áreas administrativas y de espera\n• Hoteles: Habitaciones y áreas comunes\n• Escuelas: Aulas y pasillos\n• Hospitales: Áreas administrativas'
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
                      label: const Text('VOLVER A PISO PREMIUM'),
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
                  'assets/piso_premium.png', // Imagen de referencia de piso premium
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