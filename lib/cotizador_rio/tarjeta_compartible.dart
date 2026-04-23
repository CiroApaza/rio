// INICIO: archivo tarjeta_compartible.dart
// Tarjeta visual pensada para compartir en redes sociales (WhatsApp,
// Facebook, Instagram). Muestra:
//   - logo Rio Decoration
//   - título del cálculo (ej: "Construcción de cielorraso con baldosas")
//   - subtítulo con el área
//   - lista de descripciones de materiales (SIN códigos, SIN cantidades)
//   - precio total
//   - pie con la web riodecoration.com
//
// No lleva precios por ítem ni cantidades por pedido del dueño:
// "cuando vas a compartir la tarjeta, ahí sí lleva el logo de Rio...
// cuando vas a hacer la cotización en PDF, ahí sí sale" (todo el detalle).

import 'package:flutter/material.dart';

import 'cotizacion_desde_calculadora.dart';

class TarjetaCompartible extends StatelessWidget {
  final String tituloCalculo;
  final String? subtituloArea;
  final List<ItemCalculadora> items;
  final double totalGeneral;
  final bool incluyeManoObra;

  const TarjetaCompartible({
    super.key,
    required this.tituloCalculo,
    required this.subtituloArea,
    required this.items,
    required this.totalGeneral,
    required this.incluyeManoObra,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Container(
        width: 380,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.blue.shade50],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // INICIO: encabezado logo + marca
            Row(
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RIO DECORATION',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                          fontSize: 16,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'Cotización referencial',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // FIN: encabezado
            const SizedBox(height: 16),
            Container(height: 2, color: Colors.blue.shade700),
            const SizedBox(height: 14),

            // INICIO: título del cálculo
            Text(
              tituloCalculo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (subtituloArea != null && subtituloArea!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  subtituloArea!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade800,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            // FIN: título

            const SizedBox(height: 14),
            Text(
              'MATERIALES INCLUIDOS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),

            // INICIO: lista de descripciones (solo nombres)
            ...items.map(
              (it) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.check_circle,
                        size: 14,
                        color: Colors.green.shade600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        it.descripcion,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // FIN: lista

            if (incluyeManoObra)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 22),
                child: Text(
                  '+ Mano de obra incluida',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),

            const SizedBox(height: 16),
            Container(height: 1, color: Colors.grey.shade300),
            const SizedBox(height: 12),

            // INICIO: precio total destacado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'PRECIO TOTAL',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'S/ ${totalGeneral.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
            // FIN: precio total

            const SizedBox(height: 16),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'www.riodecoration.com',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// FIN: archivo tarjeta_compartible.dart
