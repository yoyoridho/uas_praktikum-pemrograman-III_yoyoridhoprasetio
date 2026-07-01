class LaundryOrder {
  static const List<String> statuses = [
    'Baru',
    'Dicuci',
    'Disetrika',
    'Siap Diambil',
    'Selesai',
  ];

  final String id;
  final String customerEmail;
  final String customerName;
  final String customerPhone;
  final String serviceCode;
  final String serviceName;
  final int servicePrice;
  final double weightKg;
  final String notes;
  final String status;
  final DateTime createdAt;
  final DateTime pickupDate;

  const LaundryOrder({
    required this.id,
    required this.customerEmail,
    required this.customerName,
    required this.customerPhone,
    required this.serviceCode,
    required this.serviceName,
    required this.servicePrice,
    required this.weightKg,
    required this.notes,
    required this.status,
    required this.createdAt,
    required this.pickupDate,
  });

  int get totalPrice => (servicePrice * weightKg).round();

  bool get isActive => status.toLowerCase() != 'selesai';

  LaundryOrder copyWith({
    String? id,
    String? customerEmail,
    String? customerName,
    String? customerPhone,
    String? serviceCode,
    String? serviceName,
    int? servicePrice,
    double? weightKg,
    String? notes,
    String? status,
    DateTime? createdAt,
    DateTime? pickupDate,
  }) {
    return LaundryOrder(
      id: id ?? this.id,
      customerEmail: customerEmail ?? this.customerEmail,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceCode: serviceCode ?? this.serviceCode,
      serviceName: serviceName ?? this.serviceName,
      servicePrice: servicePrice ?? this.servicePrice,
      weightKg: weightKg ?? this.weightKg,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      pickupDate: pickupDate ?? this.pickupDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerEmail': customerEmail,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'serviceCode': serviceCode,
      'serviceName': serviceName,
      'servicePrice': servicePrice,
      'weightKg': weightKg,
      'notes': notes,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'pickupDate': pickupDate.toIso8601String(),
    };
  }

  factory LaundryOrder.fromMap(Map<String, dynamic> map) {
    final createdAt =
        DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now();

    return LaundryOrder(
      id: map['id']?.toString() ?? '',
      customerEmail: map['customerEmail']?.toString().toLowerCase() ??
          'pelanggan@ukri.com',
      customerName: map['customerName']?.toString() ?? '',
      customerPhone: map['customerPhone']?.toString() ?? '',
      serviceCode: map['serviceCode']?.toString() ?? '',
      serviceName: map['serviceName']?.toString() ?? '',
      servicePrice: int.tryParse(map['servicePrice'].toString()) ?? 0,
      weightKg: double.tryParse(map['weightKg'].toString()) ?? 0,
      notes: map['notes']?.toString() ?? '',
      status: (map['status']?.toString().trim().isNotEmpty ?? false)
          ? map['status'].toString().trim()
          : statuses.first,
      createdAt: createdAt,
      pickupDate: DateTime.tryParse(map['pickupDate']?.toString() ?? '') ??
          createdAt.add(const Duration(days: 2)),
    );
  }
}
