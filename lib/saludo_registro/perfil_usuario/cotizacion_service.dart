// INICIO ARCHIVO COTIZACION SERVICE
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'cotizacion_model.dart';
import 'perfil_usuario_service.dart';
import '../../usuario_rio/usuario_servicio.dart';

// INICIO: datos institucionales fijos de Rio Importaciones
/// Solo conserva sitio web (footer del PDF) y URL backend (cliente HTTP).
/// El resto (razon social, titular, RUC, direccion) ahora viene del perfil
/// del usuario porque el formato cambio: el header del PDF se arma desde
/// los campos del perfil del distribuidor (razonSocialEmisor, etc.).
class _DatosOficialesRio {
  static const String sitioWeb = 'www.riodecoration.com';
  static const String backendUrl =
      'https://www.riodecoration.com/app/backend/api.php';
}
// FIN: datos institucionales fijos

/// Servicio para la gestión de cotizaciones en Rio: Almacenamiento y PDF
class CotizacionService {
  static const String _keyCotizaciones = 'rio_cotizaciones_lista';
  static const String _keyContador = 'rio_cotiz_correlativo';

  // INICIO: rebrand Rio Importaciones
  /// URL del backend Rio Importaciones que reemplaza a la antigua de
  /// la app hermana ASOLVSA.
  static const String urlBackendRio = _DatosOficialesRio.backendUrl;

  /// Genera el siguiente folio en formato COT-NNNNNNNN (8 digitos, sin
  /// anio). Pedido para imitar el formato del ERP que usa el dueno.
  static Future<String> generarNumeroCotizacion() async {
    final prefs = await SharedPreferences.getInstance();
    final contador = (prefs.getInt(_keyContador) ?? 0) + 1;
    await prefs.setInt(_keyContador, contador);
    return 'COT-${contador.toString().padLeft(8, '0')}';
  }
  // FIN: rebrand Rio Importaciones

  /// Inicializa una nueva cotización con los datos de la empresa guardados en el perfil
  static Future<Cotizacion> crearNuevaCotizacion() async {
    final perfil = await PerfilUsuarioService.obtenerPerfil();
    final numero = await generarNumeroCotizacion();
    final ahora = DateTime.now();

    return Cotizacion(
      id: ahora.millisecondsSinceEpoch.toString(),
      numeroCotizacion: numero,
      fecha: ahora,
      fechaVencimiento: ahora.add(const Duration(days: 15)),
      rucEmisor: perfil?.ruc ?? '',
      razonSocialEmisor: perfil?.razonSocial ?? perfil?.nombreTaller ?? 'RIO DECORATION',
      direccionEmisor: perfil?.direccionTaller ?? perfil?.direccionFiscal ?? '',
      telefonoEmisor: perfil?.telefonoTaller ?? '',
      emailEmisor: perfil?.emailTaller ?? '',
      logoEmisor: perfil?.logoTaller,
      firmaElectronica: perfil?.firmaTaller,
      nombreCliente: '',
      items: [],
    );
  }

