// INICIO ARCHIVO CREAR COTIZACION SCREEN
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../cotizador_rio/buscador_mis_productos_widget.dart';
import '../../cotizador_rio/buscador_productos_widget.dart';
import 'cotizacion_model.dart';
import 'cotizacion_service.dart';

/// Pantalla principal del COTIZADOR de Rio.
/// Formato spreadsheet acordado con el dueno:
///   N | CODIGO | CANT | UNID | DESCRIPCION | V.UNIT | TOTAL | 🗑
/// Solo CANT y V.UNIT son editables. CODIGO/DESC/UNID se auto-jalan
/// del catalogo Rio o de "Mis Productos" al agregar la linea.
///
/// Pedido del dueno (post 2.0.24):
///   - Nada de "Incluir IGV / Op. Gravadas / IGV" en pantalla.
///     Solo muestra "TOTAL COTIZADO" (es cotizacion, no boleta).
///   - Sin tarjetas de Condiciones Comerciales ni Firma.
///   - Disclaimer grande al pie: "SOLO COTIZACION - NO TIENE VALOR DE PAGO".
///   - Al guardar, NO volver a la pantalla calculada: generar el PDF y
///     abrir el dialogo "compartir" inmediatamente.
class CrearCotizacionScreen extends StatefulWidget {
  final Cotizacion? cotizacionExistente;
  final List<ItemCotizacion>? itemsIniciales;

  const CrearCotizacionScreen({
    super.key,
    this.cotizacionExistente,
    this.itemsIniciales,
  });

  @override
  State<CrearCotizacionScreen> createState() => _CrearCotizacionScreenState();
}

// INICIO: estado mutable de cada fila del spreadsheet
class _FilaItem {
  String codigo;
  String descripcion;
  String unidad;
  TextEditingController cantCtrl;
  TextEditingController precioCtrl;

  _FilaItem({
    required this.codigo,
    required this.descripcion,
    required this.unidad,
    required double cantidad,
    required double precioUnitario,
  })  : cantCtrl = TextEditingController(text: _fmt(cantidad)),
        precioCtrl = TextEditingController(text: precioUnitario.toStringAsFixed(2));

  static String _fmt(double v) =>
      v.truncateToDouble() == v ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  double get cantidad => double.tryParse(cantCtrl.text.replaceAll(',', '.')) ?? 0;
  double get precioUnitario =>
      double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0;
  double get total => cantidad * precioUnitario;

  ItemCotizacion toItem() => ItemCotizacion(
        codigo: codigo,
        descripcion: descripcion,
        unidad: unidad,
        cantidad: cantidad,
        precioUnitario: precioUnitario,
      );

  void dispose() {
    cantCtrl.dispose();
    precioCtrl.dispose();
  }
}
// FIN: estado mutable de cada fila

