import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/character_model.dart';
import '../models/planet_model.dart';
import '../models/section.dart';
import '../models/transformation_model.dart';
import '../services/dragon_ball_service.dart';

/// Estado de la app: datos de cada sección, búsqueda, favoritos y preferencias.
class DragonBallProvider extends ChangeNotifier {
  DragonBallProvider({DragonBallService? service})
    : _service = service ?? DragonBallService() {
    _init();
  }

  final DragonBallService _service;

  // Los valores de las claves no cambian para conservar los datos guardados.
  static const String _favoriteCharactersKey = 'db_favorite_characters';
  static const String _favoritePlanetsKey = 'db_favorite_planets';
  static const String _favoriteTransformationsKey =
      'db_favorite_transformations';
  static const String _darkModeKey = 'db_dark_mode';
  static const String _gridViewKey = 'db_grid_view';

  List<Character> _characters = [];
  List<Planet> _planets = [];
  List<Transformation> _transformations = [];

  List<Character> _favoriteCharacters = [];
  List<Planet> _favoritePlanets = [];
  List<Transformation> _favoriteTransformations = [];

  Section _currentSection = Section.characters;
  bool _isLoading = true;
  bool _isDarkMode = false;
  bool _isGridView = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedFilter = kAllFilterValue;

  /// Identifica la última petición: las respuestas de peticiones anteriores
  /// se descartan para que no pisen a la más reciente.
  int _requestId = 0;

  List<Character> get characters => _characters;
  List<Planet> get planets => _planets;
  List<Transformation> get transformations => _transformations;

  List<Character> get favoriteCharacters => _favoriteCharacters;
  List<Planet> get favoritePlanets => _favoritePlanets;
  List<Transformation> get favoriteTransformations => _favoriteTransformations;
  int get totalFavoritesCount =>
      _favoriteCharacters.length +
      _favoritePlanets.length +
      _favoriteTransformations.length;

  Section get currentSection => _currentSection;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  bool get isGridView => _isGridView;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedFilter => _selectedFilter;

  int get currentItemCount {
    switch (_currentSection) {
      case Section.characters:
        return _characters.length;
      case Section.planets:
        return _planets.length;
      case Section.transformations:
        return _transformations.length;
    }
  }

  Future<void> _init() async {
    await _loadPreferences();
    await fetchCurrentSection();
  }

  // ---------------------------------------------------------------------------
  // Preferencias
  // ---------------------------------------------------------------------------

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    _isGridView = prefs.getBool(_gridViewKey) ?? false;

    _favoriteCharacters = _readList(
      prefs,
      _favoriteCharactersKey,
      Character.fromJson,
    );
    _favoritePlanets = _readList(prefs, _favoritePlanetsKey, Planet.fromJson);
    _favoriteTransformations = _readList(
      prefs,
      _favoriteTransformationsKey,
      Transformation.fromJson,
    );

    notifyListeners();
  }

  /// Lee una lista guardada. Los elementos dañados se ignoran en lugar de
  /// hacer fallar el arranque de la app.
  List<T> _readList<T>(
    SharedPreferences prefs,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final List<String> raw;
    try {
      raw = prefs.getStringList(key) ?? [];
    } catch (_) {
      return [];
    }

    final result = <T>[];
    for (final entry in raw) {
      try {
        final decoded = jsonDecode(entry);
        if (decoded is Map<String, dynamic>) result.add(fromJson(decoded));
      } catch (_) {
        // Elemento dañado: se omite.
      }
    }
    return result;
  }

  Future<void> _saveList(
    String key,
    Iterable<Map<String, dynamic>> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, items.map(jsonEncode).toList());
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, _isDarkMode);
  }

  Future<void> toggleViewMode() async {
    _isGridView = !_isGridView;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_gridViewKey, _isGridView);
  }

  // ---------------------------------------------------------------------------
  // Secciones, búsqueda y filtros
  // ---------------------------------------------------------------------------

  void setSection(Section section) {
    if (_currentSection == section) return;
    _currentSection = section;
    _searchQuery = '';
    _selectedFilter = kAllFilterValue;
    fetchCurrentSection();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedFilter = kAllFilterValue;
    fetchCurrentSection();
  }

  Future<void> fetchCurrentSection({String? name, String? filter}) async {
    final requestId = ++_requestId;
    final section = _currentSection;
    if (name != null) _searchQuery = name;
    if (filter != null) _selectedFilter = filter;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      switch (section) {
        case Section.characters:
          final result = await _service.getCharacters(
            name: _searchQuery,
            race: _selectedFilter,
          );
          if (requestId == _requestId) _characters = result;
        case Section.planets:
          final result = await _service.getPlanets(
            name: _searchQuery,
            status: _selectedFilter,
          );
          if (requestId == _requestId) _planets = result;
        case Section.transformations:
          final result = await _service.getTransformations(
            name: _searchQuery,
            filter: _selectedFilter,
          );
          if (requestId == _requestId) _transformations = result;
      }
    } on DragonBallApiException catch (e) {
      _errorMessage = e.message;
    } on TimeoutException {
      _errorMessage = 'La conexión tardó demasiado. Revisa tu internet e inténtalo de nuevo.';
    } catch (_) {
      _errorMessage =
          'No se pudo conectar con el servidor. Revisa tu conexión a internet.';
    } finally {
      // Solo la petición más reciente actualiza el estado de carga.
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Favoritos
  // ---------------------------------------------------------------------------

  bool isCharacterFavorite(int id) =>
      _favoriteCharacters.any((c) => c.id == id);

  bool isPlanetFavorite(int id) => _favoritePlanets.any((p) => p.id == id);

  bool isTransformationFavorite(int id) =>
      _favoriteTransformations.any((t) => t.id == id);

  Future<void> toggleCharacterFavorite(Character character) async {
    if (isCharacterFavorite(character.id)) {
      _favoriteCharacters.removeWhere((c) => c.id == character.id);
    } else {
      _favoriteCharacters.add(character);
    }
    notifyListeners();
    await _saveList(
      _favoriteCharactersKey,
      _favoriteCharacters.map((c) => c.toJson()),
    );
  }

  Future<void> togglePlanetFavorite(Planet planet) async {
    if (isPlanetFavorite(planet.id)) {
      _favoritePlanets.removeWhere((p) => p.id == planet.id);
    } else {
      _favoritePlanets.add(planet);
    }
    notifyListeners();
    await _saveList(
      _favoritePlanetsKey,
      _favoritePlanets.map((p) => p.toJson()),
    );
  }

  Future<void> toggleTransformationFavorite(
    Transformation transformation,
  ) async {
    if (isTransformationFavorite(transformation.id)) {
      _favoriteTransformations.removeWhere((t) => t.id == transformation.id);
    } else {
      _favoriteTransformations.add(transformation);
    }
    notifyListeners();
    await _saveList(
      _favoriteTransformationsKey,
      _favoriteTransformations.map((t) => t.toJson()),
    );
  }
}