  /// Persistencia local en SharedPreferences
  static Future<bool> guardarCotizacion(Cotizacion cotizacion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listaJson = prefs.getString(_keyCotizaciones) ?? '[]';
      final lista = List<Map<String, dynamic>>.from(json.decode(listaJson));

      final index = lista.indexWhere((c) => c['id'] == cotizacion.id);
      if (index >= 0) {
        lista[index] = cotizacion.toMap();
      } else {
        lista.insert(0, cotizacion.toMap());
      }

      return await prefs.setString(_keyCotizaciones, json.encode(lista));
    } catch (e) {
      debugPrint('Error guardando cotización Rio: $e');
      return false;
    }
  }

  /// Recupera el historial completo de cotizaciones
  static Future<List<Cotizacion>> obtenerCotizaciones() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listaJson = prefs.getString(_keyCotizaciones) ?? '[]';
      final lista = List<Map<String, dynamic>>.from(json.decode(listaJson));
      return lista.map((m) => Cotizacion.fromMap(m)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Elimina un registro de cotización
  static Future<bool> eliminarCotizacion(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listaJson = prefs.getString(_keyCotizaciones) ?? '[]';
      final lista = List<Map<String, dynamic>>.from(json.decode(listaJson));
      lista.removeWhere((c) => c['id'] == id);
      return await prefs.setString(_keyCotizaciones, json.encode(lista));
    } catch (e) {
      return false;
    }
  }

  /// Logica de generacion de PDF estilo SUNAT y envio por compartir.
  /// Si la cotizacion no trae vendedor, usa el primer nombre del usuario
  /// logueado (UsuarioServicio.instancia.actual).
  static Future<void> generarYCompartirPdf(Cotizacion cotizacion) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy');
    final numberFormat = NumberFormat('#,##0.00', 'es_PE');

    // INICIO: logo del PDF
    // Se toma de assets/logo.png salvo que el distribuidor haya subido el
    // suyo en el perfil (cotizacion.logoEmisor).
    Uint8List? logoBytes;
    if (cotizacion.logoEmisor != null) {
      final file = File(cotizacion.logoEmisor!);
      if (await file.exists()) logoBytes = await file.readAsBytes();
    }
    if (logoBytes == null) {
      try {
        final assetData = await rootBundle.load('assets/logo.png');
        logoBytes = assetData.buffer.asUint8List();
      } catch (_) {
        // Si el asset no carga, el PDF sigue sin logo.
      }
    }
    // FIN: logo del PDF

    // INICIO: vendedor por defecto = primer nombre del usuario logueado
    // Pedido del dueno: el campo VENDEDOR del PDF debe mostrar el primer
    // nombre del que esta usando la app. Si la cotizacion ya trae uno
    // explicito (futuro: editor manual) lo respetamos.
    String vendedor = cotizacion.vendedor;
    if (vendedor.isEmpty) {
      final u = UsuarioServicio.instancia.actual;
      if (u != null && u.nombre.trim().isNotEmpty) {
        vendedor = u.nombre.trim().split(RegExp(r'\s+')).first;
      }
    }
    // FIN: vendedor por defecto

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          buildBackground: (ctx) => _buildSelloAgua(),
        ),
        header: (context) => _buildPdfHeader(cotizacion, logoBytes),
        footer: (context) => _buildPdfFooter(context),
        build: (context) => [
          _buildPdfClienteBox(cotizacion, dateFormat),
          pw.SizedBox(height: 12),
          _buildPdfTable(cotizacion, numberFormat),
          pw.SizedBox(height: 10),
          _buildPdfPie(cotizacion, vendedor, numberFormat),
          pw.SizedBox(height: 14),
          _buildPdfDisclaimer(),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/Rio_Cotizacion_${cotizacion.numeroCotizacion}.pdf');
    await file.writeAsBytes(await pdf.save());

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Cotización Rio - ${cotizacion.nombreCliente}',
      ),
    );
  }

  // INICIO: sello de agua diagonal "SOLO COTIZACION"
  // Background gris muy claro rotado 30deg que cruza toda la pagina,
  // visible pero sin tapar el contenido. Refuerza que el documento NO
  // es boleta ni factura.
  static pw.Widget _buildSelloAgua() {
    return pw.Center(
      child: pw.Transform.rotate(
        angle: 0.5,
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text(
              'SOLO COTIZACIÓN',
              style: pw.TextStyle(
                fontSize: 70,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromInt(0x14000000),
              ),
            ),
            pw.Text(
              'NO TIENE VALOR DE PAGO',
              style: pw.TextStyle(
                fontSize: 26,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromInt(0x14000000),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // FIN: sello de agua

  // INICIO: disclaimer al pie (visible)
  // Texto legal claro debajo de los totales para que el cliente entienda
  // que recibe una cotizacion referencial.
  static pw.Widget _buildPdfDisclaimer() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey700, width: 0.6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            'SOLO COTIZACIÓN — NO TIENE VALOR DE PAGO',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Este documento no es una boleta ni factura oficial. Es solo una cotización referencial.',
            style: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    );
  }
  // FIN: disclaimer al pie

  // INICIO: header del PDF (formato SUNAT-like)
  // Layout 3 columnas: logo | datos emisor (titular, direccion, email) |
  // cuadro derecho con RUC + COTIZACION + numero correlativo. Sin fecha
  // en el cuadro derecho (la fecha vive en el cuadro de datos del cliente).
  static pw.Widget _buildPdfHeader(Cotizacion cot, Uint8List? logo) {
    // El titular se muestra en mayusculas como "QUISPE CHOQUE ALICIA".
    // Si la razon social del perfil ya viene en mayusculas se respeta.
    final titular = cot.razonSocialEmisor.toUpperCase();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (logo != null)
            pw.Padding(
              padding: const pw.EdgeInsets.only(right: 10, top: 4),
              child: pw.Image(pw.MemoryImage(logo), width: 70, height: 70),
            ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  titular,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                if (cot.direccionEmisor.isNotEmpty)
                  pw.Text(
                    cot.direccionEmisor,
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
                if (cot.emailEmisor.isNotEmpty)
                  pw.Text(
                    'Email: ${cot.emailEmisor}',
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
              ],
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Container(
            width: 170,
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.black, width: 0.8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'RUC ${cot.rucEmisor}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'COTIZACIÓN',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  cot.numeroCotizacion,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // FIN: header del PDF

  // INICIO: cuadro de datos del cliente (debajo del header)
  // Reproduce el cuadro de la imagen: FECHA EMISION, CLIENTE (entre
  // comillas), RUC, DIRECCION, ESTADO. Una columna fija para etiquetas
  // y otra flexible para valores, separadas por ":".
  static pw.Widget _buildPdfClienteBox(Cotizacion cot, DateFormat fmt) {
    final ruc = cot.rucCliente.isNotEmpty ? cot.rucCliente : cot.dniCliente;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey600, width: 0.6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _filaCliente('FECHA DE EMISIÓN', fmt.format(cot.fecha)),
          _filaCliente('CLIENTE', '"${cot.nombreCliente}"'),
          _filaCliente('RUC', ruc),
          _filaCliente('DIRECCIÓN', cot.direccionCliente),
          _filaCliente('ESTADO', cot.estadoPago),
        ],
      ),
    );
  }

  static pw.Widget _filaCliente(String etiqueta, String valor) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 95,
            child: pw.Text(
              etiqueta,
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
          pw.Text(': ', style: const pw.TextStyle(fontSize: 9)),
          pw.Expanded(
            child: pw.Text(
              valor,
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
  // FIN: cuadro de datos del cliente

  // INICIO: tabla de items 6 columnas (formato SUNAT-like)
  // CODIGO | CANT | UNIDAD | DESCRIPCION | V.UNIT (sin IGV) | TOTAL (con IGV)
  // Header gris, body negro/blanco, alineaciones: codigo/cant/unidad/v.unit
  // /total centrados, descripcion alineada izquierda.
  static pw.Widget _buildPdfTable(Cotizacion cot, NumberFormat fmt) {
    return pw.TableHelper.fromTextArray(
      cellAlignment: pw.Alignment.centerLeft,
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.centerLeft,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.centerRight,
      },
      columnWidths: const {
        0: pw.FlexColumnWidth(1.4),  // CODIGO
        1: pw.FlexColumnWidth(1.0),  // CANT
        2: pw.FlexColumnWidth(1.0),  // UNIDAD
        3: pw.FlexColumnWidth(5.0),  // DESCRIPCION
        4: pw.FlexColumnWidth(1.4),  // V.UNIT
        5: pw.FlexColumnWidth(1.4),  // TOTAL
      },
      headerStyle: pw.TextStyle(
        color: PdfColors.black,
        fontWeight: pw.FontWeight.bold,
        fontSize: 9,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      headers: ['CÓDIGO', 'CANT.', 'UNIDAD', 'DESCRIPCIÓN', 'V.UNIT', 'TOTAL'],
      data: cot.items.map((i) {
        // V.UNIT = precio sin IGV (precioUnitario / 1.18 cuando incluye IGV).
        final vUnit = cot.incluyeIgv ? i.precioUnitario / 1.18 : i.precioUnitario;
        return [
          i.codigo,
          fmt.format(i.cantidad),
          i.unidad,
          i.descripcion,
          fmt.format(vUnit),
          fmt.format(i.subtotal),
        ];
      }).toList(),
    );
  }
  // FIN: tabla de items

  // INICIO: pie del PDF (2 columnas)
  // Izquierda: CONDICION DE PAGO + VENDEDOR
  // Derecha: SUBTOTAL + OP. GRAVADAS + IGV + TOTAL A PAGAR (alineados)
  static pw.Widget _buildPdfPie(Cotizacion cot, String vendedor, NumberFormat fmt) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.RichText(
                text: pw.TextSpan(
                  children: [
                    pw.TextSpan(
                      text: 'CONDICIÓN DE PAGO: ',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.TextSpan(
                      text: cot.condicionPago,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 6),
              pw.RichText(
                text: pw.TextSpan(
                  children: [
                    pw.TextSpan(
                      text: 'VENDEDOR: ',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.TextSpan(
                      text: vendedor.isEmpty ? '-' : vendedor,
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(
          width: 200,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              if (cot.incluyeIgv) ...[
                _filaTotal('SUBTOTAL', cot.opGravadas, fmt),
                _filaTotal('OP. GRAVADAS', cot.opGravadas, fmt),
                _filaTotal('IGV', cot.igv, fmt),
              ] else
                _filaTotal('SUBTOTAL', cot.totalGeneral, fmt),
              _filaTotal('TOTAL COTIZADO', cot.totalGeneral, fmt, bold: true),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _filaTotal(String etiqueta, double valor, NumberFormat fmt,
      {bool bold = false}) {
    final estilo = pw.TextStyle(
      fontSize: 9,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Text('$etiqueta: S/', style: estilo),
          pw.SizedBox(
            width: 70,
            child: pw.Text(
              fmt.format(valor),
              style: estilo,
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
  // FIN: pie del PDF

  static pw.Widget _buildPdfFooter(pw.Context context) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Generado por Rio Importaciones (${_DatosOficialesRio.sitioWeb}) | '
        'Pág ${context.pageNumber}',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
      ),
    );
  }
}
// FIN ARCHIVO COTIZACION SERVICE
