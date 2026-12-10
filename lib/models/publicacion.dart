/// Publicación consumida desde la API REST (JSONPlaceholder `/posts`).
///
/// La API es una API de pruebas (fake REST API): acepta `POST`, `PUT` y
/// `DELETE` y responde como si hubiera guardado el cambio, pero no persiste
/// nada en su servidor. Por eso la app mantiene su propia lista en memoria
/// (ver `PublicacionApiService`) y la actualiza de forma optimista cuando la
/// API confirma el código de estado esperado. Esto se documenta en el README.
class Publicacion {
  final int id;
  final int usuarioId;
  final String titulo;
  final String cuerpo;

  const Publicacion({
    required this.id,
    required this.usuarioId,
    required this.titulo,
    required this.cuerpo,
  });

  factory Publicacion.fromJson(Map<String, dynamic> json) {
    return Publicacion(
      id: json['id'] is int
          ? json['id'] as int
          : int.parse(json['id'].toString()),
      usuarioId: json['userId'] is int
          ? json['userId'] as int
          : int.tryParse(json['userId']?.toString() ?? '') ?? 1,
      titulo: (json['title'] ?? '').toString(),
      cuerpo: (json['body'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': usuarioId,
      'title': titulo,
      'body': cuerpo,
    };
  }

  /// Para crear: la API asigna el `id`, así que no se envía.
  Map<String, dynamic> toCreateJson() {
    return {
      'userId': usuarioId,
      'title': titulo,
      'body': cuerpo,
    };
  }

  Publicacion copyWith({
    int? id,
    int? usuarioId,
    String? titulo,
    String? cuerpo,
  }) {
    return Publicacion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      titulo: titulo ?? this.titulo,
      cuerpo: cuerpo ?? this.cuerpo,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Publicacion &&
      other.id == id &&
      other.usuarioId == usuarioId &&
      other.titulo == titulo &&
      other.cuerpo == cuerpo;

  @override
  int get hashCode => Object.hash(id, usuarioId, titulo, cuerpo);
}
