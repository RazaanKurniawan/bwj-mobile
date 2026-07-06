enum OrderStatus { menunggu, menungguPersetujuan, diproses, dikirim, selesai, batal }
enum PaymentMethod { transfer, cash }
enum PaymentStatus { belumBayar, menungguVerifikasi, lunas }

extension OrderStatusExtension on OrderStatus {
  String get value {
    switch (this) {
      case OrderStatus.menunggu:
        return 'menunggu';
      case OrderStatus.menungguPersetujuan:
        return 'menunggu_persetujuan';
      case OrderStatus.diproses:
        return 'diproses';
      case OrderStatus.dikirim:
        return 'dikirim';
      case OrderStatus.selesai:
        return 'selesai';
      case OrderStatus.batal:
        return 'batal';
    }
  }

  String get label {
    switch (this) {
      case OrderStatus.menunggu:
        return 'Menunggu';
      case OrderStatus.menungguPersetujuan:
        return 'Menunggu Persetujuan';
      case OrderStatus.diproses:
        return 'Diproses';
      case OrderStatus.dikirim:
        return 'Dikirim';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.batal:
        return 'Dibatalkan';
    }
  }

  static OrderStatus fromString(String? value) {
    switch (value) {
      case 'menunggu_persetujuan':
        return OrderStatus.menungguPersetujuan;
      case 'diproses':
        return OrderStatus.diproses;
      case 'dikirim':
        return OrderStatus.dikirim;
      case 'selesai':
        return OrderStatus.selesai;
      case 'batal':
        return OrderStatus.batal;
      default:
        return OrderStatus.menunggu;
    }
  }
}

extension PaymentMethodExtension on PaymentMethod {
  String get value => this == PaymentMethod.transfer ? 'transfer' : 'cash';
  String get label => this == PaymentMethod.transfer ? 'Transfer Bank' : 'Tunai';

  static PaymentMethod fromString(String? v) =>
      v == 'cash' ? PaymentMethod.cash : PaymentMethod.transfer;
}

extension PaymentStatusExtension on PaymentStatus {
  String get value {
    switch (this) {
      case PaymentStatus.belumBayar:
        return 'belum_bayar';
      case PaymentStatus.menungguVerifikasi:
        return 'menunggu_verifikasi';
      case PaymentStatus.lunas:
        return 'lunas';
    }
  }

  String get label {
    switch (this) {
      case PaymentStatus.belumBayar:
        return 'Belum Bayar';
      case PaymentStatus.menungguVerifikasi:
        return 'Menunggu Verifikasi';
      case PaymentStatus.lunas:
        return 'Lunas';
    }
  }

  static PaymentStatus fromString(String? v) {
    switch (v) {
      case 'menunggu_verifikasi':
        return PaymentStatus.menungguVerifikasi;
      case 'lunas':
        return PaymentStatus.lunas;
      default:
        return PaymentStatus.belumBayar;
    }
  }
}

class Order {
  final String id;
  final String customerId;
  final String customerName;
  final String phone;
  final String address;
  final String? scheduleAt;
  final String volume;
  final String? notes;
  final OrderStatus status;
  final String? truckId;
  final String? assignedDriverId;
  final double? lat;
  final double? lng;
  final double? accuracy;
  final double? customerLat;
  final double? customerLng;
  final String? proofUrl;
  final int? rating;
  final String? review;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? paymentProofUrl;
  final String? paymentVerifiedAt;
  final String? paymentVerifiedBy;
  final double paymentAmount;
  final String createdAt;
  final String updatedAt;

  const Order({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.phone,
    required this.address,
    this.scheduleAt,
    required this.volume,
    this.notes,
    required this.status,
    this.truckId,
    this.assignedDriverId,
    this.lat,
    this.lng,
    this.accuracy,
    this.customerLat,
    this.customerLng,
    this.proofUrl,
    this.rating,
    this.review,
    required this.paymentMethod,
    required this.paymentStatus,
    this.paymentProofUrl,
    this.paymentVerifiedAt,
    this.paymentVerifiedBy,
    required this.paymentAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      customerName: map['customer_name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      scheduleAt: map['schedule_at'] as String?,
      volume: map['volume'] as String? ?? '',
      notes: map['notes'] as String?,
      status: OrderStatusExtension.fromString(map['status'] as String?),
      truckId: map['truck_id'] as String?,
      assignedDriverId: map['assigned_driver_id'] as String?,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      accuracy: (map['accuracy'] as num?)?.toDouble(),
      customerLat: (map['customer_lat'] as num?)?.toDouble(),
      customerLng: (map['customer_lng'] as num?)?.toDouble(),
      proofUrl: map['proof_url'] as String?,
      rating: map['rating'] as int?,
      review: map['review'] as String?,
      paymentMethod:
          PaymentMethodExtension.fromString(map['payment_method'] as String?),
      paymentStatus:
          PaymentStatusExtension.fromString(map['payment_status'] as String?),
      paymentProofUrl: map['payment_proof_url'] as String?,
      paymentVerifiedAt: map['payment_verified_at'] as String?,
      paymentVerifiedBy: map['payment_verified_by'] as String?,
      paymentAmount: (map['payment_amount'] as num?)?.toDouble() ?? 0,
      createdAt: map['created_at'] as String? ?? '',
      updatedAt: map['updated_at'] as String? ?? '',
    );
  }
}
