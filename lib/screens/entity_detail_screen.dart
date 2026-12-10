import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/character_model.dart';
import '../models/planet_model.dart';
import '../models/transformation_model.dart';
import '../providers/dragon_ball_provider.dart';
import '../utils/text_utils.dart';
import '../widgets/entity_cards.dart';

/// Pantalla de detalle común para personajes, planetas y transformaciones.
class EntityDetailScreen extends StatelessWidget {
  final String heroTag;
  final Character? character;
  final Planet? planet;
  final Transformation? transformation;

  const EntityDetailScreen.character({
    super.key,
    required this.heroTag,
    required Character this.character,
  }) : planet = null,
       transformation = null;

  const EntityDetailScreen.planet({
    super.key,
    required this.heroTag,
    required Planet this.planet,
  }) : character = null,
       transformation = null;

  const EntityDetailScreen.transformation({
    super.key,
    required this.heroTag,
    required Transformation this.transformation,
  }) : character = null,
       planet = null;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DragonBallProvider>();
    final data = _buildData(provider);

    return Scaffold(
      appBar: AppBar(
        title: Text(data.title),
        actions: [
          IconButton(
            icon: Icon(
              data.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: data.isFavorite ? Colors.redAccent : null,
            ),
            onPressed: data.onToggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.network(
                    data.imageUrl,
                    height: 230,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Icon(data.placeholderIcon, size: 120),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _InfoCard(details: data.details),
            const SizedBox(height: 16),
            _DescriptionCard(
              title: data.descriptionTitle,
              description: data.description,
            ),
          ],
        ),
      ),
    );
  }

  _EntityDetailData _buildData(DragonBallProvider provider) {
    final character = this.character;
    if (character != null) {
      return _EntityDetailData(
        title: character.name,
        imageUrl: character.image,
        placeholderIcon: kCharacterIcon,
        details: {
          'Raza': translateRace(character.race),
          'Género': translateGender(character.gender),
          'Ki base': character.ki,
          'Ki máximo': character.maxKi,
          'Afiliación': character.affiliation,
        },
        descriptionTitle: 'Biografía',
        description: character.description,
        isFavorite: provider.isCharacterFavorite(character.id),
        onToggleFavorite: () => provider.toggleCharacterFavorite(character),
      );
    }

    final planet = this.planet;
    if (planet != null) {
      return _EntityDetailData(
        title: planet.name,
        imageUrl: planet.image,
        placeholderIcon: kPlanetIcon,
        details: {'Estado': planet.statusLabel, 'Categoría': 'Planeta'},
        descriptionTitle: 'Historia del planeta',
        description: planet.description,
        isFavorite: provider.isPlanetFavorite(planet.id),
        onToggleFavorite: () => provider.togglePlanetFavorite(planet),
      );
    }

    final transformation = this.transformation!;
    return _EntityDetailData(
      title: transformation.name,
      imageUrl: transformation.image,
      placeholderIcon: kTransformationIcon,
      details: {
        'Personaje': transformation.characterName,
        'Ki': transformation.ki,
      },
      descriptionTitle: 'Detalles de la transformación',
      description:
          'Forma alcanzada por ${transformation.characterName} '
          'con un Ki de ${transformation.ki}.',
      isFavorite: provider.isTransformationFavorite(transformation.id),
      onToggleFavorite: () =>
          provider.toggleTransformationFavorite(transformation),
    );
  }
}

/// Datos ya preparados para pintar la pantalla de detalle.
class _EntityDetailData {
  final String title;
  final String imageUrl;
  final IconData placeholderIcon;
  final Map<String, String> details;
  final String descriptionTitle;
  final String description;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _EntityDetailData({
    required this.title,
    required this.imageUrl,
    required this.placeholderIcon,
    required this.details,
    required this.descriptionTitle,
    required this.description,
    required this.isFavorite,
    required this.onToggleFavorite,
  });
}

class _InfoCard extends StatelessWidget {
  final Map<String, String> details;

  const _InfoCard({required this.details});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final entry in details.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Flexible(
                      child: Text(entry.value, textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta con fondo difuminado para la descripción.
class _DescriptionCard extends StatelessWidget {
  final String title;
  final String description;

  const _DescriptionCard({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
                colorScheme.primaryContainer.withValues(alpha: 0.30),
              ],
            ),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                description.isNotEmpty ? description : kNoDescriptionText,
                style: const TextStyle(height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
