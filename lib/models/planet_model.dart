import '../utils/text_utils.dart';

class Planet {
  final int id;
  final String name;
  final bool isDestroyed;
  final String description;
  final String image;

  const Planet({
    required this.id,
    required this.name,
    required this.isDestroyed,
    required this.description,
    required this.image,
  });

  String get statusLabel => isDestroyed ? 'Destruido' : 'Activo';

  factory Planet.fromJson(Map<String, dynamic> json) {
    return Planet(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? kUnknownText,
      isDestroyed: json['isDestroyed'] == true,
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isDestroyed': isDestroyed,
      'description': description,
      'image': image,
    };
  }
}
