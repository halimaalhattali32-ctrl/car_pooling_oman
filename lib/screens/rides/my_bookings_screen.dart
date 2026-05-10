import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import '../../widgets/custom_drawer.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() =>
      _MyBookingsScreenState();
}

class _MyBookingsScreenState
    extends State<MyBookingsScreen> {
  List bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  // ================= FETCH =================
  Future<void> fetchBookings() async {
    final user =
        Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    final data = await Supabase.instance.client
        .from('bookings')
        .select('*, rides(from_location,to_location)')
        .eq('passenger_id', user.id)
        .order('created_at', ascending: false);

    setState(() {
      bookings = data;
      isLoading = false;
    });
  }

  // ================= DELETE =================
  Future<void> deleteBooking(String id) async {
    await Supabase.instance.client
        .from('bookings')
        .delete()
        .eq('id', id);

    fetchBookings();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Booking Deleted 🚗"),
        backgroundColor: Colors.red,
      ),
    );
  }

  // ================= SAFE DOUBLE =================
  double safeDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }

  // ================= COST SHARE =================
  double calculateShare(double distance, int seats) {
    const costPerKm = 0.1;
    if (seats <= 0) return 0;
    return (distance * costPerKm) / seats;
  }

  // ================= UPDATE BOOKING =================
  void showUpdateDialog(Map booking) {
    int seats = booking['seats_booked'] ?? 1;
    final distance =
        safeDouble(booking['distance_km']);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final newShare =
                calculateShare(distance, seats);

            return AlertDialog(
              title: const Text("Update Booking"),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text("Seats"),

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
                        icon: const Icon(Icons.remove),
                      ),

                      Text(
                        "$seats",
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold),
                      ),

                      IconButton(
                        onPressed: () {
                          setState(() => seats++);
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),

                    child: Text(
                      "New Fuel Share: "
                      "${newShare.toStringAsFixed(2)} OMR",
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              actions: [

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),

                  onPressed: () async {
                    final updatedShare =
                        calculateShare(distance, seats);

                    await Supabase.instance.client
                        .from('bookings')
                        .update({
                      'seats_booked': seats,
                      'price_per_seat': updatedShare,
                      'total_price':
                          updatedShare * seats,
                    }).eq('id', booking['id']);

                    Navigator.pop(context);
                    fetchBookings();
                  },

                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= DATE =================
  String formatDate(dynamic date) {
    try {
      if (date == null) return "Unknown";
      return DateFormat(
        'EEEE, dd MMM yyyy — hh:mm a',
      ).format(DateTime.parse(date));
    } catch (_) {
      return "Invalid date";
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),

      appBar: AppBar(
        title: const Text("My Bookings"),
        backgroundColor: Colors.green,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())

          : ListView.builder(
              itemCount: bookings.length,

              itemBuilder: (context, i) {
                final b = bookings[i];
                final ride = b['rides'];

                final from =
                    ride?['from_location'] ?? "Unknown";
                final to =
                    ride?['to_location'] ?? "Unknown";

                return Card(
                  margin: const EdgeInsets.all(10),

                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Text(
                          "$from → $to",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "Seats: ${b['seats_booked'] ?? 0}",
                        ),

                        Text(
                          "Distance: ${safeDouble(b['distance_km']).toStringAsFixed(1)} km",
                        ),

                        Text(
                          "Fuel Share: ${safeDouble(b['price_per_seat']).toStringAsFixed(2)} OMR",
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "Booked on: ${formatDate(b['created_at'])}",
                          style: const TextStyle(
                              color: Colors.grey),
                        ),

                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.end,

                          children: [

                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                              ),
                              onPressed: () =>
                                  showUpdateDialog(b),
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  deleteBooking(b['id']),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}