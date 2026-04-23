// INICIO: archivo carrusel_seccion.dart
// Widget que muestra el carrusel horizontal de anuncios al fondo del
// Home de Rio Importaciones. Autoplay 5s, imágenes + título, tap abre
// urlDestino con url_launcher y reporta analíticas al backend.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'carrusel_modelo.dart';
import 'carrusel_servicio.dart';

// INICIO: widget CarruselSeccion
class CarruselSeccion extends StatefulWidget {
  /// Altura total del carrusel. El diseño recomienda 140px.
  final double altura;

  const CarruselSeccion({super.key, this.altura = 140});

  @override
  State<CarruselSeccion> createState() => _CarruselSeccionState();
}
// FIN: widget CarruselSeccion

// INICIO: estado _CarruselSeccionState
class _CarruselSeccionState extends State<CarruselSeccion> {
  // INICIO: propiedades de estado
  final PageController _controller = PageController(viewportFraction: 0.9);
  final CarruselServicio _servicio = CarruselServicio();
  final Set<String> _vistasReportadas = <String>{};
  List<AnuncioCarrusel> _anuncios = <AnuncioCarrusel>[];
  bool _cargando = true;
  Timer? _timer;
  int _paginaActual = 0;
  // FIN: propiedades de estado

  // INICIO: ciclo de vida
  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }
  // FIN: ciclo de vida

  // INICIO: cargar anuncios
  Future<void> _cargar() async {
    try {
      final lista = await _servicio.obtenerAnuncios();
      if (!mounted) return;
      setState(() {
        _anuncios = lista;
        _cargando = false;
      });
      _iniciarAutoplay();
      // Reporta la vista del primer anuncio visible.
      if (lista.isNotEmpty) {
        _reportarVistaUnaVez(lista.first.id);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargando = false);
    }
  }
  // FIN: cargar anuncios

  // INICIO: autoplay cada 5 segundos
  void _iniciarAutoplay() {
    _timer?.cancel();
    if (_anuncios.length <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      final siguiente = (_paginaActual + 1) % _anuncios.length;
      _controller.animateToPage(
        siguiente,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }
  // FIN: autoplay cada 5 segundos

  // INICIO: reportar vista única
  void _reportarVistaUnaVez(String id) {
    if (_vistasReportadas.contains(id)) return;
    _vistasReportadas.add(id);
    _servicio.registrarVista(id);
  }
  // FIN: reportar vista única

  // INICIO: manejar tap en tarjeta
  Future<void> _alTocar(AnuncioCarrusel anuncio) async {
    _servicio.registrarClick(anuncio.id);
    if (anuncio.urlDestino.isEmpty) return;
    try {
      final uri = Uri.parse(anuncio.urlDestino);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Silencioso: no reventamos la UI si la URL es inválida.
    }
  }
  // FIN: manejar tap en tarjeta

  @override
  Widget build(BuildContext context) {
    // INICIO: estado de carga / vacío
    if (_cargando) {
      return SizedBox(
        height: widget.altura,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_anuncios.isEmpty) {
      return const SizedBox.shrink();
    }
    // FIN: estado de carga / vacío

    // INICIO: PageView + indicadores de página
    return SizedBox(
      height: widget.altura,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _anuncios.length,
              onPageChanged: (idx) {
                setState(() => _paginaActual = idx);
                _reportarVistaUnaVez(_anuncios[idx].id);
              },
              itemBuilder: (context, i) {
                final a = _anuncios[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _TarjetaAnuncio(
                    anuncio: a,
                    onTap: () => _alTocar(a),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(_anuncios.length, (i) {
              final bool activo = i == _paginaActual;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: activo ? 10 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color:
                      activo ? Colors.blue.shade700 : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
    // FIN: PageView + indicadores de página
  }
}
// FIN: estado _CarruselSeccionState

// INICIO: widget interno _TarjetaAnuncio
class _TarjetaAnuncio extends StatelessWidget {
  final AnuncioCarrusel anuncio;
  final VoidCallback onTap;

  const _TarjetaAnuncio({required this.anuncio, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // INICIO: card con imagen y título superpuesto
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _construirImagen(anuncio.imagenUrl),
            // Gradiente inferior para legibilidad del título.
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black54, Colors.transparent],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Text(
                anuncio.titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // FIN: card con imagen y título superpuesto
  }

  // INICIO: construir imagen (soporta asset_local: + http)
  Widget _construirImagen(String src) {
    if (src.startsWith('asset_local:')) {
      final asset = src.substring('asset_local:'.length);
      return Image.asset(asset, fit: BoxFit.cover);
    }
    if (src.startsWith('http://') || src.startsWith('https://')) {
      return Image.network(
        src,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Container(color: Colors.grey.shade200),
      );
    }
    // Cae en placeholder gris si la ruta no es reconocida.
    return Container(color: Colors.grey.shade200);
  }
  // FIN: construir imagen (soporta asset_local: + http)
}
// FIN: widget interno _TarjetaAnuncio
// FIN: archivo carrusel_seccion.dart
