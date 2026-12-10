/// Utilidades de formato para mostrar publicaciones en pantalla.
class Formato {
  Formato._();

  /// Recorta un texto a [maxCaracteres] y agrega "…" si fue recortado.
  /// Útil para el resumen del cuerpo en la lista.
  static String resumen(String texto, {int maxCaracteres = 90}) {
    final limpio = texto.trim();
    if (limpio.length <= maxCaracteres) return limpio;
    return '${limpio.substring(0, maxCaracteres).trim()}…';
  }

  /// "Autor #3" a partir del userId de la API.
  static String autor(int usuarioId) => 'Autor #$usuarioId';
}
