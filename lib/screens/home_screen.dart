// INICIO: archivo home_screen.dart
// Pantalla principal de Rio. Diseñada para adaptarse a cualquier
// tamaño de pantalla — incluyendo celulares Xiaomi Poco / Redmi muy
// chiquitos. Estructura:
//
//   AppBar delgada (40 px) con:
//     - saludo "Hola, Ciro!" al centro
//     - avatar circular con logo Rio dentro (por ahora el logo, en v3
//       será la foto / logo de la empresa del usuario)
//     - botón de ayuda
//
//   Cuerpo:
//     - Encabezado unificado (_HeaderRio): un solo bloque responsive
//         ┌──────────┬─────────────────────────────┐
//         │  LOGO    │ Haz Tu Cálculo de           │
//         │ (pulsa)  │ Materiales Y Accesorios     │
//         └──────────┴─────────────────────────────┘
//       El logo late suavemente (animación prende/apaga) para invitar
//       a tocarlo. Al tocarlo abre www.riodecoration.com.
//       NO hay texto visible "www.riodecoration.com" (pedido Ciro).
//     - Grid 3x3 de calculadoras (intacto).
//     - Carrusel al fondo.
//
//   Al primer build de la home se muestra el RefranWidget como modal
//   showDialog (estilo "tarjeta que flota", como en la foto de Ciro).
//   El usuario lee y toca "Continuar" o lo cierra.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

// INICIO: imports módulos de calculadoras
import 'rio_baldosas/baldosas_screen.dart';
import 'panel_pvc_0.25x4.25m/panel_pvc_screen.dart';
import 'panel_pvc_0.25x5.95/panel_pvc_screen.dart' as panel595;
import 'piso_laminado/piso_screen.dart';
import 'cielo_razo/cielo_razo_screen.dart';
import 'drywall/drywall_screen.dart';
import 'lamina_bambu/lamina_bambu_screen.dart';
import 'marmol/marmol_screen.dart';
import 'wall_panel/wallpanel_screen.dart';
// FIN: imports módulos de calculadoras

import 'widgets/clave_widget.dart';
import 'widgets/refran.dart';
import 'ayuda/boton_ayuda.dart';
import '../saludo_registro/perfil_usuario/menu_perfil_widget.dart';
import '../carrusel_rio/carrusel_seccion.dart';
import '../usuario_rio/usuario_servicio.dart';

// INICIO: clase HomeScreen
final class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
// FIN: clase HomeScreen

// INICIO: estado _HomeScreenState
class _HomeScreenState extends State<HomeScreen> {
  String? _primerNombre;

