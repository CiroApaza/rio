import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../firebase_datos/index.dart';

// INICIO: ampliación registro Rio (ciudad + región + intención de rol)
// Imports extra para el backend Rio y el gate de nivel.
import 'package:rio_baldosas/backend_rio/backend_rio_servicio.dart';
import 'package:rio_baldosas/admin_gate/nivel_usuario_servicio.dart';
// FIN: ampliación registro Rio (ciudad + región + intención de rol)

// Pantalla de registro inicial para la app Rio
class RegistroInicial extends StatefulWidget {
  const RegistroInicial({super.key});

  @override
  State<RegistroInicial> createState() => _RegistroInicialState();
}

class _RegistroInicialState extends State<RegistroInicial> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _celularController = TextEditingController();
  int? _selectedTipoProfesional;
  bool _isLoading = false;
  String _selectedCountryCode = '+51'; // Perú por defecto
  String _selectedCountryFlag = '🇵🇪';

  // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
  final _ciudadController = TextEditingController();
  final _regionController = TextEditingController(text: 'Cusco');
  /// Intención declarada por el usuario. Siempre empieza en técnico;
  /// la opción "distribuidor" es puramente informativa — el admin la
  /// habilitará más tarde desde el panel web.
  NivelUsuario _intencionRol = NivelUsuario.tecnico;
  // FIN: ampliación registro Rio (ciudad + región + intención de rol)

  final List<Map<String, dynamic>> tiposProfesionales = [
    {'icon': Icons.store, 'label': 'Distribuidor', 'desc': 'Vendedor de materiales'},
    {'icon': Icons.engineering, 'label': 'Profesional', 'desc': 'Ingeniero o Arquitecto'},
    {'icon': Icons.view_column, 'label': 'Especialista', 'desc': 'Técnico especializado'},
    {'icon': Icons.person, 'label': 'Técnico', 'desc': 'Instalador profesional'},
  ];

  // Lista de países con códigos de teléfono
  final List<Map<String, String>> countries = [
    {'name': 'México', 'code': '+52', 'flag': '🇲🇽'},
    {'name': 'Estados Unidos', 'code': '+1', 'flag': '🇺🇸'},
    {'name': 'España', 'code': '+34', 'flag': '🇪🇸'},
    {'name': 'Colombia', 'code': '+57', 'flag': '🇨🇴'},
    {'name': 'Argentina', 'code': '+54', 'flag': '🇦🇷'},
    {'name': 'Chile', 'code': '+56', 'flag': '🇨🇱'},
    {'name': 'Perú', 'code': '+51', 'flag': '🇵🇪'},
    {'name': 'Venezuela', 'code': '+58', 'flag': '🇻🇪'},
    {'name': 'Ecuador', 'code': '+593', 'flag': '🇪🇨'},
    {'name': 'Bolivia', 'code': '+591', 'flag': '🇧🇴'},
    {'name': 'Uruguay', 'code': '+598', 'flag': '🇺🇾'},
    {'name': 'Paraguay', 'code': '+595', 'flag': '🇵🇾'},
    {'name': 'Brasil', 'code': '+55', 'flag': '🇧🇷'},
    {'name': 'Guatemala', 'code': '+502', 'flag': '🇬🇹'},
    {'name': 'Honduras', 'code': '+504', 'flag': '🇭🇳'},
    {'name': 'El Salvador', 'code': '+503', 'flag': '🇸🇻'},
    {'name': 'Nicaragua', 'code': '+505', 'flag': '🇳🇮'},
    {'name': 'Costa Rica', 'code': '+506', 'flag': '🇨🇷'},
    {'name': 'Panamá', 'code': '+507', 'flag': '🇵🇦'},
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _celularController.dispose();
    // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
    _ciudadController.dispose();
    _regionController.dispose();
    // FIN: ampliación registro Rio (ciudad + región + intención de rol)
    super.dispose();
  }

  Future<void> _guardarDatos() async {
    if (!_formKey.currentState!.validate() || _selectedTipoProfesional == null) return;
    setState(() { _isLoading = true; });
    final nombre = _nombreController.text.trim();
    final celular = _celularController.text.trim();
    final telefonoCompleto = '$_selectedCountryCode$celular';
    final tipoProfesional = tiposProfesionales[_selectedTipoProfesional!]['label'];

    // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
    final ciudad = _ciudadController.text.trim();
    final region = _regionController.text.trim();
    final String intencionRolStr =
        _intencionRol == NivelUsuario.distribuidor ? 'distribuidor' : 'tecnico';
    // FIN: ampliación registro Rio (ciudad + región + intención de rol)

    // Guardar localmente
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('registro_completado', true);
    await prefs.setString('nombre_usuario', nombre);
    await prefs.setString('celular_usuario', telefonoCompleto);
    await prefs.setString('tipo_profesional', tipoProfesional);
    // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
    await prefs.setString('ciudad_usuario', ciudad);
    await prefs.setString('region_usuario', region);
    await prefs.setString('intencion_rol_usuario', intencionRolStr);
    // FIN: ampliación registro Rio (ciudad + región + intención de rol)

    // Intentar registrar en Firebase, pero si falla, permitir avanzar
    try {
      await FirebaseIngresosService.registrarIngreso().timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw Exception('Tiempo de espera agotado'),
      );
      await prefs.setBool('registro_ok', true);
    } catch (e) {
      // Si falla, marcar para reintentar luego
      await prefs.setBool('registro_firebase_ok', false);
    }

    // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
    // Registrar también en el backend PHP de Rio. Siempre se marca como
    // técnico a nivel del gate; la intención de "distribuidor" viaja como
    // metadato para que el admin pueda aprobar el cambio luego.
    try {
      await BackendRioServicio.instancia.registrarTecnico(
        celular: telefonoCompleto,
        nombre: nombre,
        ciudad: ciudad,
        region: region,
        dispositivoInfo: <String, String>{
          'tipo_profesional': tipoProfesional,
          'intencion_rol': intencionRolStr,
        },
      );
    } catch (e) {
      // Silencioso: la falla del backend Rio NO bloquea el onboarding.
      // El otro agente define el reintento en el panel de perfil.
    }

    // El gate SIEMPRE arranca en técnico, sin importar la intención.
    try {
      await NivelUsuarioServicio.instancia.establecerNivel(NivelUsuario.tecnico);
    } catch (_) {
      // Silencioso: si el servicio aún no está montado no rompemos el flujo.
    }
    // FIN: ampliación registro Rio (ciudad + región + intención de rol)

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/bienvenida_diaria');
  }

  void _showCountryPicker() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Selecciona tu país'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: countries.length,
              itemBuilder: (context, index) {
                final country = countries[index];
                return ListTile(
                  leading: Text(country['flag']!, style: const TextStyle(fontSize: 24)),
                  title: Text(country['name']!),
                  subtitle: Text(country['code']!),
                  onTap: () {
                    setState(() {
                      _selectedCountryCode = country['code']!;
                      _selectedCountryFlag = country['flag']!;
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start, // Alinear arriba
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        // Logo de la app (ahora más grande)
                        Image.asset(
                          'assets/logo.png',
                          width: 250,
                          height: 250,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Acabados y Construcción',
                          style: TextStyle(fontSize: 18, color: Colors.blueGrey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '¡Bienvenido! Regístrate para comenzar a transformar tus espacios.',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _nombreController,
                          decoration: InputDecoration(
                            labelText: 'Nombre completo',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          style: const TextStyle(fontSize: 16),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor ingresa tu nombre';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // Campo de teléfono con selector de país
                        Row(
                          children: [
                            // Botón selector de país
                            Container(
                              height: 56,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _showCountryPicker,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(_selectedCountryFlag, style: const TextStyle(fontSize: 20)),
                                        const SizedBox(width: 8),
                                        Text(_selectedCountryCode, style: const TextStyle(fontSize: 16)),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.arrow_drop_down, color: Colors.grey),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Campo de número de teléfono
                            Expanded(
                              child: TextFormField(
                                controller: _celularController,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: 'Número de celular',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  hintText: 'Ej: 961984751',
                                ),
                                style: const TextStyle(fontSize: 16),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Por favor ingresa tu número';
                                  }
                                  if (value.trim().length < 7) {
                                    return 'El número debe tener al menos 7 dígitos';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
                        // Campo Ciudad (obligatorio)
                        TextFormField(
                          controller: _ciudadController,
                          decoration: InputDecoration(
                            labelText: 'Ciudad',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Por favor ingresa tu ciudad';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // Campo Región / Departamento (obligatorio, default Cusco)
                        TextFormField(
                          controller: _regionController,
                          decoration: InputDecoration(
                            labelText: 'Región / Departamento',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Por favor ingresa tu región';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        // FIN: ampliación registro Rio (ciudad + región + intención de rol)

                        Text('¿Qué tipo de profesional eres?', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        // Selector deslizable de tipo profesional (solo icono y label)
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonFormField<int>(
                            value: _selectedTipoProfesional,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            hint: const Text('Selecciona tu tipo de profesional'),
                            items: tiposProfesionales.asMap().entries.map((entry) {
                              final index = entry.key;
                              final tipo = entry.value;
                              return DropdownMenuItem<int>(
                                value: index,
                                child: Row(
                                  children: [
                                    Icon(tipo['icon'], color: Colors.blue.shade700, size: 20),
                                    const SizedBox(width: 12),
                                    Text(
                                      tipo['label'],
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedTipoProfesional = value;
                              });
                            },
                          ),
                        ),

                        // INICIO: ampliación registro Rio (ciudad + región + intención de rol)
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '¿Eres distribuidor o técnico?',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Esta opción es informativa. Empezarás como técnico; '
                                'si eres distribuidor, el administrador te habilitará '
                                'las funciones de cotización después.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                              RadioListTile<NivelUsuario>(
                                value: NivelUsuario.tecnico,
                                groupValue: _intencionRol,
                                dense: true,
                                title: const Text('Técnico (por defecto)'),
                                subtitle: const Text(
                                  'Uso las calculadoras para mi trabajo',
                                ),
                                onChanged: (v) {
                                  if (v == null) return;
                                  setState(() => _intencionRol = v);
                                },
                              ),
                              RadioListTile<NivelUsuario>(
                                value: NivelUsuario.distribuidor,
                                groupValue: _intencionRol,
                                dense: true,
                                title: const Text('Distribuidor'),
                                subtitle: const Text(
                                  'Vendo materiales y necesito cotizar a clientes',
                                ),
                                onChanged: (v) {
                                  if (v == null) return;
                                  setState(() => _intencionRol = v);
                                },
                              ),
                            ],
                          ),
                        ),
                        // FIN: ampliación registro Rio (ciudad + región + intención de rol)

                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: (_nombreController.text.trim().isNotEmpty && _celularController.text.trim().isNotEmpty && _selectedTipoProfesional != null && !_isLoading)
                                ? _guardarDatos
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (_nombreController.text.trim().isNotEmpty && _celularController.text.trim().isNotEmpty && _selectedTipoProfesional != null && !_isLoading)
                                  ? Colors.blue[700]
                                  : Colors.grey.shade400,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Continuar', style: TextStyle(fontSize: 18, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
