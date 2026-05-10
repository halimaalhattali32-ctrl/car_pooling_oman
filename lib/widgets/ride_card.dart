import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ride.dart';
import '../services/distance_service.dart';

class RideCard extends StatelessWidget {
  final Ride ride;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const RideCard({
    super.key,
    required this.ride,
    required this.onDelete,
    required this.onEdit,
  });

  // ================= COST SHARE =================
  double calculateFuelShare(
      double distance, int seats) {
    const costPerKm = 0.1;

    if (seats <= 0) return 0;

    return (distance * costPerKm) / seats;
  }

  // ================= BOOK RIDE =================
  Future<void> bookRide(
      BuildContext context, int seats) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please login first")),
      );
      return;
    }

    try {
      // 🚗 SAFE DISTANCE (NO API)
      final distanceKm =
          DistanceService.getDistanceKm(
        ride.from,
        ride.to,
      );

      final fuelShare =
          calculateFuelShare(distanceKm, seats);

      final totalPrice = fuelShare * seats;

      await supabase.from('bookings').insert({
        'ride_id': ride.id,
        'passenger_id': user.id,
        'seats_booked': seats,
        'distance_km': distanceKm,
        'price_per_seat': fuelShare,
        'total_price': totalPrice,
        'created_at':
            DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Booking Successful 🚗"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // ================= BOOK SHEET =================
  void showBookingSheet(BuildContext context) {
    int seats = 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text(
                    "Select Seats",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [

                      IconButton(
                        onPressed: () {
                          if (seats > 1) {
                            setState(() => seats--);
                          }
                        },
                        icon:
                            const Icon(Icons.remove),
                        color: Colors.red,
                      ),

                      Text(
                        "$seats",
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight:
                                FontWeight.bold),
                      ),

                      IconButton(
                        onPressed: () {
                          setState(() => seats++);
                        },
                        icon:
                            const Icon(Icons.add),
                        color: Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(
                          double.infinity, 45),
                    ),
                    onPressed: () async {
                      await bookRide(
                          context, seats);
                      Navigator.pop(context);
                    },
                    child: const Text(
                        "Confirm Booking"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(10),

      child: Padding(
        padding: const EdgeInsets.all(10),

        child: Column(
          children: [

            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(
                    Icons.directions_car,
                    color: Colors.white),
              ),

              title:
                  Text("${ride.from} → ${ride.to}"),

              subtitle:
                  Text("Seats: ${ride.seats}"),

              trailing: IconButton(
                icon: const Icon(Icons.edit,
                    color: Colors.blue),
                onPressed: onEdit,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green,
                    ),
                    onPressed: () =>
                        showBookingSheet(
                            context),
                    child:
                        const Text("Book Now"),
                  ),
                ),

                const SizedBox(width: 10),

                IconButton(
                  icon: const Icon(Icons.delete,
                      color: Colors.red),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}