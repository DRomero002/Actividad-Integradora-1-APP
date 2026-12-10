import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/dragon_ball_provider.dart';
import '../widgets/entity_cards.dart';
import '../widgets/entity_collection_view.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  static const String _heroPrefix = 'fav';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DragonBallProvider>();
    final total = provider.totalFavoritesCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: total == 0
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aún no tienes favoritos guardados.\n'
                  'Toca el corazón en cualquier personaje, planeta o '
                  'transformación.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : EntityCollectionView(
              isGrid: provider.isGridView,
              itemCount: total,
              itemBuilder: (_, index) => _buildItem(provider, index),
            ),
    );
  }

  /// Los favoritos se muestran en orden: personajes, planetas y
  /// transformaciones.
  Widget _buildItem(DragonBallProvider provider, int index) {
    final characters = provider.favoriteCharacters;
    if (index < characters.length) {
      return CharacterEntityCard(
        character: characters[index],
        heroPrefix: _heroPrefix,
      );
    }

    final planetIndex = index - characters.length;
    final planets = provider.favoritePlanets;
    if (planetIndex < planets.length) {
      return PlanetEntityCard(
        planet: planets[planetIndex],
        heroPrefix: _heroPrefix,
      );
    }

    final transformationIndex = planetIndex - planets.length;
    return TransformationEntityCard(
      transformation: provider.favoriteTransformations[transformationIndex],
      heroPrefix: _heroPrefix,
    );
  }
}
