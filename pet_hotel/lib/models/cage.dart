class Cage {
  const Cage({this.id, required this.name, this.description = ''});

  final int? id;
  final String name;
  final String description;

  factory Cage.fromMap(Map<String, Object?> map) => Cage(
        id: map['id'] as int?,
        name: map['name'] as String,
        description: (map['description'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'description': description,
      };
}
