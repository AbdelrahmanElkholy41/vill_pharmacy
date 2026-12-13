
enum OrderStatus { onTheWay, searching, delivered, rejected }

OrderStatus parseOrderStatus(String status) {
  switch (status) {
    case 'accepted':
    case 'on_the_way':
    case 'preparing':

      return OrderStatus.onTheWay;

    case 'pending':
      return OrderStatus.searching;

    case 'delivered':
      return OrderStatus.delivered;

    case 'rejected':
      return OrderStatus.rejected;

    default:
      return OrderStatus.delivered;
  }
}

class OrderHistoryModel {
  final String id;
  final String orderNumber;
  final String customerId;
  final String? targetPharmacyId;
  final String? acceptedPharmacyId;
  final String? acceptedBy;
  final String details;
  final String? prescriptionImageUrl;
  final bool hasPrescriptionImage;
  final OrderStatus status;
  final double? price;
  final String currency;
  final int? estimatedDeliveryMinutes;
  final String? rejectionReason;
  final DateTime? acceptedAt;
  final DateTime? preparingAt;
  final DateTime? deliveredAt;
  final DateTime? rejectedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PharmacyInfoModel? pharmacy;

  const OrderHistoryModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    this.targetPharmacyId,
    this.acceptedPharmacyId,
    this.acceptedBy,
    required this.details,
    this.prescriptionImageUrl,
    required this.hasPrescriptionImage,
    required this.status,
    this.price,
    required this.currency,
    this.estimatedDeliveryMinutes,
    this.rejectionReason,
    this.acceptedAt,
    this.preparingAt,
    this.deliveredAt,
    this.rejectedAt,
    required this.createdAt,
    required this.updatedAt,
    this.pharmacy,
  });

  factory OrderHistoryModel.fromJson(Map<String, dynamic> json) {

    return OrderHistoryModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String,
      customerId: json['customerId'] as String,
      targetPharmacyId: json['targetPharmacyId'] as String?,
      acceptedPharmacyId: json['acceptedPharmacyId'] as String?,
      acceptedBy: json['acceptedBy'] as String?,
      details: json['details'] as String? ?? '',
      prescriptionImageUrl: json['prescriptionImageUrl'] as String?,
      hasPrescriptionImage: json['hasPrescriptionImage'] as bool? ?? false,
      status: parseOrderStatus(json['status'] as String),
      price: (json['price'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'EGP',
      estimatedDeliveryMinutes: (json['estimatedDeliveryMinutes'] as num?)
          ?.toInt(),
      rejectionReason: json['rejectionReason'] as String?,
      acceptedAt: _parseDate(json['acceptedAt']),
      preparingAt: _parseDate(json['preparingAt']),
      deliveredAt: _parseDate(json['deliveredAt']),
      rejectedAt: _parseDate(json['rejectedAt']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      pharmacy: json['pharmacy'] == null
          ? null
          : PharmacyInfoModel.fromJson(
              json['pharmacy'] as Map<String, dynamic>,
            ),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.parse(value as String);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'customerId': customerId,
      'targetPharmacyId': targetPharmacyId,
      'acceptedPharmacyId': acceptedPharmacyId,
      'acceptedBy': acceptedBy,
      'details': details,
      'prescriptionImageUrl': prescriptionImageUrl,
      'hasPrescriptionImage': hasPrescriptionImage,
      'status': _statusToJson(status),
      'price': price,
      'currency': currency,
      'estimatedDeliveryMinutes': estimatedDeliveryMinutes,
      'rejectionReason': rejectionReason,
      'acceptedAt': acceptedAt?.toIso8601String(),
      'preparingAt': preparingAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'rejectedAt': rejectedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'pharmacy': pharmacy?.toJson(),
    };
  }

  String _statusToJson(OrderStatus status) {
    switch (status) {
      case OrderStatus.onTheWay:

        return 'on_the_way';

      case OrderStatus.searching:
        return 'searching';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.rejected:
        return 'rejected';
    }
  }

  bool get isActive => status != OrderStatus.delivered;
}

class PharmacyInfoModel {
  final String id;
  final String? nameAr;
  final String? nameEn;

  const PharmacyInfoModel({required this.id, this.nameAr, this.nameEn});

  factory PharmacyInfoModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>?;

    return PharmacyInfoModel(
      id: json['id'] as String,
      nameAr: name?['ar'] as String?,
      nameEn: name?['en'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': {'ar': nameAr, 'en': nameEn},
    };
  }
}
