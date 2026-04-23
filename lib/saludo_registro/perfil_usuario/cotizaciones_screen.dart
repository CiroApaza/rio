// INICIO ARCHIVO COTIZACIONES SCREEN
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'cotizacion_model.dart';
import 'cotizacion_service.dart';
import 'crear_cotizacion_screen.dart';
import 'crear_cotizacion_screen.dart';
import 'taller_config_screen.dart';
import 'perfil_usuario_service.dart';
import 'package:open_filex/open_filex.dart';

/// Pantalla que lista las cotizaciones guardadas en Rio
class CotizacionesScreen extends StatefulWidget {
  const CotizacionesScreen({super.key});

  @override
  State<CotizacionesScreen> createState() => _CotizacionesScreenState();
}

class _CotizacionesScreenState extends State<CotizacionesScreen> {
  List<Cotizacion> _cotizaciones = [];
  bool _isLoading = true;
  bool _infoEmpresaConfigurada = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  /// Carga la lista de cotizaciones y verifica si hay datos de empresa
  Future<void> _cargarDatos() async {
    setState(() => _isLoading = true);
    final lista = await CotizacionService.obtenerCotizaciones();
    final perfil = await PerfilUsuarioService.obtenerPerfil();
    
    setState(() {
      _cotizaciones = lista;
      _infoEmpresaConfigurada = (perfil?.nombreTaller.isNotEmpty ?? false) || (perfil?.ruc.isNotEmpty ?? false);
      _isLoading = false;
    });
  }

  /// Inicia el flujo para crear una nueva cotización
  Future<void> _nuevaCotizacion() async {
    if (!_infoEmpresaConfigurada) {
      final irAConfig = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Configuración Requerida'),
          content: const Text('Para generar PDFs profesionales con tu logo y RUC, primero completa los datos de tu empresa en el perfil.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('MÁS TARDE')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('IR A CONFIGURAR')),
          ],
        ),
      );
      if (irAConfig == true) {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const TallerConfigScreen()));
        _cargarDatos();
        return;
      }
    }

    final exito = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const CrearCotizacionScreen()));
    if (exito == true) _cargarDatos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        title: const Text('Historial de Cotizaciones', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarDatos),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevaCotizacion,
        backgroundColor: Colors.blue.shade700,
        icon: const Icon(Icons.add_chart_rounded, color: Colors.white),
        label: const Text('NUEVA COTIZACIÓN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cotizaciones.isEmpty
              ? _buildEstadoVacio()
              : _buildListaCotizaciones(),
    );
  }

  Widget _buildEstadoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 100, color: Colors.blue.shade100),
          const SizedBox(height: 16),
          Text('No hay cotizaciones aún', style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Crea cálculos profesionales para tus clientes', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildListaCotizaciones() {
    final fmt = DateFormat('dd/MM/yyyy');
    final numFmt = NumberFormat('S/ #,##0.00', 'es_PE');

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: _cotizaciones.length,
      itemBuilder: (context, index) {
        final cot = _cotizaciones[index];
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade50,
              child: Icon(Icons.description, color: Colors.blue.shade700),
            ),
            title: Text(cot.numeroCotizacion, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${cot.nombreCliente} - ${fmt.format(cot.fecha)}'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Cotizado:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(numFmt.format(cot.totalGeneral), style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildAccionesFila(cot),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccionesFila(Cotizacion cot) {
    return Wrap(
      spacing: 10,
      children: [
        IconButton(
          icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
          onPressed: () => CotizacionService.generarYCompartirPdf(cot),
          tooltip: 'Compartir PDF',
        ),
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.orange),
          onPressed: () async {
            final exito = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => CrearCotizacionScreen(cotizacionExistente: cot)));
            if (exito == true) _cargarDatos();
          },
          tooltip: 'Editar',
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () => _confirmarEliminar(cot),
          tooltip: 'Eliminar',
        ),
      ],
    );
  }

  void _confirmarEliminar(Cotizacion cot) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Registro'),
        content: Text('¿Seguro que deseas eliminar la cotización ${cot.numeroCotizacion}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await CotizacionService.eliminarCotizacion(cot.id);
              _cargarDatos();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }
}
// FIN ARCHIVO COTIZACIONES SCREEN
