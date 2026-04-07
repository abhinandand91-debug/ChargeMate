// lib/data/models/booking_model.dart

class BookingModel {
  final String id;
  final String userId;
  final String chargerId;
  final String chargerName;
  final String chargerAddress;
  final String hostId;
  final DateTime startTime;
  final DateTime endTime;
  final double pricePerHour;
  final double totalAmount;
  final BookingStatus status;
  final String? paymentId;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.chargerId,
    required this.chargerName,
    required this.chargerAddress,
    required this.hostId,
    required this.startTime,
    required this.endTime,
    required this.pricePerHour,
    required this.totalAmount,
    this.status = BookingStatus.pending,
    this.paymentId,
  });

  Duration get duration => endTime.difference(startTime);
  int get durationHours => duration.inHours;

  BookingModel copyWith({
    String? id,
    BookingStatus? status,
    String? paymentId,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId,
      chargerId: chargerId,
      chargerName: chargerName,
      chargerAddress: chargerAddress,
      hostId: hostId,
      startTime: startTime,
      endTime: endTime,
      pricePerHour: pricePerHour,
      totalAmount: totalAmount,
      status: status ?? this.status,
      paymentId: paymentId ?? this.paymentId,
    );
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      chargerId: map['chargerId'] ?? '',
      chargerName: map['chargerName'] ?? '',
      chargerAddress: map['chargerAddress'] ?? '',
      hostId: map['hostId'] ?? '',
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      pricePerHour: (map['pricePerHour'] as num).toDouble(),
      totalAmount: (map['totalAmount'] as num).toDouble(),
      status: BookingStatus.values.firstWhere(
        (s) => s.name == (map['status'] ?? 'pending'),
        orElse: () => BookingStatus.pending,
      ),
      paymentId: map['paymentId'],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'chargerId': chargerId,
        'chargerName': chargerName,
        'chargerAddress': chargerAddress,
        'hostId': hostId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'pricePerHour': pricePerHour,
        'totalAmount': totalAmount,
        'status': status.name,
        'paymentId': paymentId,
      };
}

enum BookingStatus { pending, confirmed, active, completed, cancelled }

extension BookingStatusExt on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.active:
        return 'Charging';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}
