import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/section.dart';
import '../providers/dragon_ball_provider.dart';
import '../utils/text_utils.dart';
import '../widgets/entity_cards.dart';
import '../widgets/entity_collection_view.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _minSearchLength = 2;
  static const String _heroPrefix = 'home';

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final text = _searchController.text.trim();
    if (text.length < _minSearchLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            text.isEmpty
                ? 'Escribe un nombre para buscar.'
                : 'Ingresa al menos $_minSearchLength caracteres.',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    context.read<DragonBallProvider>().fetchCurrentSection(name: text);
  }

  void _onClear() {
    _searchController.clear();
    context.read<DragonBallProvider>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DragonBallProvider>();
    final section = provider.currentSection;

    return Scaffold(
      appBar: AppBar(
        // En pantallas estrechas el título se reduce en lugar de cortarse.
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(kAppTitle),
        ),
        actions: [
          IconButton(
            tooltip: provider.isDarkMode ? 'Tema claro' : 'Tema oscuro',
            icon: Icon(
              provider.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: provider.toggleTheme,
          ),
          IconButton(
            tooltip: provider.isGridView ? 'Ver en lista' : 'Ver en cuadrícula',
            icon: Icon(
              provider.isGridView
                  ? Icons.view_agenda_outlined
                  : Icons.grid_view_rounded,
            ),
            onPressed: provider.toggleViewMode,
          ),
          Badge(
            label: Text('${provider.totalFavoritesCount}'),
            isLabelVisible: provider.totalFavoritesCount > 0,
            child: IconButton(
              tooltip: 'Mis favoritos',
              icon: const Icon(Icons.favorite),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(context, section),
          _buildFilterChips(provider, section),
          const SizedBox(height: 4),
          Expanded(child: _buildBody(provider)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: section.index,
        onDestinationSelected: (index) {
          _searchController.clear();
          provider.setSection(Section.values[index]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: Section.characters.label,
          ),
          NavigationDestination(
            icon: const Icon(Icons.public_outlined),
            selectedIcon: const Icon(Icons.public),
            label: Section.planets.label,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bolt_outlined),
            selectedIcon: const Icon(Icons.bolt),
            label: Section.transformations.label,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, Section section) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.6,
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _onSearch(),
                      decoration: InputDecoration(
                        hintText: section.searchHint,
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          IconButton.filled(
            tooltip: 'Buscar',
            onPressed: _onSearch,
            icon: const Icon(Icons.search),
          ),
          const SizedBox(width: 4),
          IconButton.filledTonal(
            tooltip: 'Limpiar búsqueda y filtro',
            onPressed: _onClear,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  /// Filtros como fila de chips desplazable, debajo del buscador, para que el
  /// campo de búsqueda tenga todo el ancho disponible.
  Widget _buildFilterChips(DragonBallProvider provider, Section section) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: section.filterOptions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final option = section.filterOptions[index];
          return ChoiceChip(
            label: Text(option.label),
            selected: provider.selectedFilter == option.value,
            // Cambiar el filtro conserva la última búsqueda válida.
            onSelected: (_) =>
                provider.fetchCurrentSection(filter: option.value),
          );
        },
      ),
    );
  }

  Widget _buildBody(DragonBallProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = provider.errorMessage;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: provider.fetchCurrentSection,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.currentItemCount == 0) {
      return const Center(child: Text('No se encontraron resultados.'));
    }

    return EntityCollectionView(
      isGrid: provider.isGridView,
      itemCount: provider.currentItemCount,
      itemBuilder: (_, index) {
        switch (provider.currentSection) {
          case Section.characters:
            return CharacterEntityCard(
              character: provider.characters[index],
              heroPrefix: _heroPrefix,
            );
          case Section.planets:
            return PlanetEntityCard(
              planet: provider.planets[index],
              heroPrefix: _heroPrefix,
            );
          case Section.transformations:
            return TransformationEntityCard(
              transformation: provider.transformations[index],
              heroPrefix: _heroPrefix,
            );
        }
      },
    );
  }
}
