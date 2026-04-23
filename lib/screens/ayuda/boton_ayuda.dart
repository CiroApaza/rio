import 'package:flutter/material.dart';
import 'ayuda_pantalla.dart';

class BotonAyuda extends StatelessWidget {
  const BotonAyuda({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.help_outline, color: Colors.white, size: 28),
      tooltip: 'Ayuda e instrucciones',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AyudaPantalla()),
        );
      },
      style: IconButton.styleFrom(
        padding: const EdgeInsets.all(6),
        minimumSize: const Size(32, 32),
      ),
    );
  }
} 