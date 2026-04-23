// CLASE 2: Verificador de Actualizaciones
class UpdateChecker {
  // Constantes de configuración
  static const Duration CHECK_INTERVAL = Duration(days: 1);
  
  // Variables de control
  bool _isOnline = false;
  DateTime _lastCheck = DateTime.fromMillisecondsSinceEpoch(0);
  
  // Constructor privado
  UpdateChecker._();
  static final UpdateChecker _instance = UpdateChecker._();
  
  // Getter público
  static UpdateChecker get instance => _instance;
}