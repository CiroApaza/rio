import 'package:flutter/material.dart';
import 'dart:math';

class BienvenidaDiaria extends StatefulWidget {
  const BienvenidaDiaria({super.key});

  @override
  State<BienvenidaDiaria> createState() => _BienvenidaDiariaState();
}

class _BienvenidaDiariaState extends State<BienvenidaDiaria> with TickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _iconAnimation;

  // Frases motivacionales breves y temáticas
  final List<String> _frases = [
    "El trabajo bien hecho deja huella.",
    "Construir es superarse cada día.",
    "Cada detalle cuenta en tu obra.",
    "La constancia es la base del éxito.",
    "Hazlo con pasión, hazlo con Rio.",
    "Tu esfuerzo transforma espacios.",
    "El mejor acabado es tu dedicación.",
    "Hoy es un buen día para crear.",
  ];

  late String _fraseSeleccionada;

  @override
  void initState() {
    super.initState();
    _fraseSeleccionada = _frases[Random().nextInt(_frases.length)];
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
    _iconAnimation = Tween<double>(begin: 0.0, end: -18.0).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.easeInOutBack),
    );
    _navegarDespuesDeTiempo();
  }

  void _navegarDespuesDeTiempo() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo de la app
                Image.asset(
                  'assets/logo.png',
                  width: 300,
                  height: 300,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 32),
                // Animación de icono de herramientas
                AnimatedBuilder(
                  animation: _iconAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _iconAnimation.value),
                      child: child,
                    );
                  },
                  child: Icon(
                    Icons.handyman,
                    size: 48,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 28),
                // Frase motivacional breve
                Text(
                  _fraseSeleccionada,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                // Indicador de carga
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 