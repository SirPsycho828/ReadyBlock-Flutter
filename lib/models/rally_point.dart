class RallyPoint {
  final String name;
  final String? description;
  final double lat;
  final double lng;
  final List<RallyPointSupply> supplies;

  const RallyPoint({
    required this.name,
    this.description,
    required this.lat,
    required this.lng,
    this.supplies = const [],
  });

  factory RallyPoint.fromMap(Map<String, dynamic> data) {
    return RallyPoint(
      name: data['name'] ?? '',
      description: data['description'],
      lat: (data['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (data['lng'] as num?)?.toDouble() ?? 0.0,
      supplies: (data['supplies'] as List<dynamic>?)
              ?.map((s) => RallyPointSupply.fromMap(s))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'lat': lat,
      'lng': lng,
      'supplies': supplies.map((s) => s.toMap()).toList(),
    };
  }
}

class RallyPointSupply {
  final String name;
  final int quantity;

  const RallyPointSupply({required this.name, required this.quantity});

  factory RallyPointSupply.fromMap(Map<String, dynamic> data) {
    return RallyPointSupply(
      name: data['name'] ?? '',
      quantity: data['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {'name': name, 'quantity': quantity};
}
