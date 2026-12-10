import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:publicaciones_crud/models/publicacion.dart';
import 'package:publicaciones_crud/services/publicacion_api_service.dart';

void main() {
  group('PublicacionApiService.listar', () {
    test('devuelve la lista cuando la API responde 200', () async {
      final cliente = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(),
            'https://jsonplaceholder.typicode.com/posts');
        return http.Response(
          json.encode([
            {'id': 1, 'userId': 1, 'title': 'Uno', 'body': 'Cuerpo uno'},
            {'id': 2, 'userId': 1, 'title': 'Dos', 'body': 'Cuerpo dos'},
          ]),
          200,
        );
      });
      final servicio = PublicacionApiService(client: cliente);

      final publicaciones = await servicio.listar();

      expect(publicaciones, hasLength(2));
      expect(publicaciones.first.titulo, 'Uno');
    });

    test('lanza ApiException cuando la API responde con error', () async {
      final cliente = MockClient((request) async => http.Response('', 500));
      final servicio = PublicacionApiService(client: cliente);

      expect(() => servicio.listar(), throwsA(isA<ApiException>()));
    });
  });

  group('PublicacionApiService.crear', () {
    test('envía POST con el cuerpo esperado y devuelve la publicación creada',
        () async {
      final cliente = MockClient((request) async {
        expect(request.method, 'POST');
        final enviado = json.decode(request.body) as Map<String, dynamic>;
        expect(enviado['title'], 'Mi publicación');
        expect(enviado.containsKey('id'), isFalse);

        return http.Response(
          json.encode({
            'id': 101,
            'userId': enviado['userId'],
            'title': enviado['title'],
            'body': enviado['body'],
          }),
          201,
        );
      });
      final servicio = PublicacionApiService(client: cliente);

      final creada = await servicio.crear(const Publicacion(
        id: 0,
        usuarioId: 1,
        titulo: 'Mi publicación',
        cuerpo: 'Contenido de prueba',
      ));

      expect(creada.id, 101);
      expect(creada.titulo, 'Mi publicación');
    });

    test('lanza ApiException si la API no responde 201', () async {
      final cliente = MockClient((request) async => http.Response('', 400));
      final servicio = PublicacionApiService(client: cliente);

      expect(
        () => servicio.crear(const Publicacion(
            id: 0, usuarioId: 1, titulo: 'X', cuerpo: 'Y')),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('PublicacionApiService.actualizar', () {
    test('envía PUT a /posts/{id}', () async {
      final cliente = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.toString(),
            'https://jsonplaceholder.typicode.com/posts/5');
        return http.Response(request.body, 200);
      });
      final servicio = PublicacionApiService(client: cliente);

      final actualizada = await servicio.actualizar(const Publicacion(
        id: 5,
        usuarioId: 1,
        titulo: 'Editada',
        cuerpo: 'Contenido editado',
      ));

      expect(actualizada.titulo, 'Editada');
      expect(actualizada.id, 5);
    });

    test(
        'no llama a la API si el id es mayor a 100 (creado en esta sesión, '
        'no existe de verdad en el servidor)', () async {
      var llamado = false;
      final cliente = MockClient((request) async {
        llamado = true;
        return http.Response('', 404);
      });
      final servicio = PublicacionApiService(client: cliente);

      final actualizada = await servicio.actualizar(const Publicacion(
        id: 101,
        usuarioId: 1,
        titulo: 'Editada localmente',
        cuerpo: 'Contenido editado',
      ));

      expect(llamado, isFalse);
      expect(actualizada.titulo, 'Editada localmente');
    });
  });

  group('PublicacionApiService.eliminar', () {
    test('envía DELETE a /posts/{id}', () async {
      var llamado = false;
      final cliente = MockClient((request) async {
        llamado = true;
        expect(request.method, 'DELETE');
        expect(request.url.toString(),
            'https://jsonplaceholder.typicode.com/posts/9');
        return http.Response('{}', 200);
      });
      final servicio = PublicacionApiService(client: cliente);

      await servicio.eliminar(9);

      expect(llamado, isTrue);
    });

    test('lanza ApiException si la API no responde 200', () async {
      final cliente = MockClient((request) async => http.Response('', 404));
      final servicio = PublicacionApiService(client: cliente);

      expect(() => servicio.eliminar(42), throwsA(isA<ApiException>()));
    });

    test(
        'no llama a la API si el id es mayor a 100 (creado en esta sesión, '
        'no existe de verdad en el servidor)', () async {
      var llamado = false;
      final cliente = MockClient((request) async {
        llamado = true;
        return http.Response('', 404);
      });
      final servicio = PublicacionApiService(client: cliente);

      await servicio.eliminar(101);

      expect(llamado, isFalse);
    });
  });
}