class _CrearCotizacionScreenState extends State<CrearCotizacionScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  bool _guardando = false;
  late Cotizacion _cotizacion;

  final _nombreClienteCtrl = TextEditingController();
  final _docClienteCtrl = TextEditingController();
  String _tipoDocCliente = 'DNI';
  final _direccionClienteCtrl = TextEditingController();

  final List<_FilaItem> _filas = [];

  @override
  void initState() {
    super.initState();
    _inicializarFormulario();
  }

  @override
  void dispose() {
    for (final f in _filas) {
      f.dispose();
    }
    _nombreClienteCtrl.dispose();
    _docClienteCtrl.dispose();
    _direccionClienteCtrl.dispose();
    super.dispose();
  }

  Future<void> _inicializarFormulario() async {
    if (widget.cotizacionExistente != null) {
      _cotizacion = widget.cotizacionExistente!;
    } else {
      _cotizacion = await CotizacionService.crearNuevaCotizacion();
    }

    _nombreClienteCtrl.text = _cotizacion.nombreCliente;
    if (_cotizacion.rucCliente.isNotEmpty) {
      _docClienteCtrl.text = _cotizacion.rucCliente;
      _tipoDocCliente = 'RUC';
    } else {
      _docClienteCtrl.text = _cotizacion.dniCliente;
      _tipoDocCliente = 'DNI';
    }

    _direccionClienteCtrl.text = _cotizacion.direccionCliente;

    for (final it in _cotizacion.items) {
      _filas.add(_filaDesdeItem(it));
    }

    if (widget.itemsIniciales != null && widget.cotizacionExistente == null) {
      for (final it in widget.itemsIniciales!) {
        _filas.add(_filaDesdeItem(it));
      }
    }

    setState(() => _isLoading = false);
  }

  _FilaItem _filaDesdeItem(ItemCotizacion it) => _FilaItem(
        codigo: it.codigo,
        descripcion: it.descripcion,
        unidad: it.unidad.isEmpty ? 'UND' : it.unidad,
        cantidad: it.cantidad,
        precioUnitario: it.precioUnitario,
      );

  // INICIO: total reactivo (suma de todas las lineas)
  double get _totalCotizado => _filas.fold(0.0, (sum, f) => sum + f.total);
  // FIN: total reactivo

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        title: Text(widget.cotizacionExistente != null
            ? 'Editar cotización'
            : 'Nueva cotización'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              _buildClienteCompacto(),
              const SizedBox(height: 8),
              _buildSpreadsheet(),
              const SizedBox(height: 8),
              _buildTotalCotizado(),
              const SizedBox(height: 12),
              _buildSelloDisclaimer(),
              const SizedBox(height: 12),
              _buildBotonGuardar(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // INICIO: tarjeta CLIENTE compacta
  Widget _buildClienteCompacto() {
    final dec = InputDecoration(
      isDense: true,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 6),
                Text(
                  'CLIENTE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nombreClienteCtrl,
              style: const TextStyle(fontSize: 13),
              decoration: dec.copyWith(labelText: 'Nombre / Empresa *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                SizedBox(
                  width: 78,
                  child: DropdownButtonFormField<String>(
                    isDense: true,
                    value: _tipoDocCliente,
                    decoration: dec,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'DNI', child: Text('DNI')),
                      DropdownMenuItem(value: 'RUC', child: Text('RUC')),
                    ],
                    onChanged: (v) => setState(() => _tipoDocCliente = v!),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextFormField(
                    controller: _docClienteCtrl,
                    style: const TextStyle(fontSize: 13),
                    decoration: dec.copyWith(labelText: 'Número'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _direccionClienteCtrl,
              style: const TextStyle(fontSize: 13),
              decoration: dec.copyWith(labelText: 'Dirección'),
            ),
          ],
        ),
      ),
    );
  }
  // FIN: tarjeta CLIENTE compacta

  // INICIO: tabla spreadsheet de items
  Widget _buildSpreadsheet() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.table_chart,
                    size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 6),
                Text(
                  'PRODUCTOS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(0.6),  // N
                1: FlexColumnWidth(1.6),  // CODIGO
                2: FlexColumnWidth(1.4),  // CANT (editable)
                3: FlexColumnWidth(1.0),  // UNID
                4: FlexColumnWidth(3.4),  // DESCRIPCION
                5: FlexColumnWidth(1.7),  // V.UNIT (editable)
                6: FlexColumnWidth(1.7),  // TOTAL
                7: FlexColumnWidth(0.7),  // 🗑
              },
              border: TableBorder.all(
                color: Colors.grey.shade300,
                width: 0.5,
              ),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                _filaCabecera(),
                for (int i = 0; i < _filas.length; i++) _filaDato(i),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _abrirSelectorAgregar,
                icon: Icon(Icons.add_circle,
                    color: Colors.blue.shade700, size: 22),
                label: Text(
                  '+ Agregar línea',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TableRow _filaCabecera() {
    TableCell ch(String t, {TextAlign align = TextAlign.center}) => TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Text(
              t,
              textAlign: align,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: Colors.black87,
              ),
            ),
          ),
        );
    return TableRow(
      decoration: BoxDecoration(color: Colors.blue.shade50),
      children: [
        ch('N°'),
        ch('CÓDIGO'),
        ch('CANT.'),
        ch('UNID.'),
        ch('DESCRIPCIÓN', align: TextAlign.left),
        ch('V.UNIT'),
        ch('TOTAL'),
        ch(''),
      ],
    );
  }

  TableRow _filaDato(int i) {
    final f = _filas[i];
    final esPar = i % 2 == 0;
    return TableRow(
      decoration: BoxDecoration(
        color: esPar ? Colors.white : Colors.grey.shade50,
      ),
      children: [
        TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${i + 1}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              f.codigo.isEmpty ? '—' : f.codigo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        _celdaInput(f.cantCtrl, alinear: TextAlign.center),
        TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              f.unidad,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ),
        TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              f.descripcion,
              style: const TextStyle(fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        _celdaInput(f.precioCtrl, alinear: TextAlign.right),
        TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              f.total.toStringAsFixed(2),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        TableCell(
          child: IconButton(
            tooltip: 'Eliminar línea',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            icon: Icon(Icons.delete_outline,
                size: 18, color: Colors.red.shade600),
            onPressed: () {
              setState(() {
                _filas[i].dispose();
                _filas.removeAt(i);
              });
            },
          ),
        ),
      ],
    );
  }

  TableCell _celdaInput(TextEditingController ctrl, {required TextAlign alinear}) {
    return TableCell(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: TextField(
          controller: ctrl,
          textAlign: alinear,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          style: const TextStyle(fontSize: 11),
          decoration: InputDecoration(
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
    );
  }
  // FIN: tabla spreadsheet

  // INICIO: bottomsheet "Agregar linea"
  Future<void> _abrirSelectorAgregar() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  'Agregar línea desde:',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              ListTile(
                leading: Icon(Icons.add_shopping_cart,
                    color: Colors.blue.shade700),
                title: const Text('Catálogo Rio',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Productos del catálogo compartido'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _abrirBuscadorCatalogo();
                },
              ),
              ListTile(
                leading: Icon(Icons.inventory_2,
                    color: Colors.green.shade700),
                title: const Text('Mis Productos',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Productos de tu tienda'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _abrirBuscadorMisProductos();
                },
              ),
              const Divider(height: 0),
              ListTile(
                leading:
                    Icon(Icons.edit_note, color: Colors.grey.shade700),
                title: const Text('Línea manual (sin catálogo)',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Escribir descripción y precio a mano'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _dialogoAgregarManual();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _abrirBuscadorCatalogo() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: BuscadorProductosWidget(
            onItemsConfirmados: (List<ItemSeleccionado> seleccion) {
              setState(() {
                for (final s in seleccion) {
                  _filas.add(_FilaItem(
                    codigo: s.producto.codigo,
                    descripcion: s.producto.descripcion,
                    unidad: s.producto.unidadMedida.isEmpty
                        ? 'UND'
                        : s.producto.unidadMedida,
                    cantidad: s.cantidad,
                    precioUnitario: s.producto.precioVenta,
                  ));
                }
              });
              Navigator.of(ctx).pop();
            },
          ),
        );
      },
    );
  }

  Future<void> _abrirBuscadorMisProductos() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: BuscadorMisProductosWidget(
            onItemsConfirmados: (List<ItemMisSeleccionado> seleccion) {
              setState(() {
                for (final s in seleccion) {
                  _filas.add(_FilaItem(
                    codigo: s.producto.codigo,
                    descripcion: s.producto.descripcion,
                    unidad: s.producto.unidadMedida.isEmpty
                        ? 'UND'
                        : s.producto.unidadMedida,
                    cantidad: s.cantidad,
                    precioUnitario: s.producto.precioVenta,
                  ));
                }
              });
              Navigator.of(ctx).pop();
            },
          ),
        );
      },
    );
  }

  void _dialogoAgregarManual() {
    final dCtrl = TextEditingController();
    final cCtrl = TextEditingController(text: '1');
    final pCtrl = TextEditingController();
    String unidad = 'UND';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Línea manual'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dCtrl,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: cCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Cantidad'),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 90,
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: unidad,
                      items: const [
                        DropdownMenuItem(value: 'UND', child: Text('UND')),
                        DropdownMenuItem(value: 'M2', child: Text('M2')),
                        DropdownMenuItem(value: 'ML', child: Text('ML')),
                        DropdownMenuItem(value: 'CAJ', child: Text('CAJ')),
                        DropdownMenuItem(value: 'KG', child: Text('KG')),
                        DropdownMenuItem(value: 'GLN', child: Text('GLN')),
                        DropdownMenuItem(value: 'JGO', child: Text('JGO')),
                      ],
                      onChanged: (v) => setSt(() => unidad = v ?? 'UND'),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: pCtrl,
                decoration:
                    const InputDecoration(labelText: 'Precio unitario S/'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('CANCELAR')),
            ElevatedButton(
              onPressed: () {
                if (dCtrl.text.trim().isEmpty || pCtrl.text.trim().isEmpty) {
                  return;
                }
                setState(() {
                  _filas.add(_FilaItem(
                    codigo: '',
                    descripcion: dCtrl.text.trim(),
                    unidad: unidad,
                    cantidad: double.tryParse(
                            cCtrl.text.replaceAll(',', '.')) ??
                        1,
                    precioUnitario: double.tryParse(
                            pCtrl.text.replaceAll(',', '.')) ??
                        0,
                  ));
                });
                Navigator.pop(ctx);
              },
              child: const Text('AGREGAR'),
            ),
          ],
        ),
      ),
    );
  }
  // FIN: bottomsheet "Agregar linea"

  // INICIO: TOTAL COTIZADO (sin desglose IGV)
  // Pedido del dueno: es cotizacion, no boleta. Nada de "Op. Gravadas",
  // "IGV", "Incluir IGV". Solo el total final que el cliente ve.
  Widget _buildTotalCotizado() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'TOTAL COTIZADO',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              'S/ ${_totalCotizado.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // FIN: TOTAL COTIZADO

  // INICIO: sello/disclaimer "solo cotizacion - no tiene valor de pago"
  // Pedido del dueno: que se vea grande y claro tipo sello, para que nadie
  // confunda este documento con una boleta o factura.
  Widget _buildSelloDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade700, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            'SOLO COTIZACIÓN',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: Colors.amber.shade900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Este documento no tiene valor de pago.\nNo es boleta ni factura oficial.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.amber.shade900,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
  // FIN: sello/disclaimer

  Widget _buildBotonGuardar() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _guardando ? null : _guardarYCompartirPdf,
        icon: _guardando
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.picture_as_pdf, color: Colors.white),
        label: Text(
          _guardando ? 'Generando PDF...' : 'GUARDAR Y COMPARTIR PDF',
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade700,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  // INICIO: guardar + generar PDF + abrir share inmediato
  // Pedido del dueno: NO volver a la pantalla calculada y NO obligar al
  // usuario a ir al menu Cotizaciones a buscar el PDF para compartirlo.
  // Tras pulsar el boton, en un solo paso: guardar -> generar PDF ->
  // abrir el dialogo nativo de "compartir" -> recien cerrar la pantalla.
  Future<void> _guardarYCompartirPdf() async {
    if (!_formKey.currentState!.validate()) return;
    if (_filas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos una línea')),
      );
      return;
    }

    setState(() => _guardando = true);

    final cot = _cotizacion.copyWith(
      nombreCliente: _nombreClienteCtrl.text,
      rucCliente: _tipoDocCliente == 'RUC' ? _docClienteCtrl.text : '',
      dniCliente: _tipoDocCliente == 'DNI' ? _docClienteCtrl.text : '',
      direccionCliente: _direccionClienteCtrl.text,
      items: _filas.map((f) => f.toItem()).toList(),
    );

    try {
      await CotizacionService.guardarCotizacion(cot);
      await CotizacionService.generarYCompartirPdf(cot);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generando PDF: $e')),
      );
    }
  }
  // FIN: guardar + share inmediato
}
// FIN ARCHIVO CREAR COTIZACION SCREEN
