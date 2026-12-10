# CRUD de publicaciones consumiendo una API REST en Flutter

Aplicación móvil para iOS hecha en Flutter (Dart) que gestiona publicaciones
(título + contenido): listar, buscar, crear, editar y eliminar, todo contra
una **API REST real** (no una base de datos local), usando el paquete `http`.

- **Curso:** Base de Datos – laboratorio "Consumir API en Flutter"
- **Autor:** Jason Gomez (trabajo individual)
- **Repositorio:** https://github.com/JasonGomezzz/labS15-S16-
- **Guía de referencia del enunciado:** tutorial "Consumir API en Flutter" (GET/POST de usuarios contra JSONPlaceholder). Este lab amplía esa guía a un **CRUD completo** (agrega UPDATE y DELETE) sobre un recurso propio (`posts`, publicaciones) en vez de `users`.

## API utilizada

[JSONPlaceholder](https://jsonplaceholder.typicode.com/) — API REST pública y gratuita para pruebas, sin necesidad de API key. Se usa el recurso `/posts`:

| Operación | Método | Endpoint |
|---|---|---|
| Listar | `GET` | `/posts` |
| Crear | `POST` | `/posts` |
| Editar | `PUT` | `/posts/{id}` |
| Eliminar | `DELETE` | `/posts/{id}` |

## Requisitos

| Herramienta | Versión usada |
|---|---|
| Flutter | 3.47.1 (canal stable) |
| Dart | 3.13.1 |
| Xcode + Simulador iOS | iPhone 17 Pro, iOS 26.5 |
| macOS | necesario para compilar iOS |
| Conexión a internet | la app consume la API real, no funciona sin red |

## Instalación y ejecución

```bash
git clone https://github.com/JasonGomezzz/labS15-S16-.git
cd labS15-S16-
flutter pub get
open -a Simulator
flutter run -d "iPhone 17 Pro"
```

Pruebas y análisis estático:

```bash
flutter test
flutter analyze
```

## Funcionalidades

| Operación | Dónde | Detalle |
|---|---|---|
| **Create** | Botón "+" | Formulario con título, contenido y autor (usuario de prueba de la API) |
| **Read** | Pantalla "Publicaciones" | Lista con resumen (n.º de publicaciones mostradas / totales) y buscador por título o contenido |
| **Update** | Tocar una publicación | Mismo formulario precargado con los datos actuales |
| **Delete** | Deslizar a la izquierda o ícono de papelera | Pide confirmación y ofrece "Deshacer" |

### Validaciones

| Campo | Regla |
|---|---|
| Título | 3–120 caracteres; rechaza caracteres repetidos como "xxx" o "aaaa" |
| Contenido | 10–500 caracteres |
| Autor | selector de 10 usuarios de prueba de la API (1 a 10) |

## Estructura del proyecto

```
lib/
├── main.dart                              # Tema y punto de entrada
├── models/publicacion.dart                # Modelo + fromJson/toJson
├── services/
│   └── publicacion_api_service.dart       # GET, POST, PUT, DELETE contra JSONPlaceholder
├── screens/
│   ├── publicaciones_screen.dart          # Lista, búsqueda, eliminar con deshacer
│   └── publicacion_form_screen.dart       # Formulario de creación/edición
└── utils/
    ├── validadores.dart                   # Reglas del formulario
    └── formato.dart                       # Resumen de texto y autor
test/
├── models/publicacion_test.dart           # Mapeo del modelo
├── services/publicacion_api_service_test.dart  # CRUD contra un http.Client simulado (MockClient)
├── utils/validadores_test.dart            # Reglas de validación
├── utils/formato_test.dart                # Formato de texto
└── widget_test.dart                       # Flujo de la interfaz (lista, búsqueda, crear, validar)
```

## Pruebas

33 pruebas automáticas, todas en verde ([docs/evidencias/pruebas.txt](docs/evidencias/pruebas.txt)):

- **Servicio API (9):** GET/POST/PUT/DELETE contra un `http.Client` simulado con `http/testing.dart` (sin red real), incluyendo los casos de error de la API y el caso de ids inventados (ver más abajo).
- **Modelo (6):** mapeo desde/hacia JSON, `copyWith`, igualdad.
- **Validadores (10):** títulos y contenidos válidos e inválidos (vacío, muy corto, muy largo, caracteres repetidos tipo "xxx").
- **Formato (3):** resumen de texto y etiqueta de autor.
- **Interfaz (5):** estado vacío, lista real, búsqueda, validación de formulario, creación de una publicación.

`flutter analyze`: sin observaciones ([docs/evidencias/analyze.txt](docs/evidencias/analyze.txt)).

Las pruebas del servicio y de la interfaz **no dependen de internet**: usan `MockClient` del paquete `http` para simular las respuestas de la API, así `flutter test` funciona sin conexión y de forma reproducible. La app en el simulador sí se probó contra la API real (ver capturas y `docs/evidencias/api-jsonplaceholder.txt`).

## Capturas (simulador iPhone 17 Pro, datos reales de la API)

| | |
|---|---|
| ![Lista](docs/capturas/01-lista-publicaciones.png) | ![Búsqueda](docs/capturas/02-busqueda.png) |
| 01 · READ: 100 publicaciones reales de la API | 02 · Búsqueda por título/contenido |
| ![Validaciones](docs/capturas/03-validaciones-formulario.png) | ![Crear](docs/capturas/04-crear-publicacion.png) |
| 03 · Validaciones al enviar el formulario vacío | 04 · CREATE: formulario completo |
| ![Creada](docs/capturas/05-publicacion-creada.png) | ![Editar](docs/capturas/06-editar-publicacion.png) |
| 05 · Publicación creada (POST 201) en el tope de la lista | 06 · UPDATE: formulario precargado |
| ![Actualizada](docs/capturas/07-publicacion-actualizada.png) | ![Confirmar](docs/capturas/08-confirmar-eliminar.png) |
| 07 · Cambios guardados (PUT 200) | 08 · DELETE: confirmación |
| ![Eliminada](docs/capturas/09-publicacion-eliminada.png) | |
| 09 · Publicación eliminada (DELETE 200) con opción "Deshacer" | |

## Decisiones y desviaciones

- **API de pruebas, no una API propia:** se usa JSONPlaceholder porque el enunciado y la guía de referencia ya la usan; permite probar un CRUD real sin tener que levantar y mantener un backend propio para un laboratorio de un fin de semana.
- **JSONPlaceholder no persiste nada de verdad:** responde con los códigos de éxito correctos (200/201) pero no guarda los cambios en su servidor. Por eso la app mantiene su propia lista en memoria (`PublicacionesScreen`) y la actualiza cuando la API confirma el código esperado. Si se hace "pull to refresh", la lista vuelve a traer los 100 posts originales de la API (los cambios locales se pierden); esto es intencional y se explica aquí para que no se confunda con un bug.
- **Ids inventados devuelven comportamientos distintos según el verbo (hallazgo real, probado con `curl`, ver [docs/evidencias/api-jsonplaceholder.txt](docs/evidencias/api-jsonplaceholder.txt)):** toda publicación creada recibe el id `101` de la API, que no existe de verdad en su dataset de 100 posts. Un `PUT /posts/101` responde **404**, pero un `DELETE /posts/101` responde **200** igual (el servidor de pruebas no valida existencia antes de "borrar"). Al principio esto rompía la edición de publicaciones recién creadas con un error real de la API ("No se pudo actualizar la publicación (404)"); se corrigió en `PublicacionApiService` para que, con un id mayor a 100, `actualizar`/`eliminar` apliquen el cambio solo en memoria en vez de depender de ese comportamiento inconsistente de la API fake.
- **Autocorrección desactivada** en título y contenido: el teclado de iOS cambiaba palabras reales ("lomo saltado casero" se volvía "limo Salgado Castro"), igual que pasó con el nombre de producto en el laboratorio anterior (CRUD con SQLite).
- **Autor como selector, no texto libre:** JSONPlaceholder solo tiene 10 usuarios de prueba (`userId` 1 a 10); un campo de texto libre podría enviar un `userId` sin sentido para la API.
- **Solo iOS:** el proyecto se generó con `--platforms ios` porque la presentación se hace en el simulador de iPhone.
- **Capa de servicio separada de la interfaz:** la pantalla no arma URLs ni decodifica JSON directamente; todo pasa por `PublicacionApiService`, lo que permite probar el CRUD completo con un `http.Client` simulado, sin red ni simulador.
- **Identidad visual propia, no el tema por defecto de Material 3:** en vez del `ColorScheme.fromSeed(seedColor: Colors.indigo)` y los `ListTile` genéricos que trae Flutter por defecto, la app define su propio sistema de diseño en [`lib/theme/app_theme.dart`](lib/theme/app_theme.dart): fondo papel neutro, tinta oscura y un único acento verde pino, tipografía del sistema con una escala de tamaños y pesos propia, filas separadas por líneas finas (no tarjetas con sombra), un monograma de color por autor (10 usuarios de prueba de la API, cada uno con su propio color) y un formulario agrupado al estilo de los ajustes de iOS en vez de cajas de texto con borde genérico.

## Conclusiones (borrador)

1. Una API de pruebas pública (JSONPlaceholder) no es equivalente a un backend real: responde con códigos de éxito que sugieren que guardó los datos, pero no los persiste. Probar manualmente con `curl` (y no solo confiar en el código de estado) fue lo que reveló que `PUT` y `DELETE` se comportan distinto ante un id inventado.
2. Separar el acceso a la API en un servicio (`PublicacionApiService`) permitió probar las cuatro operaciones del CRUD con un cliente HTTP simulado (`http/testing.dart`), sin depender de la red ni del simulador para que las pruebas pasen de forma reproducible.
3. Probar en el simulador mostró un problema que las pruebas con mocks no cubrían: el teclado de iOS autocorrigiendo palabras reales del título y el contenido, que solo se detecta mirando la pantalla, no leyendo el código.
4. Diseñar la interfaz asumiendo que la API puede fallar (mostrar el código de error real, permitir reintentar la carga, deshacer una eliminación) evita que un error del servidor de pruebas se vea como si la app estuviera rota.

## Te toca a ti (Jason)

- Revisar y editar las conclusiones con tu propia voz antes de entregar.
- `git push` de la rama `feat/crud-api-flutter` (o fusionarla a `main`) cuando quieras publicar los commits.
- Si el curso pide un informe en Word, lo armo con el mismo contenido de este README cuando lo pidas.
