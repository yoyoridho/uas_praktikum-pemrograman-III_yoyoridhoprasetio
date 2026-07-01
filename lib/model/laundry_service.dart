class LaundryService {
  final String code;
  final String name;
  final int price;
  final String description;
  final String duration;

  const LaundryService({
    required this.code,
    required this.name,
    required this.price,
    required this.description,
    required this.duration,
  });

  LaundryService copyWith({
    String? code,
    String? name,
    int? price,
    String? description,
    String? duration,
  }) {
    return LaundryService(
      code: code ?? this.code,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      duration: duration ?? this.duration,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'price': price,
      'description': description,
      'duration': duration,
    };
  }

  factory LaundryService.fromMap(Map<String, dynamic> map) {
    return LaundryService(
      code: map['code']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      price: int.tryParse(map['price'].toString()) ?? 0,
      description: map['description']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '',
    );
  }
}
