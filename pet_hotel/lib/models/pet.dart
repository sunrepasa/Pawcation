enum Species {
  cat('Kucing'),
  dog('Anjing');

  const Species(this.label);
  final String label;

  static Species fromName(String name) => Species.values
      .firstWhere((s) => s.name == name, orElse: () => Species.cat);
}

class Pet {
  const Pet({
    this.id,
    required this.ownerId,
    required this.name,
    required this.species,
    required this.weightKg,
    required this.vaccinated,
  });

  final int? id;
  final int ownerId;
  final String name;
  final Species species;
  final double weightKg;
  final bool vaccinated;

  factory Pet.fromMap(Map<String, Object?> map) => Pet(
        id: map['id'] as int?,
        ownerId: map['owner_id'] as int,
        name: map['name'] as String,
        species: Species.fromName(map['species'] as String),
        weightKg: (map['weight_kg'] as num).toDouble(),
        vaccinated: (map['vaccinated'] as int) == 1,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'owner_id': ownerId,
        'name': name,
        'species': species.name,
        'weight_kg': weightKg,
        'vaccinated': vaccinated ? 1 : 0,
      };
}
