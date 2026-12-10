import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:publicaciones_crud/screens/publicaciones_screen.dart';
import 'package:publicaciones_crud/services/publicacion_api_service.dart';

Future<void> _bombear(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra el estado vacío cuando la API no tiene publicaciones',
      (tester) async {
    final servicio = PublicacionApiService(
      client: MockClient((request) async => http.Response('[]', 200)),
    );

    await _bombear(tester, PublicacionesScreen(servicio: servicio));

    expect(find.text('No hay publicaciones todavía'), findsOneWidget);
  });

  testWidgets('muestra la lista obtenida de la API', (tester) async {
    final servicio = PublicacionApiService(
      client: MockClient((request) async => http.Response(
            json.encode([
              {'id': 1, 'userId': 1, 'title': 'Primera', 'body': 'Contenido de prueba largo'},
              {'id': 2, 'userId': 2, 'title': 'Segunda', 'body': 'Otro contenido de prueba'},
            ]),
            200,
          )),
    );

    await _bombear(tester, PublicacionesScreen(servicio: servicio));

    expect(find.text('Primera'), findsOneWidget);
    expect(find.text('Segunda'), findsOneWidget);
    expect(find.textContaining('Mostrando 2 de 2'), findsOneWidget);
  });

  testWidgets('filtra la lista al escribir en el buscador', (tester) async {
    final servicio = PublicacionApiService(
      client: MockClient((request) async => http.Response(
            json.encode([
              {'id': 1, 'userId': 1, 'title': 'Receta rápida', 'body': 'Cuerpo A'},
              {'id': 2, 'userId': 1, 'title': 'Viaje a la playa', 'body': 'Cuerpo B'},
            ]),
            200,
          )),
    );

    await _bombear(tester, PublicacionesScreen(servicio: servicio));

    await tester.enterText(find.byType(TextField).first, 'receta');
    await tester.pumpAndSettle();

    expect(find.text('Receta rápida'), findsOneWidget);
    expect(find.text('Viaje a la playa'), findsNothing);
  });

  testWidgets('muestra errores de validación con un título inválido',
      (tester) async {
    final servicio = PublicacionApiService(
      client: MockClient((request) async => http.Response('[]', 200)),
    );

    await _bombear(tester, PublicacionesScreen(servicio: servicio));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Título'), 'xx');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contenido'),
      'Contenido suficientemente largo',
    );
    await tester.tap(find.text('Crear publicación'));
    await tester.pumpAndSettle();

    expect(find.text('El título debe tener al menos 3 caracteres'),
        findsOneWidget);
  });

  testWidgets('crea una publicación y la muestra en la lista',
      (tester) async {
    final servicio = PublicacionApiService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response('[]', 200);
        }
        final enviado = json.decode(request.body) as Map<String, dynamic>;
        return http.Response(
          json.encode({'id': 101, ...enviado}),
          201,
        );
      }),
    );

    await _bombear(tester, PublicacionesScreen(servicio: servicio));
    expect(find.text('No hay publicaciones todavía'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Mi primera publicación',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contenido'),
      'Contenido suficientemente largo para pasar la validación.',
    );
    await tester.tap(find.text('Crear publicación'));
    await tester.pumpAndSettle();

    expect(find.text('Mi primera publicación'), findsOneWidget);
  });
}