  @override
  void initState() {
    super.initState();
    _cargarNombreUsuario();
    // INICIO: refrescar rol del usuario al entrar al home
    // En main() refrescarPerfil() se dispara antes de que exista token
    // (app recien instalada), asi que esa llamada falla silenciosamente.
    // Aca ya estamos seguros de que hay sesion (el _DecisorFlujo nos
    // deja pasar al home solo tras registro). El menu del perfil tambien
    // refresca al abrirse, asi que las opciones Mis Productos / Kardex
    // aparecen apenas el super admin asciende a este usuario.
    // ignore: unawaited_futures
    UsuarioServicio.instancia.refrescarPerfil();
    // FIN: refrescar rol del usuario al entrar al home
    // INICIO: mostrar refran modal al abrir el home
    // Se dispara en el primer frame para no bloquear el build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => const RefranWidget(),
      );
    });
    // FIN: mostrar refran modal
  }

  // INICIO: cargar primer nombre del usuario logueado
  Future<void> _cargarNombreUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final nombreCompleto = prefs.getString('nombre_usuario') ?? '';
    String primerNombre = '';
    if (nombreCompleto.isNotEmpty) {
      primerNombre = nombreCompleto.trim().split(' ').first;
      if (primerNombre.isNotEmpty) {
        primerNombre = primerNombre[0].toUpperCase() +
            primerNombre.substring(1).toLowerCase();
      }
    }
    if (!mounted) return;
    setState(() => _primerNombre = primerNombre);
  }
  // FIN: cargar primer nombre

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final bool esChico = screenSize.width < 360; // Poco / Redmi mini
    final bool esMediano = screenSize.width >= 360 && screenSize.width < 600;

    return Scaffold(
      // INICIO: AppBar delgada de 40 px
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(40),
        child: AppBar(
          toolbarHeight: 40,
          backgroundColor: Colors.blue,
          centerTitle: true,
          title: Text(
            _primerNombre != null && _primerNombre!.isNotEmpty
                ? 'Hola, $_primerNombre!'
                : '',
            style: TextStyle(
              color: Colors.white,
              fontSize: esChico ? 14 : (esMediano ? 16 : 18),
              fontWeight: FontWeight.bold,
            ),
          ),
          // Avatar circular con logo Rio (futuro: foto del usuario)
          leading: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(100),
              // Abre el MenuPerfilWidget como overlay (incluye Mis Productos
              // y Kardex para distribuidores). Antes navegaba directo a
              // PerfilUsuarioScreen, lo que escondia las opciones de tienda.
              onTap: () => showGeneralDialog<void>(
                context: context,
                barrierDismissible: true,
                barrierLabel: 'Cerrar menu perfil',
                barrierColor: Colors.transparent,
                transitionDuration: const Duration(milliseconds: 200),
                pageBuilder: (_, __, ___) => const MenuPerfilWidget(),
              ),
              child: CircleAvatar(
                radius: esChico ? 13 : 15,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Image.asset(
                      'assets/logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: const [BotonAyuda()],
        ),
      ),
      // FIN: AppBar delgada

      // INICIO: cuerpo COMPACTO en una sola pantalla
      // - Header GRANDE pegado a la AppBar (logo y "Haz Tu Cálculo" 2x).
      // - Grid 3x3 con tamaño fijo (no se estira) → celdas chiquitas.
      // - Spacer absorbe el espacio sobrante (no queda nada distorsionado
      //   abajo del carrusel ni del "by clave.pe").
      // - Carrusel altura fija compacta.
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                esChico ? 6 : 10,
                0, // sin separación: header pegado a la AppBar
                esChico ? 6 : 10,
                esChico ? 4 : 6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // INICIO: encabezado unificado (logo + texto)
                  _HeaderRio(esChico: esChico, esMediano: esMediano),
                  // FIN: encabezado unificado

                  SizedBox(height: esChico ? 4 : 6),

                  // INICIO: grid 3x3 (altura fija, NO se estira)
                  // Le calculamos un alto basado en el ancho de la pantalla
                  // para que las celdas queden cuadraditas y proporcionadas.
                  LayoutBuilder(
                    builder: (ctx, c) {
                      final double anchoCelda = (c.maxWidth - 4) / 3;
                      // celda alta = ancho / 0.85 (aspect ratio agradable)
                      final double altoCelda = anchoCelda / 0.85;
                      final double altoGrid = altoCelda * 3 + 4;
                      return SizedBox(
                        height: altoGrid,
                        child: const ProductCardsWidget(),
                      );
                    },
                  ),
                  // FIN: grid 3x3

                  // INICIO: espacio elástico (mata la distorsión de abajo)
                  const Spacer(),
                  // FIN: espacio elástico

                  // INICIO: carrusel al fondo (altura fija compacta)
                  SizedBox(
                    height: esChico ? 95 : 115,
                    child: const CarruselSeccion(),
                  ),
                  // FIN: carrusel al fondo
                ],
              ),
            ),

            // INICIO: ClaveWidget flotante inferior derecho
            Positioned(
              right: esChico ? 2 : 5,
              bottom: esChico ? 2 : 5,
              child: const ClaveWidget(),
            ),
            // FIN: ClaveWidget flotante
          ],
        ),
      ),
      // FIN: cuerpo COMPACTO
    );
  }
}
// FIN: estado _HomeScreenState

// INICIO: widget _HeaderRio (logo + texto en un solo bloque)
// Es un bloque responsive: logo a la izquierda (pulsante y clickeable
// que abre la web), texto de invitación a la derecha. Se adapta del
// celular más chiquito a la tablet sin romperse. Un solo widget para
// que cuando queramos mover todo el encabezado toquemos un solo lugar.
class _HeaderRio extends StatelessWidget {
  final bool esChico;
  final bool esMediano;
  const _HeaderRio({required this.esChico, required this.esMediano});

