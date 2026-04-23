// [INICIO] Clase PanelPVCManualScreen (Versión 5.95m)
// Pantalla de manual generada para la sección de Panel PVC de gran formato.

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
        title: const Text('MANUAL DE PANEL PVC 5.95M', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('🟡 Uso del sistema Panel PVC 5.95M'),
                  _buildParagraph(
                    'Esta herramienta está diseñada específicamente para panelería de gran formato (5.95 metros). Ideal para techos largos y muros de gran altura donde se busca minimizar las uniones.'
                  ),
                  
                  _buildSectionTitle('📏 PASO 1: Dimensiones'),
                  _buildChecklistItem('Medida Largo:', 'Largo del área a cubrir.'),
                  _buildChecklistItem('Medida Ancho:', 'Ancho del área a cubrir.'),
                  
                  _buildSectionTitle('🧮 PASO 2: Resultados del Cálculo'),
                  _buildChecklistItem('Área Total:', 'Metros cuadrados calculados.'),
                  _buildChecklistItem('Paneles de 5.95m:', 'Cantidad de piezas enteras requeridas.'),
                  _buildChecklistItem('Fijación:', 'Estimado de tornillería para gran formato.'),

                  _buildSectionTitle('🔧 Datos Técnicos:'),
                  _buildParagraph(
                    '• Formato Especial: 0.25m x 5.95m\n• Cobertura por pieza: Aprox 1.48 m²\n• Recomendación: Usar estructura metálica reforzada debido al largo del panel.'
                  ),
                  
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                       onPressed: () => Navigator.of(context).pop(),
                       icon: const Icon(Icons.arrow_back, color: Colors.white),
                       label: const Text('VOLVER', style: TextStyle(color: Colors.white)),
                     ),
                   ),
                 ],
               ),
             ),
           ),
           const Divider(height: 1),
           Expanded(
             flex: 2,
             child: Padding(
               padding: const EdgeInsets.all(8.0),
               child: InteractiveViewer(
                 child: Image.asset(
                   'assets/panel_pvc_5.95.png', 
                   fit: BoxFit.contain,
                   errorBuilder: (context, error, stackTrace) => Image.asset('assets/panel_pvc.png', fit: BoxFit.contain),
                 ),
               ),
             ),
           ),
         ],
       ),
     );
   }

   Widget _buildSectionTitle(String title) {
     return Padding(
       padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
       child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
     );
   }

   Widget _buildParagraph(String text) {
     return Text(text, style: const TextStyle(fontSize: 14, height: 1.4));
   }

   Widget _buildChecklistItem(String title, String subtitle) {
     return Padding(
       padding: const EdgeInsets.only(top: 4.0, left: 8.0),
       child: Row(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
           Expanded(child: RichText(text: TextSpan(
             style: const TextStyle(fontSize: 14, color: Colors.black87),
             children: [
               TextSpan(text: title, style: const TextStyle(fontWeight: FontWeight.bold)),
               TextSpan(text: ' $subtitle'),
             ],
           ))),
         ],
       ),
     );
   }
 }
// [FIN] Clase PanelPVCManualScreen
