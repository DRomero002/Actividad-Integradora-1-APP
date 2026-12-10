import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/character_model.dart';
import '../models/planet_model.dart';
import '../models/section.dart';
import '../models/transformation_model.dart';

/// Error de la API con un mensaje listo para mostrar al usuario.
class DragonBallApiException implements Exception {
  final String message;

  const DragonBallApiException(this.message);

  @override
  String toString() => message;
}

class DragonBallService {
  DragonBallService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _baseUrl = 'https://dragonball-api.com/api';
  static const Duration _timeout = Duration(seconds: 12);

  // La API tiene 58 personajes y 20 planetas: con estos tamaños de página
  // llega todo en una sola petición, sin necesidad de paginar.
  static const int _charactersPageSize = 58;
  static const int _planetsPageSize = 25;

  Future<List<Character>> getCharacters({
    String name = '',
    String race = kAllFilterValue,
  }) async {
    final query = <String, String>{'limit': '$_charactersPageSize'};
    if (name.trim().isNotEmpty) query['name'] = name.trim();
    if (race != kAllFilterValue) query['race'] = race;

    final items = await _getItems('characters', query, 'personajes');
    return items.map((item) => Character.fromJson(item)).toList();
  }

  Future<List<Planet>> getPlanets({
    String name = '',
    String status = kAllFilterValue,
  }) async {
    final query = <String, String>{'limit': '$_planetsPageSize'};
    if (name.trim().isNotEmpty) query['name'] = name.trim();
    if (status == kDestroyedPlanetsFilter) query['isDestroyed'] = 'true';
    if (status == kActivePlanetsFilter) query['isDestroyed'] = 'false';

    final items = await _getItems('planets', query, 'planetas');
    return items.map((item) => Planet.fromJson(item)).toList();
  }

  /// El endpoint de transformaciones no acepta filtros, así que la búsqueda y
  /// el filtro se aplican aquí, después de descargar la lista completa.
  Future<List<Transformation>> getTransformations({
    String name = '',
    String filter = kAllFilterValue,
  }) async {
    final items = await _getItems('transformations', {}, 'transformaciones');
    final query = name.trim().toLowerCase();

    return items.map((item) => Transformation.fromJson(item)).where((t) {
      final matchesName =
          query.isEmpty ||
          t.name.toLowerCase().contains(query) ||
          t.characterName.toLowerCase().contains(query);
      final matchesFilter = filter != kSuperSaiyanFilter || t.isSuperSaiyan;
      return matchesName && matchesFilter;
    }).toList();
  }

  /// Descarga una lista de la API. Acepta tanto una lista directa como un
  /// objeto paginado con la clave "items".
  Future<List<Map<String, dynamic>>> _getItems(
    String path,
    Map<String, String> query,
    String what,
  ) async {
    final uri = Uri.parse('$_baseUrl/$path')
        .replace(queryParameters: query.isEmpty ? null : query);
    final response = await _client.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      throw DragonBallApiException(
        'No se pudieron cargar los $what (código ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    final items = decoded is List ? decoded : decoded['items'];
    if (items is! List) return [];
    return items.whereType<Map<String, dynamic>>().toList();
  }
}
