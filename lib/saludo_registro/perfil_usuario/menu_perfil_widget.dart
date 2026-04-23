// INICIO ARCHIVO MENU PERFIL WIDGET
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'perfil_usuario_model.dart';
import 'perfil_usuario_service.dart';
import 'perfil_usuario_screen.dart';
import 'taller_config_screen.dart';
import 'cotizaciones_screen.dart';
import 'configuracion_screen.dart';
import '../../mis_productos/mis_productos_screen.dart';
import '../../kardex/kardex_screen.dart';
import '../../usuario_rio/usuario_servicio.dart';

/// Widget que muestra un menú desplegable con las opciones del perfil de Rio
class MenuPerfilWidget extends StatefulWidget {
  const MenuPerfilWidget({super.key});

  @override
  State<MenuPerfilWidget> createState() => _MenuPerfilWidgetState();
}

class _MenuPerfilWidgetState extends State<MenuPerfilWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  
  PerfilUsuario? _perfilUsuario;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    
    _cargarDatos();
    _animationController.forward();
    // Refrescar el rol del usuario al abrir el menu, asi si el super
    // admin acaba de subir a este tecnico a distribuidor, el menu
    // muestra "Mis Productos" y "Kardex" sin necesidad de reinstalar.
    // ignore: unawaited_futures
    UsuarioServicio.instancia.refrescarPerfil();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Carga la información del perfil desde el servicio de Rio
  Future<void> _cargarDatos() async {
    final perfil = await PerfilUsuarioService.obtenerPerfil();
    if (mounted) {
      setState(() {
        _perfilUsuario = perfil;
        _isLoading = false;
      });
    }
  }

  /// Gestiona la navegación según la opción seleccionada
  void _alSeleccionar(OpcionPerfil opcion) async {
    Widget? destino;
    
    switch (opcion) {
      case OpcionPerfil.perfil:
        destino = const PerfilUsuarioScreen();
        break;
      case OpcionPerfil.taller:
        destino = const TallerConfigScreen();
        break;
      case OpcionPerfil.misProductos:
        destino = const MisProductosScreen();
        break;
      case OpcionPerfil.kardex:
        destino = const KardexScreen();
        break;
      case OpcionPerfil.cotizaciones:
        destino = const CotizacionesScreen();
        break;
      case OpcionPerfil.configuracion:
        destino = const ConfiguracionScreen();
        break;
      case OpcionPerfil.sitioWeb:
        _lanzarWeb();
        return;
      default:
        break;
    }

    if (destino != null) {
      Navigator.pop(context); // Cerrar el menú
      await Navigator.push(context, MaterialPageRoute(builder: (_) => destino!));
      _cargarDatos(); // Recargar datos al volver
    }
  }

  /// Abre la página oficial de Rio Importaciones
  Future<void> _lanzarWeb() async {
    // INICIO: rebrand Rio Importaciones
    final Uri url = Uri.parse('https://www.riodecoration.com');
    // FIN: rebrand Rio Importaciones
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('No se pudo abrir la web');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Fondo oscuro para cerrar al tocar fuera
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(color: Colors.black45),
          ),
          
          // Contenedor del Menú con animación
          Positioned(
            top: MediaQuery.of(context).padding.top + 60,
            right: 16,
            left: 16,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: _buildCuerpoMenu(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCuerpoMenu() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCabecera(),
          const Divider(height: 1),
          _buildListaOpciones(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildCabecera() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.blue.shade50,
            backgroundImage: (_perfilUsuario?.fotoPerfil != null && File(_perfilUsuario!.fotoPerfil!).existsSync())
                ? FileImage(File(_perfilUsuario!.fotoPerfil!))
                : null,
            child: (_perfilUsuario?.fotoPerfil == null)
                ? Icon(Icons.person, color: Colors.blue.shade700, size: 30)
                : null,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLoading ? 'Cargando...' : (_perfilUsuario?.nombreCompleto ?? 'Usuario Rio'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  _perfilUsuario?.tipoProfesional ?? 'Especialista',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 5),
                // Barra de progreso de completitud del perfil
                if (!_isLoading) _buildProgresoPerfil(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgresoPerfil() {
    double progreso = _perfilUsuario?.porcentajeCompletitud ?? 0.0;
    return Column(
      children: [
        LinearProgressIndicator(
          value: progreso,
          backgroundColor: Colors.grey.shade200,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
          minHeight: 4,
        ),
        const SizedBox(height: 2),
        Text('${(progreso * 100).toInt()}% Perfil Completado', style: const TextStyle(fontSize: 9, color: Colors.blue)),
      ],
    );
  }

  Widget _buildListaOpciones() {
    return ListenableBuilder(
      listenable: UsuarioServicio.instancia,
      builder: (ctx, _) {
        final puedeEditar = UsuarioServicio.instancia.puedeEditar;
        final opciones = OpcionesMenuPerfil.opciones.where((o) {
          if (o.tipo == OpcionPerfil.misProductos ||
              o.tipo == OpcionPerfil.kardex) {
            return puedeEditar;
          }
          return true;
        }).toList();
        return ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: opciones.length,
            itemBuilder: (context, index) {
              final opt = opciones[index];
              // Tinte verde para opciones de tienda, azul para el resto
              final color = (opt.tipo == OpcionPerfil.misProductos ||
                      opt.tipo == OpcionPerfil.kardex)
                  ? Colors.green.shade700
                  : Colors.blue.shade700;
              return ListTile(
                leading: Icon(opt.icono, color: color, size: 22),
                title: Text(opt.titulo,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text(opt.subtitulo,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                onTap: () => _alSeleccionar(opt.tipo),
                trailing:
                    Icon(Icons.chevron_right_rounded, size: 20, color: color),
                dense: true,
              );
            },
          ),
        );
      },
    );
  }
}
// FIN ARCHIVO MENU PERFIL WIDGET
