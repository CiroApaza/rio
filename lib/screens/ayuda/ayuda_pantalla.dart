import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class AyudaPantalla extends StatelessWidget {
  const AyudaPantalla({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: SafeArea(
          child: Container(
            color: Colors.blue,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Cerrar',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ayuda e Instrucciones',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.95),
                      letterSpacing: 0.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Reducido de 18 a 16/12
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo.png',
                height: 40, // Reducido de 28 a 24
                width: 40,
              ),
              const SizedBox(width: 6), // Reducido de 8 a 6
              Text(
                'Rio Decoration',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade800), // Reducido de 20 a 18
              ),
            ],
          ),
          const SizedBox(height: 8), // Reducido de 14 a 8
          Text(
            'Calcula los materiales necesarios para tus proyectos de construcción. Ingresa las medidas de tu área y obtén automáticamente la cantidad de materiales requeridos. Cada sistema está optimizado para diferentes tipos de productos y te dará resultados precisos para tu proyecto.',
            style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.25), // Reducido de 15.5 a 14, height de 1.35 a 1.25
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: 12), // Reducido de 22 a 12
          Text(
            '¿Qué sistemas tienes disponibles?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue.shade700), // Reducido de 17 a 16
          ),
          const SizedBox(height: 6), // Reducido de 10 a 6
          _seccionInfo(
            icon: Icons.grid_on,
            color: Colors.orange,
            titulo: 'Rio Baldosas',
            descripcion: 'Calcula baldosas, ángulos perimetrales, TEEs (primario, secundario, terciario), clavos, fulminantes y alambre N°18.'
          ),
          _seccionInfo(
            icon: Icons.view_column,
            color: Colors.teal,
            titulo: 'Panel PVC 0.25 x 4.25m',
            descripcion: 'Calcula paneles PVC, metros cuadrados y tornillos necesarios para tu proyecto.'
          ),
          _seccionInfo(
            icon: Icons.view_column,
            color: Colors.indigo,
            titulo: 'Panel PVC 0.25 x 5.95m',
            descripcion: 'Calcula paneles PVC de mayor tamaño, metros cuadrados y tornillos necesarios.'
          ),
          _seccionInfo(
            icon: Icons.home,
            color: Colors.brown,
            titulo: 'Piso Premium 1220x200x8MM',
            descripcion: 'Calcula piso laminado premium con medidas específicas para tu área.'
          ),
          const SizedBox(height: 16), // Reducido de 28 a 16
          Center(
            child: Column(
              children: [
                Text(
                  '¿Quieres ayudarnos a mejorar la aplicación?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87), // Reducido de 15 a 14
                ),
                const SizedBox(height: 8), // Reducido de 14 a 8
                _BotonWhatsappTitilante(),
                const SizedBox(height: 4), // Reducido de 8 a 4
                Text(
                  '¡Danos tu retroalimentación! ¿Qué podemos agregar o mejorar?',
                  style: TextStyle(fontSize: 12, color: Colors.black54), // Reducido de 13 a 12
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _seccionInfo({required IconData icon, required Color color, required String titulo, required String descripcion}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // Reducido de 8 a 4
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24), // Reducido de 28 a 24
          const SizedBox(width: 8), // Reducido de 12 a 8
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)), // Reducido de 16 a 15
                Text(descripcion, style: TextStyle(fontSize: 13, height: 1.2)), // Reducido de 15 a 13, agregado height
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Botón largo titilante de WhatsApp
class _BotonWhatsappTitilante extends StatefulWidget {
  @override
  State<_BotonWhatsappTitilante> createState() => _BotonWhatsappTitilanteState();
}

class _BotonWhatsappTitilanteState extends State<_BotonWhatsappTitilante> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000), // Titilado cada segundo, menos invasivo
    )..repeat(reverse: true);
    _opacityAnim = Tween<double>(begin: 0.45, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacityAnim,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnim.value,
          child: child,
        );
      },
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () async {
            final Uri url = Uri.parse('https://wa.me/51925251004?text=Hola,%20quiero%20dar%20retroalimentación%20sobre%20la%20aplicación%20Rio%20Baldosas.%20Me%20gustaría%20sugerir%20mejoras%20o%20nuevas%20funciones:');
            try {
              final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
              if (!launched) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('No se pudo abrir WhatsApp. Intenta manualmente.')),
                  );
                }
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('No se pudo abrir WhatsApp. Intenta manualmente.')),
                );
              }
            }
          },
          icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 22),
          label: const Text(
            'Enviar mi opinión sobre la aplicación',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white), // Reducido de 16 a 14
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            padding: const EdgeInsets.symmetric(vertical: 10), // Reducido de 14 a 10
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), // Reducido de 22 a 18
            elevation: 0,
          ),
        ),
      ),
    );
  }
} 