/// Reglas de validación del formulario de publicaciones.
///
/// Se aplican en la interfaz (aquí) antes de llamar a la API, porque
/// JSONPlaceholder acepta cualquier texto sin validar nada: si no se
/// revisa en el cliente, entraría cualquier dato basura.
class Validadores {
  Validadores._();

  /// 3 a 120 caracteres, con al menos 2 letras distintas (rechaza "xxx",
  /// "aaaa" o cadenas de un solo carácter repetido).
  static String? validarTitulo(String? valor) {
    final texto = (valor ?? '').trim();

    if (texto.isEmpty) {
      return 'Ingresa un título';
    }
    if (texto.length < 3) {
      return 'El título debe tener al menos 3 caracteres';
    }
    if (texto.length > 120) {
      return 'El título no puede superar 120 caracteres';
    }
    if (_esCaracterRepetido(texto)) {
      return 'Escribe un título real, no caracteres repetidos';
    }
    return null;
  }

  /// 10 a 500 caracteres.
  static String? validarCuerpo(String? valor) {
    final texto = (valor ?? '').trim();

    if (texto.isEmpty) {
      return 'Ingresa el contenido de la publicación';
    }
    if (texto.length < 10) {
      return 'El contenido debe tener al menos 10 caracteres';
    }
    if (texto.length > 500) {
      return 'El contenido no puede superar 500 caracteres';
    }
    return null;
  }

  /// true si el texto, sin espacios, usa un único carácter repetido
  /// (p. ej. "xxx", "aaaaaa") o no tiene ninguna letra.
  static bool _esCaracterRepetido(String texto) {
    final sinEspacios = texto.replaceAll(RegExp(r'\s+'), '');
    if (sinEspacios.isEmpty) return true;

    final distintos = sinEspacios.toLowerCase().split('').toSet();
    if (distintos.length == 1) return true;

    final tieneLetra = RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ]').hasMatch(texto);
    return !tieneLetra;
  }
}
