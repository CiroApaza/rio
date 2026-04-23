import 'package:flutter/material.dart';
import 'dart:async';
import '../../data/refranes_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RefranWidget extends StatefulWidget {
  const RefranWidget({super.key});

  @override
  State<RefranWidget> createState() => _RefranWidgetState();
}

class _RefranWidgetState extends State<RefranWidget> {
  Map<String, String> _refranActual = {
    'tema': 'Sabiduría',
    'mensaje': 'El que persevera, alcanza',
    'significado': 'La constancia lleva al éxito'
  };
  bool _isLoading = true;
  String? _primerNombre;

  String _getSaludo(int hour) {
    if (hour >= 12 && hour < 18) {
      return 'Buenas tardes';
    } else if (hour >= 18 || hour < 6) {
      return 'Buenas noches';
    }
    return 'Buenos días';
  }

  @override
  void initState() {
    super.initState();
    _cargarRefran();
    _cargarNombreUsuario();
  }

  Future<void> _cargarRefran() async {
    try {
      await RefranesData.cargarRefranes();
      if (mounted) {
        setState(() {
          _refranActual = RefranesData.getRefranAleatorio();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _cargarNombreUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final nombreCompleto = prefs.getString('nombre_usuario') ?? '';
    String primerNombre = '';
    if (nombreCompleto.isNotEmpty) {
      primerNombre = nombreCompleto.trim().split(' ').first;
      if (primerNombre.isNotEmpty) {
        primerNombre = primerNombre[0].toUpperCase() + primerNombre.substring(1).toLowerCase();
      }
    }
    setState(() {
      _primerNombre = primerNombre;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final String saludo = _getSaludo(hour);
    
    // Detectar tamaño de pantalla para adaptación
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 400;
    final isLargeScreen = screenSize.width > 600;
    
    // Tamaños de fuente adaptativos
    final fontSizeSaludo = isSmallScreen ? 16.0 : isLargeScreen ? 24.0 : 20.0;
    final fontSizeTema = isSmallScreen ? 14.0 : isLargeScreen ? 20.0 : 18.0;
    final fontSizeMensaje = isSmallScreen ? 22.0 : isLargeScreen ? 36.0 : 29.0;
    final fontSizeSignificado = isSmallScreen ? 12.0 : isLargeScreen ? 18.0 : 16.0;
    final fontSizeBoton = isSmallScreen ? 14.0 : isLargeScreen ? 20.0 : 18.0;
    
    // Padding adaptativo
    final paddingDialog = isSmallScreen ? 16.0 : isLargeScreen ? 32.0 : 24.0;
    final paddingInset = isSmallScreen ? 16.0 : 20.0;
    
    // Altura del diálogo adaptativa
    final dialogHeight = isSmallScreen 
        ? screenSize.height * 0.45 
        : isLargeScreen 
            ? screenSize.height * 0.35 
            : screenSize.height * 0.40;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isSmallScreen ? 20 : 30),
      ),
      insetPadding: EdgeInsets.only(
        top: screenSize.height * (isSmallScreen ? 0.20 : 0.25),
        left: paddingInset,
        right: paddingInset,
        bottom: paddingInset,
      ),
      child: Container(
        padding: EdgeInsets.all(paddingDialog),
        height: dialogHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    _primerNombre != null && _primerNombre!.isNotEmpty
                        ? '$saludo, $_primerNombre'
                        : saludo,
                    style: TextStyle(
                      color: const Color(0xFF909090),
                      fontSize: fontSizeSaludo,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    _refranActual['tema'] ?? '',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: const Color(0xFF909090),
                      fontSize: fontSizeTema,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.blue)
                  : Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 8.0 : 16.0,
                        vertical: isSmallScreen ? 12.0 : 20.0,
                      ),
                      child: Text(
                        _refranActual['mensaje'] ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSizeMensaje,
                          fontFamily: 'Times New Roman',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                          color: const Color(0xFF404040),
                          height: isSmallScreen ? 1.2 : 1.3,
                        ),
                      ),
                    ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    _refranActual['significado'] ?? '',
                    style: TextStyle(
                      color: const Color(0xFF909090),
                      fontSize: fontSizeSignificado,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                SizedBox(width: isSmallScreen ? 8.0 : 16.0),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 12.0 : 16.0,
                      vertical: isSmallScreen ? 8.0 : 12.0,
                    ),
                  ),
                  child: Text(
                    'Continuar',
                    style: TextStyle(
                      color: const Color(0xFF909090),
                      fontSize: fontSizeBoton,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}