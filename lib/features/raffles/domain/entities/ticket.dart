import 'package:raffle/core/db/app_database.dart';

class Ticket {
  final int? id;
  final int raffleId;
  final int number;
  final String status;
  final String? buyerName;
  final String? buyerContact;

  /// Cuándo se reservó, si está reservado. Lo pone la base al pasar a
  /// `reserved`; `null` en las reservas anteriores a esa columna.
  final DateTime? reservedAt;

  Ticket({
    this.id, // era required
    required this.raffleId,
    required this.number,
    required this.status,
    this.buyerName,
    this.buyerContact,
    this.reservedAt,
  });

  factory Ticket.fromMap(Map<String, dynamic> map) {
    return Ticket(
      id: map['id'],
      raffleId: map['raffle_id'],
      number: map['number'],
      status: map['status'],
      buyerName: map['buyer_name'],
      buyerContact: map['buyer_contact'],
      reservedAt: parseDbDateOrNull(map['reserved_at']),
    );
  }

  Ticket copyWith({
    int? id,
    int? raffleId,
    int? number,
    String? status,
    String? buyerName,
    String? buyerContact,
    DateTime? reservedAt,
  }) {
    return Ticket(
      id: id ?? this.id,
      raffleId: raffleId ?? this.raffleId,
      number: number ?? this.number,
      status: status ?? this.status,
      buyerName: buyerName ?? this.buyerName,
      buyerContact: buyerContact ?? this.buyerContact,
      reservedAt: reservedAt ?? this.reservedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'raffle_id': raffleId,
      'number': number,
      'status': status,
      'buyer_name': buyerName,
      'buyer_contact': buyerContact,
      'reserved_at': reservedAt?.toDbString(),
    };
  }
}
