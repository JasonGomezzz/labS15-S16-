import 'package:flutter_test/flutter_test.dart';
import 'package:publicaciones_crud/utils/formato.dart';

void main() {
  group('Formato.resumen', () {
    test('no recorta si el texto ya es corto', () {
      expect(Formato.resumen('Hola mundo'), 'Hola mundo');
    });

    test('recorta y agrega elipsis si el texto es largo', () {
      final resumen = Formato.resumen('a' * 100, maxCaracteres: 10);
      expect(resumen, 'a' * 10 + '…');
    });
  });

  group('Formato.autor', () {
    test('formatea el id del usuario', () {
      expect(Formato.autor(3), 'Autor #3');
    });
  });
}
