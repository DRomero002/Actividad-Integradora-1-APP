import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/character_model.dart';
import '../models/planet_model.dart';
import '../models/transformation_model.dart';
import '../providers/dragon_ball_provider.dart';
import '../screens/entity_detail_screen.dart';
import '../utils/text_utils.dart';
import 'entity_pill_card.dart';

/// Iconos que se muestran cuando la imagen de un elemento no carga.
const IconData kCharacterIcon = Icons.person;
const IconData kPlanetIcon = Icons.public;
const IconData kTransformationIcon = Icons.bolt;

/// Etiqueta única para la animación Hero. [prefix] separa pantallas
/// (por ejemplo "home" y "fav") para que las etiquetas no se repitan.
String heroTagFor(String prefix, String kind, int id) => '$prefix-$kind-$id';

void _openDetail(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
}

class CharacterEntityCard extends StatelessWidget {
  final Character character;
  final String heroPrefix;

  const CharacterEntityCard({
    super.key,
    required this.character,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DragonBallProvider>();
    final heroTag = heroTagFor(heroPrefix, 'character', character.id);

    return EntityPillCard(
      heroTag: heroTag,
      title: character.name,
      badgeText: translateRace(character.race),
      subtitle: 'Ki: ${character.ki}',
      imageUrl: character.image,
      placeholderIcon: kCharacterIcon,
      isGrid: provider.isGridView,
      isFavorite: provider.isCharacterFavorite(character.id),
      onToggleFavorite: () => provider.toggleCharacterFavorite(character),
      onTap: () => _openDetail(
        context,
        EntityDetailScreen.character(character: character, heroTag: heroTag),
      ),
    );
  }
}

class PlanetEntityCard extends StatelessWidget {
  final Planet planet;
  final String heroPrefix;

  const PlanetEntityCard({
    super.key,
    required this.planet,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DragonBallProvider>();
    final heroTag = heroTagFor(heroPrefix, 'planet', planet.id);

    return EntityPillCard(
      heroTag: heroTag,
      title: planet.name,
      badgeText: planet.statusLabel,
      subtitle: 'Planeta',
      imageUrl: planet.image,
      placeholderIcon: kPlanetIcon,
      isGrid: provider.isGridView,
      isFavorite: provider.isPlanetFavorite(planet.id),
      onToggleFavorite: () => provider.togglePlanetFavorite(planet),
      onTap: () => _openDetail(
        context,
        EntityDetailScreen.planet(planet: planet, heroTag: heroTag),
      ),
    );
  }
}

class TransformationEntityCard extends StatelessWidget {
  final Transformation transformation;
  final String heroPrefix;

  const TransformationEntityCard({
    super.key,
    required this.transformation,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DragonBallProvider>();
    final heroTag = heroTagFor(heroPrefix, 'transformation', transformation.id);

    return EntityPillCard(
      heroTag: heroTag,
      title: transformation.name,
      badgeText: transformation.characterName,
      subtitle: 'Ki: ${transformation.ki}',
      imageUrl: transformation.image,
      placeholderIcon: kTransformationIcon,
      isGrid: provider.isGridView,
      isFavorite: provider.isTransformationFavorite(transformation.id),
      onToggleFavorite: () =>
          provider.toggleTransformationFavorite(transformation),
      onTap: () => _openDetail(
        context,
        EntityDetailScreen.transformation(
          transformation: transformation,
          heroTag: heroTag,
        ),
      ),
    );
  }
}
