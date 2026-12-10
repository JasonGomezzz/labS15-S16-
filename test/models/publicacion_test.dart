import 'package:flutter_test/flutter_test.dart';
import 'package:publicaciones_crud/models/publicacion.dart';

void main() {
  group('Publicacion.fromJson', () {
    test('mapea los campos de la API (userId, title, body)', () {
      final publicacion = Publicacion.fromJson({
        'id': 7,
        'userId': 3,
        'title': 'Receta de la semana',
        'body': 'Un platillo sencillo con ingredientes de temporada.',
      });

      expect(publicacion.id, 7);
      expect(publicacion.usuarioId, 3);
      expect(publicacion.titulo, 'Receta de la semana');
      expect(publicacion.cuerpo,
          'Un platillo sencillo con ingredientes de temporada.');
    });

    test('tolera un id enviado como texto', () {
      final publicacion = Publicacion.fromJson({
        'id': '101',
        'userId': 1,
        'title': 'Título',
        'body': 'Cuerpo',
      });

      expect(publicacion.id, 101);
    });

    test('usa usuarioId 1 por defecto si userId falta', () {
      final publicacion = Publicacion.fromJson({
        'id': 1,
        'title': 'Sin autor',
        'body': 'Cuerpo',
      });

      expect(publicacion.usuarioId, 1);
    });
  });

  group('Publicacion.toCreateJson', () {
    test('no incluye el id porque la API lo asigna', () {
      const publicacion = Publicacion(
        id: 999,
        usuarioId: 1,
        titulo: 'Nueva',
        cuerpo: 'Contenido',
      );

      final json = publicacion.toCreateJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['userId'], 1);
      expect(json['title'], 'Nueva');
      expect(json['body'], 'Contenido');
    });
  });

  group('copyWith / igualdad', () {
    test('copyWith solo cambia los campos indicados', () {
      const original = Publicacion(
        id: 1,
        usuarioId: 1,
        titulo: 'Título original',
        cuerpo: 'Cuerpo original',
      );

      final editada = original.copyWith(titulo: 'Título editado');

      expect(editada.titulo, 'Título editado');
      expect(editada.cuerpo, 'Cuerpo original');
      expect(editada.id, original.id);
    });

    test('dos publicaciones con los mismos datos son iguales', () {
      const a = Publicacion(id: 1, usuarioId: 1, titulo: 'A', cuerpo: 'B');
      const b = Publicacion(id: 1, usuarioId: 1, titulo: 'A', cuerpo: 'B');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
