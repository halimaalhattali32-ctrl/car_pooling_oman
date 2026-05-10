class Ride {
  final String id;
  final String from;
  final String to;
  final DateTime time;
  final int seats;
  final double price;

  Ride({
    required this.id,
    required this.from,
    required this.to,
    required this.time,
    required this.seats,
    required this.price,
  });

  factory Ride.fromMap(Map<String, dynamic> map) {
    return Ride(
      id: map['id'],
      from: map['from_location'],
      to: map['to_location'],
      time: DateTime.parse(map['ride_time']),
      seats: map['available_seats'],
      price: (map['price_per_seat'] as num).toDouble(),
    );
  }
}