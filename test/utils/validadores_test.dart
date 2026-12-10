import 'package:flutter_test/flutter_test.dart';
import 'package:publicaciones_crud/utils/validadores.dart';

void main() {
  group('Validadores.validarTitulo', () {
    test('rechaza vacío', () {
      expect(Validadores.validarTitulo(''), isNotNull);
      expect(Validadores.validarTitulo(null), isNotNull);
    });

    test('rechaza menos de 3 caracteres', () {
      expect(Validadores.validarTitulo('Ab'), isNotNull);
    });

    test('rechaza más de 120 caracteres', () {
      expect(Validadores.validarTitulo('a' * 121), isNotNull);
    });

    test('rechaza caracteres repetidos tipo "xxx"', () {
      expect(Validadores.validarTitulo('xxx'), isNotNull);
      expect(Validadores.validarTitulo('aaaaaa'), isNotNull);
    });

    test('rechaza solo espacios', () {
      expect(Validadores.validarTitulo('    '), isNotNull);
    });

    test('acepta un título real', () {
      expect(Validadores.validarTitulo('Receta de la semana'), isNull);
    });
  });

  group('Validadores.validarCuerpo', () {
    test('rechaza vacío', () {
      expect(Validadores.validarCuerpo(''), isNotNull);
    });

    test('rechaza menos de 10 caracteres', () {
      expect(Validadores.validarCuerpo('Muy corto'), isNotNull);
    });

    test('rechaza más de 500 caracteres', () {
      expect(Validadores.validarCuerpo('a' * 501), isNotNull);
    });

    test('acepta un contenido válido', () {
      expect(
        Validadores.validarCuerpo(
            'Un platillo sencillo con ingredientes de temporada.'),
        isNull,
      );
    });
  });
}
