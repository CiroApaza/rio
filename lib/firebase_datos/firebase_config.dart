// Configuración básica de Firebase para la app Rio
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseConfig {
  static FirebaseFirestore? _firestore;
  static FirebaseAuth? _auth;

  // Inicializa Firebase
  static Future<void> inicializarFirebase() async {
    try {
      await Firebase.initializeApp();
      _firestore = FirebaseFirestore.instance;
      _auth = FirebaseAuth.instance;
      print('Firebase inicializado correctamente');
    } catch (e) {
      print('Error al inicializar Firebase: $e');
    }
  }

  // Obtiene la instancia de Firestore
  static FirebaseFirestore get firestore {
    if (_firestore == null) {
      throw Exception('Firebase no ha sido inicializado');
    }
    return _firestore!;
  }

  // Obtiene la instancia de Auth
  static FirebaseAuth get auth {
    if (_auth == null) {
      throw Exception('Firebase Auth no ha sido inicializado');
    }
    return _auth!;
  }

  // Obtiene una colección de Firestore
  static CollectionReference obtenerColeccion(String nombreColeccion) {
    return firestore.collection(nombreColeccion);
  }
} 