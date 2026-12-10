import '../utils/text_utils.dart';

/// Valor interno del filtro "Todos", igual para todas las secciones.
const String kAllFilterValue = 'all';

/// Valores de filtro de planetas y transformaciones.
const String kActivePlanetsFilter = 'active';
const String kDestroyedPlanetsFilter = 'destroyed';
const String kSuperSaiyanFilter = 'super_saiyan';

/// Opción del desplegable: [value] se usa en la lógica y [label] en pantalla.
class FilterOption {
  final String value;
  final String label;

  const FilterOption(this.value, this.label);
}

/// Secciones de la app, en el mismo orden que la barra de navegación.
enum Section {
  characters('Personajes', 'Buscar personaje'),
  planets('Planetas', 'Buscar planeta'),
  transformations('Transformaciones', 'Buscar transformación');

  final String label;
  final String searchHint;

  const Section(this.label, this.searchHint);

  List<FilterOption> get filterOptions {
    const all = FilterOption(kAllFilterValue, 'Todos');
    switch (this) {
      case Section.characters:
        // El valor es el nombre de la raza en la API (en inglés).
        return [
          all,
          for (final race in const [
            'Saiyan',
            'Human',
            'Namekian',
            'Android',
            'Frieza Race',
          ])
            FilterOption(race, translateRace(race)),
        ];
      case Section.planets:
        return const [
          all,
          FilterOption(kActivePlanetsFilter, 'Activos'),
          FilterOption(kDestroyedPlanetsFilter, 'Destruidos'),
        ];
      case Section.transformations:
        return const [all, FilterOption(kSuperSaiyanFilter, 'Super Saiyajin')];
    }
  }
}
