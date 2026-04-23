// INICIO: archivo main.dart
// Punto de entrada de la app Rio. Se eliminó la "PantallaRefranes"
// separada (cargaba, luego recargaba otra vez al continuar: mala UX).
// Ahora el refrán es un modal showDialog que aparece encima del home,
// disparado desde HomeScreen.initState. Así:
//   - 1 sola carga visible al abrir la app
//   - si el usuario no quiere leerlo, cierra el modal y listo
//   - comportamiento idéntico al estilo original que pidió Ciro

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'screens/home_screen.dart';
import 'activacion/activation_screen.dart';
import 'activacion/activation_service.dart';
import 'saludo_registro/bienvenida_screen.dart';
import 'saludo_registro/registro_inicial.dart';
import 'saludo_registro/bienvenida_diaria.dart';
import 'firebase_datos/index.dart';
import 'saludo_registro/perfil_usuario/perfil_usuario_screen.dart';
import 'saludo_registro/perfil_usuario/cotizaciones_screen.dart';
import 'saludo_registro/perfil_usuario/configuracion_screen.dart';
import 'saludo_registro/perfil_usuario/taller_config_screen.dart';
import 'saludo_registro/usuario_bloqueado_screen.dart';
import 'usuario_rio/usuario_servicio.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // INICIO: cargar perfil del usuario antes de arrancar la UI
  // Cache primero (instantaneo) para que el home dibuje botones segun
  // el ultimo rol conocido. Refresco fresco en paralelo (sin await): si
  // el backend devuelve un rol nuevo (ej. tecnico -> distribuidor), el
  // ChangeNotifier hace que los widgets que escuchan se redibujen solos.
  await UsuarioServicio.instancia.cargarDesdeCache();
  // ignore: unawaited_futures
  UsuarioServicio.instancia.refrescarPerfil();
  // FIN: cargar perfil del usuario antes de arrancar la UI
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

// INICIO: _MyAppState (refresca el perfil cuando la app vuelve del background)
// Si el super admin bloquea al usuario desde el panel mientras la app esta
// abierta, no nos enteramos hasta que la app llame de nuevo a usuario_info.
// Para que el bloqueo se sienta "instantaneo" disparamos refrescarPerfil()
// cada vez que la app vuelve al frente (resume).
class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // ignore: unawaited_futures
      UsuarioServicio.instancia.refrescarPerfil();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rio Baldosas y Panel PVC',
      theme: ThemeData(primarySwatch: Colors.blue),
      // INICIO: gate de bloqueo a nivel app (envuelve TODA ruta)
      // Lo ponemos en `builder:` y NO en `home:` porque cuando la app
      // navega a HomeScreen via pushReplacement el `home:` desaparece del
      // arbol y dejaria de proteger. `builder:` envuelve cada ruta que
      // muestra el Navigator, asi que el gate sigue activo siempre.
      // Cuando refrescarPerfil() trae activo=false, notifyListeners()
      // dispara este builder y aparece UsuarioBloqueadoScreen sobre lo
      // que sea que el usuario tenga abierto, sin tocar el stack.
      builder: (context, child) {
        return ListenableBuilder(
          listenable: UsuarioServicio.instancia,
          builder: (ctx, _) {
            if (UsuarioServicio.instancia.bloqueado) {
              return const UsuarioBloqueadoScreen();
            }
            return child ?? const SizedBox.shrink();
          },
        );
      },
      home: const _DecisorFlujo(),
      // FIN: gate de bloqueo
      routes: {
        '/home': (context) => const HomeScreen(),
        '/registro': (context) => const RegistroInicial(),
        '/bienvenida_diaria': (context) => const BienvenidaDiaria(),
        '/perfil': (context) => const PerfilUsuarioScreen(),
        '/cotizaciones': (context) => const CotizacionesScreen(),
        '/configuracion': (context) => const ConfiguracionScreen(),
        '/taller_config': (context) => const TallerConfigScreen(),
      },
    );
  }
}

// INICIO: _DecisorFlujo (decide qué pantalla mostrar al arranque)
/// Encapsula la lógica de decisión inicial:
///   1. Si nunca se vio la bienvenida → BienvenidaScreen
///   2. Si el registro nunca se completó → RegistroInicial
///   3. Si no se puede usar (activación agotada) → ActivationScreen
///   4. Si todo ok → BienvenidaDiaria (que luego lleva al Home)
///
/// El refrán ya NO está acá: ahora se muestra como modal dentro del
/// HomeScreen, sin pantalla intermedia ni doble carga.
class _DecisorFlujo extends StatelessWidget {
  const _DecisorFlujo();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: SharedPreferences.getInstance().then((prefs) async {
        // INICIO: reintento silencioso de registro en Firebase
        bool registroCompletado =
            prefs.getBool('registro_completado') ?? false;
        bool registroFirebaseOk =
            prefs.getBool('registro_firebase_ok') ?? true;
        if (registroCompletado && !registroFirebaseOk) {
          var connectivity = await Connectivity().checkConnectivity();
          if (connectivity != ConnectivityResult.none) {
            try {
              await FirebaseIngresosService.registrarIngreso()
                  .timeout(const Duration(seconds: 8));
              await prefs.setBool('registro_firebase_ok', true);
            } catch (_) {
              // Reintento en el próximo arranque.
            }
          }
        }
        // FIN: reintento silencioso

        // 1. Bienvenida solo la primera vez
        bool bienvenidaVista = prefs.getBool('bienvenida_vista') ?? false;
        if (!bienvenidaVista) return 'bienvenida';
        // 2. Registro si no se completó
        if (!registroCompletado) return 'registro';
        // 3. Chequeo de activación
        final puedeUsar = await ActivationUsageService.checkActivation();
        return puedeUsar ? 'home' : 'activacion';
      }),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          switch (snapshot.data) {
            case 'bienvenida':
              return const BienvenidaScreen();
            case 'registro':
              return const RegistroInicial();
            case 'home':
              return const BienvenidaDiaria();
            case 'activacion':
              return const ActivationScreen();
          }
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
// FIN: _DecisorFlujo
// FIN: archivo main.dart
