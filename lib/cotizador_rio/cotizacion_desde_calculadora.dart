// INICIO: archivo cotizacion_desde_calculadora.dart
// Pantalla-resultado UNIFICADA para las 9 calculadoras de Rio
// (baldosas, panel PVC, piso laminado, drywall, cieloraso, wall panel,
// lámina de bambú, mármol, etc.). Diseño acordado con el dueño:
//
//   Columnas: Código | Cantidad | U.Med | Descripción
//   (sin precio unitario por fila, sin total por fila; solo PRECIO
//    TOTAL al pie del cuadro)
//
//   Toggle "Mano de obra": al activarse suma un 70% del total de
//   materiales. En esta versión el porcentaje está quemado en código
//   (0.70). En la v3 vendrá desde el panel super admin en la nube,
//   configurable por tenant (cada distribuidor podrá ajustar su
//   propio porcentaje).
//
//   Botón "Compartir tarjeta": genera una imagen bonita con el logo
//   de Rio, el título del cálculo y solo las DESCRIPCIONES de los
//   materiales (sin cantidades, sin códigos) más el precio final.
//   Se usa para compartir en redes sociales.
//
//   Botón "Cotizar": SOLO visible para distribuidor / premium. Se
//   deshabilita cuando algún ítem tiene esReferencia=true (el
//   usuario no reemplazó el código por defecto de su modelo real).

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../catalogo_rio/catalogo_servicio.dart';
import '../saludo_registro/perfil_usuario/cotizacion_model.dart';
import '../saludo_registro/perfil_usuario/crear_cotizacion_screen.dart';
import '../usuario_rio/usuario_servicio.dart';
import 'tarjeta_compartible.dart';

// INICIO: constante del porcentaje de mano de obra
// En v3 se reemplaza por un valor venido desde el backend
// (GET /metricas_tienda o similar) para que cada tenant lo configure.
const double _porcentajeManoObra = 0.70;
// FIN: constante del porcentaje de mano de obra

// INICIO: modelo ItemCalculadora (interfaz de entrada a esta pantalla)
/// Estructura mínima que debe proveer cualquier calculadora para poder
/// construir una cotización desde su resultado.
///
/// `codigo` es el código del catálogo Rio (ej: "CI032"). Es el que se
/// muestra en la primera columna de la tabla.
///
/// `esReferencia` indica que el código de este ítem fue asumido por la
/// calculadora (un default) y el usuario todavía no lo ajustó a su
/// modelo real. Cuando hay al menos un ítem con esReferencia=true, la
/// pantalla-resultado bloquea el botón "Cotizar" y muestra un aviso.
class ItemCalculadora {
  final String codigo;
  final String descripcion;
  final String unidadMedida;
  final double cantidad;
  final double precioUnitario;
  final bool esReferencia;

  const ItemCalculadora({
    required this.codigo,
    required this.descripcion,
    required this.unidadMedida,
    required this.cantidad,
    required this.precioUnitario,
    this.esReferencia = false,
  });

  /// Subtotal por línea (cantidad × precio unitario).
  double get total => cantidad * precioUnitario;
}
// FIN: modelo ItemCalculadora

// INICIO: pantalla CotizacionDesdeCalculadora
/// Pantalla que recibe los ítems calculados y decide el comportamiento
/// según el nivel del usuario (async).
class CotizacionDesdeCalculadora extends StatefulWidget {
  final String tituloCalculo;
  final String? subtituloArea;
  final List<ItemCalculadora> items;

  const CotizacionDesdeCalculadora({
    super.key,
    required this.tituloCalculo,
    this.subtituloArea,
    required this.items,
  });

  @override
  State<CotizacionDesdeCalculadora> createState() =>
      _CotizacionDesdeCalculadoraState();
}
// FIN: pantalla CotizacionDesdeCalculadora

