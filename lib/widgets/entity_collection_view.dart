import 'package:material_ui/material_ui.dart';

/// Muestra una colección en cuadrícula o en lista, con los mismos márgenes en
/// la pantalla principal y en favoritos.
class EntityCollectionView extends StatelessWidget {
  final int itemCount;
  final bool isGrid;
  final IndexedWidgetBuilder itemBuilder;

  const EntityCollectionView({
    super.key,
    required this.itemCount,
    required this.isGrid,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (isGrid) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        // Columnas de hasta 220 px: 2 en móvil y más en pantallas anchas.
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 0.68,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
