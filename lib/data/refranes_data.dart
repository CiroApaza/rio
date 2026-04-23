import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:math';

class RefranesData {
  static List<Map<String, String>> refranes = [];
  static final Random _random = Random();

  static Future<void> cargarRefranes() async {
    if (refranes.isEmpty) {
      final String jsonString = await rootBundle.loadString('assets/refranes.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      refranes = jsonList.map((item) => {
        'tema': (item['tema'] ?? '').toString(),
        'mensaje': (item['refran'] ?? '').toString(),
        'significado': (item['significado'] ?? '').toString()
      }).toList();
    }
  }

  static Map<String, String> getRefranAleatorio() {
    if (refranes.isEmpty) {
      return {
        'tema': '',
        'mensaje': 'Cargando refranes...',
        'significado': 'Por favor, espere un momento'
      };
    }
    return refranes[_random.nextInt(refranes.length)];
  }
}