import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RideDetailsScreen extends StatelessWidget {
  const RideDetailsScreen({super.key});

  Future<void> bookRide(BuildContext context, String rideId) async {
    final user = Supabase.instance.client.auth.currentUser;

    await Supabase.instance.client.from('bookings').insert({
      'ride_id': rideId,
      'passenger_id': user!.id,
      'seats_booked': 1,
      'price_per_seat': 2,
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Booked!")));
  }

  @override
  Widget build(BuildContext context) {
    final rideId = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(title: const Text("Ride Details")),
      body: Center(
        child: ElevatedButton(
          onPressed: () => bookRide(context, rideId),
          child: const Text("Book Seat"),
        ),
      ),
    );
  }
}