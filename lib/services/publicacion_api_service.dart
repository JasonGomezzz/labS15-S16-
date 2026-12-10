import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/publicacion.dart';

/// Excepción lanzada cuando la API responde con un código de error.
class ApiException implements Exception {
  final String mensaje;
  const ApiException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Consume la API REST pública de pruebas JSONPlaceholder
/// (https://jsonplaceholder.typicode.com/posts) para el CRUD de
/// publicaciones.
///
/// Es una "fake REST API": responde con los códigos de éxito correctos
/// (200, 201) para POST, PUT y DELETE, pero **no guarda nada de verdad** en
/// su servidor (por ejemplo, siempre asigna el id 101 a una publicación
/// nueva, sin importar cuántas existan ya). Por eso este servicio solo se
/// encarga de hablar con la API; quien lo use (la pantalla de lista) es
/// quien mantiene la lista visible en memoria y la actualiza cuando la API
/// confirma el código de estado esperado. Esta limitación se documenta en
/// el README, en "Decisiones y desviaciones".
class PublicacionApiService {
  PublicacionApiService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _baseUrl =
      Uri.parse('https://jsonplaceholder.typicode.com/posts');

  /// GET /posts — lista todas las publicaciones.
  Future<List<Publicacion>> listar() async {
    final respuesta = await _client.get(_baseUrl);

    if (respuesta.statusCode != 200) {
      throw ApiException(
          'No se pudo obtener la lista de publicaciones (${respuesta.statusCode})');
    }

    final datos = json.decode(respuesta.body) as List<dynamic>;
    return datos
        .map((item) => Publicacion.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST /posts — crea una publicación nueva.
  ///
  /// La API ignora el `id` enviado y siempre responde con el id `101`.
  Future<Publicacion> crear(Publicacion borrador) async {
    final respuesta = await _client.post(
      _baseUrl,
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode(borrador.toCreateJson()),
    );

    if (respuesta.statusCode != 201) {
      throw ApiException(
          'No se pudo crear la publicación (${respuesta.statusCode})');
    }

    final datos = json.decode(respuesta.body) as Map<String, dynamic>;
    return Publicacion.fromJson(datos);
  }

  /// PUT /posts/{id} — reemplaza una publicación existente.
  Future<Publicacion> actualizar(Publicacion publicacion) async {
    final url = Uri.parse('$_baseUrl/${publicacion.id}');
    final respuesta = await _client.put(
      url,
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode(publicacion.toJson()),
    );

    if (respuesta.statusCode != 200) {
      throw ApiException(
          'No se pudo actualizar la publicación (${respuesta.statusCode})');
    }

    final datos = json.decode(respuesta.body) as Map<String, dynamic>;
    // Algunas respuestas de prueba no devuelven el id; se conserva el local.
    return Publicacion.fromJson({...datos, 'id': datos['id'] ?? publicacion.id});
  }

  /// DELETE /posts/{id} — elimina una publicación.
  Future<void> eliminar(int id) async {
    final url = Uri.parse('$_baseUrl/$id');
    final respuesta = await _client.delete(url);

    if (respuesta.statusCode != 200) {
      throw ApiException(
          'No se pudo eliminar la publicación (${respuesta.statusCode})');
    }
  }

  void dispose() => _client.close();
}
