import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_config.dart';

// Servicio para obtener refranes desde Firestore en la app Rio
class RefranesFirebaseService {
  static final CollectionReference _refranesCollection =
      FirebaseConfig.obtenerColeccion('refranes');

  // Obtiene todos los refranes
  static Future<List<Map<String, dynamic>>> obtenerRefranes() async {
    try {
      QuerySnapshot querySnapshot = await _refranesCollection.get();
      return querySnapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('Error al obtener refranes desde Firebase: $e');
      return [];
    }
  }
} 