// INICIO: estado _CotizacionDesdeCalculadoraState
class _CotizacionDesdeCalculadoraState
    extends State<CotizacionDesdeCalculadora> {
  // INICIO: propiedades de estado
  late List<ItemCalculadora> _items;
  bool _incluirManoObra = false;
  // FIN: propiedades de estado

  // INICIO: ciclo de vida
  @override
  void initState() {
    super.initState();
    _items = List<ItemCalculadora>.from(widget.items);
    // Refrescar el rol del usuario por si fue ascendido a distribuidor
    // recientemente. UsuarioServicio es ChangeNotifier, asi que el
    // ListenableBuilder de _tarjetaAcciones reacciona automaticamente.
    // ignore: unawaited_futures
    UsuarioServicio.instancia.refrescarPerfil();
  }
  // FIN: ciclo de vida

  // INICIO: cálculos derivados
  double get _totalMateriales =>
      _items.fold(0.0, (acc, e) => acc + e.total);

  double get _totalManoObra =>
      _incluirManoObra ? _totalMateriales * _porcentajeManoObra : 0.0;

  double get _totalGeneral => _totalMateriales + _totalManoObra;

  bool get _hayReferencias =>
      _items.any((it) => it.esReferencia);

  // INICIO: detectar si la nube no respondió
  // Si TODOS los ítems tienen precio 0 Y descripción de "[no encontrado]"
  // significa que el catálogo no bajó de la nube. La UI muestra banner.
  bool get _catalogoNoCargo {
    if (_items.isEmpty) return false;
    return _items.every(
      (it) => it.precioUnitario == 0 &&
          it.descripcion.startsWith('[') &&
          it.descripcion.contains('no encontrado'),
    );
  }
  // FIN: detectar si la nube no respondió

  // OJO: en versiones previas esta pantalla tenia "_abrirSelectorAgregar"
  // y los buscadores de Catalogo Rio / Mis Productos. Se eliminaron
  // porque los items adicionales ahora se agregan en el COTIZADOR
  // (CrearCotizacionScreen) que tiene el spreadsheet con "+ Agregar
  // linea" y abre los mismos buscadores desde alli.

  // INICIO: navegar a CrearCotizacionScreen con items iniciales
  Future<void> _irACotizar() async {
    // INICIO: hook v3 para SUNAT boleta/factura
    // En la v3, aquí se ramificará el flujo: si el usuario es premium y
    // activa SUNAT, se invocará una variante "CrearBoletaSunatScreen" en
    // lugar de CrearCotizacionScreen. Por ahora premium y distribuidor
    // comparten la misma pantalla de cotización.
    // FIN: hook v3 para SUNAT boleta/factura

    final List<ItemCotizacion> iniciales = _items
        .map(
          (e) => ItemCotizacion(
            codigo: e.codigo,
            descripcion: e.descripcion,
            unidad: e.unidadMedida,
            cantidad: e.cantidad,
            precioUnitario: e.precioUnitario,
          ),
        )
        .toList();

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CrearCotizacionScreen(itemsIniciales: iniciales),
      ),
    );
  }
  // FIN: navegar a CrearCotizacionScreen

  // INICIO: compartir tarjeta (captura off-screen y comparte)
  // Se usa ScreenshotController.captureFromWidget para renderizar la
  // TarjetaCompartible fuera de la pantalla, sin tener que mostrarla
  // al usuario primero. Esto da una imagen limpia y con tamaño fijo.
  Future<void> _compartirTarjeta() async {
    try {
      final ScreenshotController controlador = ScreenshotController();
      final Uint8List bytes = await controlador.captureFromWidget(
        MediaQuery(
          data: MediaQuery.of(context),
          child: TarjetaCompartible(
            tituloCalculo: widget.tituloCalculo,
            subtituloArea: widget.subtituloArea,
            items: _items,
            totalGeneral: _totalGeneral,
            incluyeManoObra: _incluirManoObra,
          ),
        ),
        pixelRatio: 3.0,
        delay: const Duration(milliseconds: 100),
      );

      final XFile archivo = XFile.fromData(
        bytes,
        mimeType: 'image/png',
        name: 'cotizacion_rio.png',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [archivo],
          text:
              '${widget.tituloCalculo}\n'
              'S/ ${_totalGeneral.toStringAsFixed(2)} '
              '(referencial) - Rio Decoration',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo generar la tarjeta: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
  // FIN: compartir tarjeta

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        title: Text(widget.tituloCalculo),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: UsuarioServicio.instancia,
          builder: (ctx, _) {
            final puedeCotizar = UsuarioServicio.instancia.puedeEditar;
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // INICIO: cabecera compacta con area + mano obra + compartir
                        // Una sola fila reune los 3 controles que antes estaban
                        // dispersos: subtitulo del area, switch mano de obra y
                        // boton compartir tarjeta. Pedido del dueno: mas conciso.
                        _tarjetaCabezaCalculo(),
                        // FIN: cabecera compacta
                        if (_catalogoNoCargo) _bannerCatalogoCaido(),
                        if (_hayReferencias && !_catalogoNoCargo)
                          _avisoReferencia(),
                        _tarjetaTabla(),
                        const SizedBox(height: 12),
                        _tarjetaAcciones(mostrarCotizar: puedeCotizar),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // INICIO: cabecera compacta del calculo
  // Reune en una sola fila: medida calculada (subtituloArea, opcional),
  // toggle compacto "Mano de obra" y boton circular "Compartir tarjeta".
  // Pedido del dueno: el "modo tecnico" debe ser corto y conciso, todas
  // las acciones rapidas accesibles desde arriba sin scrollear.
  Widget _tarjetaCabezaCalculo() {
    final hayArea = widget.subtituloArea != null &&
        widget.subtituloArea!.trim().isNotEmpty;
    // INICIO: dejar solo "Area X" (sin las medidas X x Y intermedias)
    // El subtitulo viene de la calculadora como "Area 12 x 12 m = 144.00 m2".
    // Pedido del dueno: mostrar solo el resultado, no el detalle de medidas.
    // Tomamos lo que esta despues del ultimo "=" y le anteponemos "Area ".
    String textoArea = hayArea ? widget.subtituloArea! : 'Cálculo Rio';
    if (hayArea && textoArea.contains('=')) {
      final resultado = textoArea.split('=').last.trim();
      if (resultado.isNotEmpty) {
        textoArea = 'Área $resultado';
      }
    }
    // FIN: dejar solo "Area X"
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          children: [
            // INICIO: bloque medida (icono + texto del area)
            Icon(Icons.straighten, color: Colors.blue.shade700, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                textoArea,
                style: TextStyle(
                  color: Colors.blue.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            // FIN: bloque medida
            const SizedBox(width: 6),
            // INICIO: toggle compacto mano de obra
            // Filter chip pequeno: mas chico que un SwitchListTile y entra
            // en la misma fila. Texto fijo "M.Obra" para no ocupar espacio.
            FilterChip(
              label: Text(
                'M.Obra',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _incluirManoObra
                      ? Colors.white
                      : Colors.blue.shade800,
                ),
              ),
              selected: _incluirManoObra,
              onSelected: (v) => setState(() => _incluirManoObra = v),
              selectedColor: Colors.blue.shade700,
              backgroundColor: Colors.white,
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.blue.shade300),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            // FIN: toggle compacto mano de obra
            const SizedBox(width: 4),
            // INICIO: boton compartir tarjeta (icono solo)
            IconButton(
              tooltip: 'Compartir tarjeta',
              onPressed: _compartirTarjeta,
              icon: Icon(Icons.share, color: Colors.blue.shade700),
              visualDensity: VisualDensity.compact,
            ),
            // FIN: boton compartir tarjeta
            // INICIO: boton PDF (atajo para cotizar y guardar)
            // Solo aparece para distribuidor/premium (los unicos que pueden
            // generar cotizaciones). Lleva al flujo de CrearCotizacionScreen
            // donde se completan datos del cliente, se guarda la cotizacion
            // y desde alli se comparte el PDF.
            ListenableBuilder(
              listenable: UsuarioServicio.instancia,
              builder: (ctx, _) {
                if (!UsuarioServicio.instancia.puedeEditar) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  tooltip: 'Cotizar y compartir PDF',
                  onPressed: (_items.isEmpty || _hayReferencias)
                      ? null
                      : _irACotizar,
                  icon: Icon(
                    Icons.picture_as_pdf,
                    color: Colors.red.shade700,
                  ),
                  visualDensity: VisualDensity.compact,
                );
              },
            ),
            // FIN: boton PDF
          ],
        ),
      ),
    );
  }
  // FIN: cabecera compacta del calculo

  // INICIO: banner — el catálogo de la nube no respondió
  // Aparece cuando todos los ítems tienen precio 0 y "[no encontrado]".
  // Muestra el motivo real (ej: HTTP 401, sin sesión, timeout) leyéndolo
  // de CatalogoServicio.ultimoError. Botón para forzar reintentar.
  Widget _bannerCatalogoCaido() {
    final String motivo =
        CatalogoServicio.instancia.ultimoError ?? 'Sin detalle';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_off, color: Colors.red.shade700),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'No se pudo cargar el catálogo de la nube',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Motivo: $motivo',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade400),
                ),
                onPressed: _reintentarSincronizar,
                icon: const Icon(Icons.refresh),
                label: const Text('REINTENTAR SINCRONIZAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reintentarSincronizar() async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Reintentando bajar catálogo de la nube...'),
        duration: Duration(seconds: 2),
      ),
    );
    try {
      await CatalogoServicio.instancia.limpiarCache();
      await CatalogoServicio.instancia.obtenerCatalogo(forzarRefresh: true);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Catálogo sincronizado. Vuelve a calcular para ver los precios.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Sigue fallando: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  // FIN: banner catálogo caído

  // INICIO: aviso de código de referencia sin cambiar
  Widget _avisoReferencia() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.amber.shade800),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Observación: estás usando un código de referencia. '
                'Cámbialo por el código real de tu modelo para cotizar '
                'con tus socios.',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // FIN: aviso de código de referencia

  // INICIO: tabla de ítems con PRECIO TOTAL al pie
  // Se reemplazó DataTable (que requería scroll horizontal) por un Table
  // con FlexColumnWidth: las 4 columnas se reparten el ancho disponible,
  // así TODO entra en una pantalla sin tener que mover los costados.
  // Texto chico (12-13px) y descripción ellipsis a 2 líneas.
  Widget _tarjetaTabla() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MATERIALES CALCULADOS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            // INICIO: tabla flexible (sin scroll horizontal)
            // Pedido del dueno: pegar Cant. al Codigo y dar un poquito mas
            // de espacio a "Unid." para que el header no se rompa en dos
            // lineas (antes decia "U.Me / d").
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.5), // Código
                1: FlexColumnWidth(1.0), // Cantidad
                2: FlexColumnWidth(1.2), // Unidad
                3: FlexColumnWidth(5.3), // Descripción
              },
              border: TableBorder.symmetric(
                inside: BorderSide(
                  color: Colors.grey.shade200,
                  width: 0.5,
                ),
              ),
              defaultVerticalAlignment:
                  TableCellVerticalAlignment.middle,
              children: [
                // Cabecera
                TableRow(
                  decoration: BoxDecoration(color: Colors.blue.shade50),
                  children: const [
                    _CeldaCabecera('Código'),
                    _CeldaCabecera('Cant.'),
                    _CeldaCabecera('Unid.'),
                    _CeldaCabecera('Descripción'),
                  ],
                ),
                // Filas de productos
                for (final it in _items)
                  TableRow(
                    children: [
                      _CeldaCodigo(
                        codigo: it.codigo,
                        esReferencia: it.esReferencia,
                      ),
                      _CeldaTexto(
                        it.cantidad.toStringAsFixed(
                          it.cantidad.truncateToDouble() == it.cantidad
                              ? 0
                              : 2,
                        ),
                      ),
                      _CeldaTexto(it.unidadMedida),
                      _CeldaTexto(it.descripcion, maxLineas: 2),
                    ],
                  ),
              ],
            ),
            // FIN: tabla flexible
            // OJO: el boton "+ Agregar productos" se ELIMINO de esta
            // pantalla. La pantalla tecnica solo muestra lo calculado.
            // Para sumar mas items se hace en el COTIZADOR (donde sale
            // el spreadsheet con codigo/cantidad/precio editable).
            const Divider(height: 18),
            // INICIO: precio total destacado
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'PRECIO TOTAL:  ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'S/ ${_totalGeneral.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            // FIN: precio total
            if (_incluirManoObra)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.check_circle,
                        size: 14, color: Colors.green.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Mano de obra incluida',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
  // FIN: tabla de ítems

  // INICIO: tarjeta con el boton COTIZAR
  // El boton VOLVER se ELIMINO porque la flecha del AppBar ya cumple esa
  // funcion. Pedido del dueno: pantalla mas compacta, sin verdes abajo.
  Widget _tarjetaAcciones({required bool mostrarCotizar}) {
    if (!mostrarCotizar) return const SizedBox.shrink();
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Tooltip(
          message: _hayReferencias
              ? 'Ingresa el código real de tu modelo para cotizar'
              : '',
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: (_items.isEmpty || _hayReferencias)
                  ? null
                  : _irACotizar,
              icon: const Icon(Icons.request_quote),
              label: const Text(
                'COTIZAR',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  // FIN: tarjeta con el boton COTIZAR
}
// FIN: estado _CotizacionDesdeCalculadoraState

// INICIO: celdas auxiliares de la tabla
// Widgets pequeños y reutilizables para que la tabla sea consistente
// y compacta (todo entra en una pantalla, sin scroll horizontal).
class _CeldaCabecera extends StatelessWidget {
  final String texto;
  const _CeldaCabecera(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Text(
        texto,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class _CeldaTexto extends StatelessWidget {
  final String texto;
  final int maxLineas;
  const _CeldaTexto(this.texto, {this.maxLineas = 1});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 12, color: Colors.black87),
        maxLines: maxLineas,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _CeldaCodigo extends StatelessWidget {
  final String codigo;
  final bool esReferencia;
  const _CeldaCodigo({required this.codigo, required this.esReferencia});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              codigo,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: esReferencia
                    ? Colors.amber.shade900
                    : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (esReferencia) ...[
            const SizedBox(width: 3),
            Icon(
              Icons.warning_amber_rounded,
              size: 12,
              color: Colors.amber.shade800,
            ),
          ],
        ],
      ),
    );
  }
}
// FIN: celdas auxiliares
// FIN: archivo cotizacion_desde_calculadora.dart
