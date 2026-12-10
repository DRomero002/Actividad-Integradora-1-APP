import '../utils/text_utils.dart';

class Transformation {
  final int id;
  final String name;
  final String image;
  final String ki;
  final String characterName;

  const Transformation({
    required this.id,
    required this.name,
    required this.image,
    required this.ki,
    required this.characterName,
  });

  bool get isSuperSaiyan {
    final lower = name.toLowerCase();
    return lower.contains('ssj') || lower.contains('super saiyan');
  }

  factory Transformation.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? kUnknownText;

    return Transformation(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name,
      image: json['image']?.toString() ?? '',
      ki: json['ki']?.toString() ?? kUnknownText,
      characterName: _readCharacterName(json, name),
    );
  }

  /// El endpoint /transformations no envía el personaje, pero el nombre de la
  /// transformación empieza por él ("Goku SSJ", "Vegeta SSJ2"...). Se usa el
  /// dato de la API si existe, luego el valor guardado en favoritos y, por
  /// último, la primera palabra del nombre.
  static String _readCharacterName(Map<String, dynamic> json, String name) {
    final character = json['character'];
    if (character is Map<String, dynamic> && character['name'] != null) {
      return character['name'].toString();
    }
    final saved = json['characterName']?.toString();
    if (saved != null && saved.isNotEmpty) return saved;

    final firstWord = name.trim().split(' ').first;
    return firstWord.isNotEmpty ? firstWord : kUnknownText;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'ki': ki,
      'characterName': characterName,
    };
  }
}