  Future<void> _abrirWeb(BuildContext context) async {
    final Uri url = Uri.parse('https://www.riodecoration.com');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la web')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // INICIO: tamaños GRANDES del header (pedido Ciro: 2x el anterior)
    // El header es lo primero que ve el usuario y debe destacar:
    // logo Rio bien grande pegado a la AppBar y "Haz Tu Cálculo" prominente.
    final double anchoLogo =
        esChico ? 130 : (esMediano ? 165 : 210);
    final double tamTitulo =
        esChico ? 20 : (esMediano ? 26 : 32);
    final double tamSub =
        esChico ? 12 : (esMediano ? 15 : 18);
    // FIN: tamaños GRANDES

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // INICIO: logo clickeable con animación pulsante
        _LogoPulsante(
          tamano: anchoLogo,
          onTap: () => _abrirWeb(context),
        ),
        // FIN: logo clickeable

        SizedBox(width: esChico ? 8 : 14),

        // INICIO: texto de invitación a la derecha
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Haz Tu Cálculo',
                style: TextStyle(
                  color: Colors.blue.shade800,
                  fontSize: tamTitulo,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              SizedBox(height: esChico ? 2 : 4),
              Text(
                'de Materiales y Accesorios',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontSize: tamSub,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        // FIN: texto de invitación
      ],
    );
  }
}
// FIN: widget _HeaderRio

// INICIO: _LogoPulsante
// Logo con animación de "respiración" (escala 1.0 <-> 1.06) que
// invita al usuario a tocarlo. Al tocarlo abre la web.
class _LogoPulsante extends StatefulWidget {
  final double tamano;
  final VoidCallback onTap;
  const _LogoPulsante({required this.tamano, required this.onTap});

  @override
  State<_LogoPulsante> createState() => _LogoPulsanteState();
}

class _LogoPulsanteState extends State<_LogoPulsante>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _anim = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _anim,
        child: Image.asset(
          'assets/logo.png',
          width: widget.tamano,
          height: widget.tamano,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
// FIN: _LogoPulsante

// INICIO: ProductCardsWidget (grid 3x3 de calculadoras)
// Vive dentro de un SizedBox de altura calculada en HomeScreen.
// Aspect ratio fijo 0.85 (celdas un poco más altas que anchas) para
// que se vea como cuadrito-tarjeta proporcionado.
final class ProductCardsWidget extends StatelessWidget {
  const ProductCardsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: 2.0,
      mainAxisSpacing: 2.0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.85,
          children: [
            ProductCardItem(
              title: 'Rio Baldosas',
              imagePath: 'assets/baldosas.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const BaldosasScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Panel PVC\n4.25m',
              imagePath: 'assets/panel_pvc.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PanelPVCScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Panel PVC\n5.95M',
              imagePath: 'assets/panel_pvc_5.95.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        const panel595.PanelPVCScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Piso Laminado',
              imagePath: 'assets/piso_premium.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const PisoScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Cielo Razo',
              imagePath: 'assets/cielo_raso.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const CieloRazoScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Drywall',
              imagePath: 'assets/drywall.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const DrywallScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Lámina Bambú',
              imagePath: 'assets/bambu.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const LaminaBambuScreen()),
              ),
            ),
            ProductCardItem(
              title: 'Mármol',
              imagePath: 'assets/marmol.png',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const MarmolScreen()),
              ),
            ),
        ProductCardItem(
          title: 'Wall Panel',
          imagePath: 'assets/wallpanel.png',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const WallPanelScreen()),
          ),
        ),
      ],
    );
  }
}
// FIN: ProductCardsWidget

// INICIO: ProductCardItem (celda del grid)
final class ProductCardItem extends StatelessWidget {
  final String title;
  final String? imagePath;
  final IconData? iconData;
  final VoidCallback onTap;

  const ProductCardItem({
    super.key,
    required this.title,
    this.imagePath,
    this.iconData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: PulsingImageContainer(
                  imagePath: imagePath,
                  iconData: iconData,
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      height: 1.0,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// FIN: ProductCardItem

// INICIO: PulsingImageContainer (animación suave de las imágenes del grid)
class PulsingImageContainer extends StatefulWidget {
  final String? imagePath;
  final IconData? iconData;

  const PulsingImageContainer({
    super.key,
    this.imagePath,
    this.iconData,
  });

  @override
  State<PulsingImageContainer> createState() =>
      _PulsingImageContainerState();
}

class _PulsingImageContainerState extends State<PulsingImageContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: widget.imagePath != null
          ? Image.asset(
              widget.imagePath!,
              fit: BoxFit.contain,
            )
          : Icon(
              widget.iconData ?? Icons.category,
              size: 40,
              color: Colors.blue.withValues(alpha: 0.7),
            ),
    );
  }
}
// FIN: PulsingImageContainer
// FIN: archivo home_screen.dart
