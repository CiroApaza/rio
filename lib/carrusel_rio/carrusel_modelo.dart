// INICIO: archivo carrusel_modelo.dart
// Modelo de datos de un anuncio del carrusel de Rio Importaciones.

// INICIO: clase AnuncioCarrusel
/// Representa una tarjeta/slide del carrusel mostrado al fondo del Home.
/// Se gestiona desde el panel admin en https://www.riodecoration.com/app/carrusel/.
class AnuncioCarrusel {
  final String id;
  final String titulo;
  final String imagenUrl;
  final String urlDestino;
  final bool activo;

  const AnuncioCarrusel({
    required this.id,
    required this.titulo,
    required this.imagenUrl,
    required this.urlDestino,
    required this.activo,
  });

  // INICIO: fromJson
  /// Construye una instancia a partir del mapa que devuelve el backend PHP.
  factory AnuncioCarrusel.fromJson(Map<String, dynamic> json) {
    return AnuncioCarrusel(
      id: (json['id'] ?? '').toString(),
      titulo: (json['titulo'] ?? '').toString(),
      imagenUrl: (json['imagen_url'] ?? json['imagenUrl'] ?? '').toString(),
      urlDestino:
          (json['url_destino'] ?? json['urlDestino'] ?? '').toString(),
      activo: json['activo'] == true ||
          json['activo']?.toString() == '1' ||
          json['activo']?.toString().toLowerCase() == 'true',
    );
  }
  // FIN: fromJson

  // INICIO: toJson
  /// Serializa a un mapa JSON compatible con el backend Rio.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'titulo': titulo,
        'imagen_url': imagenUrl,
        'url_destino': urlDestino,
        'activo': activo,
      };
  // FIN: toJson
}
// FIN: clase AnuncioCarrusel
// FIN: archivo carrusel_modelo.dart
