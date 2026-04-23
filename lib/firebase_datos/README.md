# Firebase Datos - Rio

Este directorio contiene los servicios de integración con Firebase para la app Rio.

## Servicios incluidos
- **firebase_config.dart**: Configuración e inicialización de Firebase.
- **firebase_ingresos.dart**: Registro de ingresos/estadísticas de uso.
- **refranes_firebase.dart**: Servicio para obtener refranes desde Firestore (si se usan).
- **index.dart**: Archivo índice para importar servicios fácilmente.

## Uso básico

### 1. Inicializar Firebase
```dart
import 'firebase_datos/index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.inicializarFirebase();
  runApp(MyApp());
}
```

### 2. Registrar ingreso de usuario
```dart
await FirebaseIngresosService.registrarIngreso();
```

### 3. Obtener refranes (si se usan)
```dart
List<Map<String, dynamic>> refranes = await RefranesFirebaseService.obtenerRefranes();
```

---

Solo se incluyen los servicios necesarios para la app Rio. El código es minimalista y fácil de mantener. 