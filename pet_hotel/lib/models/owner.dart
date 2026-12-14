class Owner {
  const Owner({
    this.id,
    required this.name,
    required this.phone,
    this.address = '',
  });

  final int? id;
  final String name;
  final String phone;
  final String address;

  factory Owner.fromMap(Map<String, Object?> map) => Owner(
        id: map['id'] as int?,
        name: map['name'] as String,
        phone: map['phone'] as String,
        address: (map['address'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
        'address': address,
      };
}
