import 'package:actividad_integradora_app/main.dart';
import 'package:actividad_integradora_app/models/character_model.dart';
import 'package:actividad_integradora_app/models/planet_model.dart';
import 'package:actividad_integradora_app/models/section.dart';
import 'package:actividad_integradora_app/models/transformation_model.dart';
import 'package:actividad_integradora_app/providers/dragon_ball_provider.dart';
import 'package:actividad_integradora_app/services/dragon_ball_service.dart';
import 'package:actividad_integradora_app/utils/text_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio falso: responde al instante sin usar la red.
class _FakeDragonBallService extends DragonBallService {
  @override
  Future<List<Character>> getCharacters({
    String name = '',
    String race = kAllFilterValue,
  }) async => const [
    Character(
      id: 1,
      name: 'Goku',
      ki: '60.000.000',
      maxKi: '90 Septillion',
      race: 'Saiyan',
      gender: 'Male',
      description: '',
      image: '',
      affiliation: 'Z Fighter',
    ),
  ];

  @override
  Future<List<Planet>> getPlanets({
    String name = '',
    String status = kAllFilterValue,
  }) async => const [];

  @override
  Future<List<Transformation>> getTransformations({
    String name = '',
    String filter = kAllFilterValue,
  }) async => const [];
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => DragonBallProvider(service: _FakeDragonBallService()),
      child: const DragonBallApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Carga la pantalla principal con los personajes', (tester) async {
    await _pumpApp(tester);

    expect(find.text(kAppTitle), findsOneWidget);
    expect(find.text('Goku'), findsOneWidget);
    expect(find.text('Saiyajin • Ki: 60.000.000'), findsOneWidget);
  });

  testWidgets('Avisa si la búsqueda tiene menos de 2 caracteres', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'G');
    await tester.tap(find.byTooltip('Buscar'));
    await tester.pump();

    expect(find.text('Ingresa al menos 2 caracteres.'), findsOneWidget);
  });

  test('Deduce el personaje de una transformación por su nombre', () {
    final transformation = Transformation.fromJson({
      'id': 1,
      'name': 'Goku SSJ',
      'ki': '3 Billion',
      'image': '',
    });

    expect(transformation.characterName, 'Goku');
    expect(transformation.isSuperSaiyan, isTrue);
  });
}
