import '../utils/text_utils.dart';

class Character {
  final int id;
  final String name;
  final String ki;
  final String maxKi;
  final String race;
  final String gender;
  final String description;
  final String image;
  final String affiliation;

  const Character({
    required this.id,
    required this.name,
    required this.ki,
    required this.maxKi,
    required this.race,
    required this.gender,
    required this.description,
    required this.image,
    required this.affiliation,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? kUnknownText,
      ki: json['ki']?.toString() ?? kUnknownText,
      maxKi: json['maxKi']?.toString() ?? kUnknownText,
      race: json['race']?.toString() ?? kUnknownText,
      gender: json['gender']?.toString() ?? kUnknownText,
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      affiliation: json['affiliation']?.toString() ?? 'Sin afiliación',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ki': ki,
      'maxKi': maxKi,
      'race': race,
      'gender': gender,
      'description': description,
      'image': image,
      'affiliation': affiliation,
    };
  }
}
