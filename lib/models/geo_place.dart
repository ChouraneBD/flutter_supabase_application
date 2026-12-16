class GeoPlace {
  final String id, name, type, description;
  final double lat, lon;

  const GeoPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.lat,
    required this.lon,
  });
}

const List<GeoPlace> demoPlaces = [
  GeoPlace(
    id: 'bibliotheque',
    name: 'Bibliothèque démo',
    type: 'étude',
    description: 'Calme, lecture, travail individuel',
    lat: 33.586,
    lon: -7.611,
  ),
  GeoPlace(
    id: 'cowork',
    name: 'Coworking démo',
    type: 'travail',
    description: 'Wi-Fi, projet, réunion',
    lat: 33.574,
    lon: -7.597,
  ),
  GeoPlace(
    id: 'impression',
    name: 'Impression démo',
    type: 'service',
    description: 'Photocopie, impression, reliure',
    lat: 33.567,
    lon: -7.615,
  ),
  GeoPlace(
    id: 'restauration',
    name: 'Restauration démo',
    type: 'repas',
    description: 'Déjeuner, pause, restauration',
    lat: 33.578,
    lon: -7.581,
  ),
  GeoPlace(
    id: 'salle',
    name: 'Salle de travail démo',
    type: 'étude',
    description: 'Révisions, groupe, travail calme',
    lat: 33.563,
    lon: -7.600,
  ),
];
