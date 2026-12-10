/// Textos compartidos y traducciones de los valores que la API envía en inglés.
library;

const String kAppTitle = 'Explorador Dragon Ball';

/// Valor por defecto cuando la API no envía un dato.
const String kUnknownText = 'Desconocido';

const String kNoDescriptionText = 'Sin descripción disponible.';

const Map<String, String> _raceLabels = {
  'Saiyan': 'Saiyajin',
  'Human': 'Humano',
  'Namekian': 'Namekiano',
  'Android': 'Androide',
  'Frieza Race': 'Raza de Freezer',
  'Majin': 'Majin',
  'God': 'Dios',
  'Angel': 'Ángel',
  'Evil': 'Maligno',
  'Jiren Race': 'Raza de Jiren',
  'Unknown': kUnknownText,
};

const Map<String, String> _genderLabels = {
  'Male': 'Masculino',
  'Female': 'Femenino',
  'Unknown': kUnknownText,
};

/// Traduce la raza al español; si no se conoce, devuelve el valor original.
String translateRace(String race) => _raceLabels[race] ?? race;

/// Traduce el género al español; si no se conoce, devuelve el valor original.
String translateGender(String gender) => _genderLabels[gender] ?? gender;
