import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key});

  @override
  State<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends State<OfferRideScreen> {
  // ================= CONTROLLERS =================
  final priceController = TextEditingController(text: "0.00");

  // ================= DROPDOWN VALUES =================
  final List<String> omanCities = [
    "Muscat",
    "Sohar",
    "Salalah",
    "Nizwa",
    "Sur",
    "Rustaq",
    "Barka",
    "Ibri",
    "Khasab",
    "Duqm",
    "Alhamra",
    "Bahla",
  ];

  String? fromLocation;
  String? toLocation;

  // ================= SEATS =================
  int seats = 1;

  // ================= DATE & TIME =================
  DateTime? selectedDateTime;

  bool isLoading = false;

  // ================= PICK DATE & TIME =================
  Future<void> pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return;

    setState(() {
      selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  // ================= CREATE RIDE =================
  Future<void> createRide() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    if (fromLocation == null ||
        toLocation == null ||
        selectedDateTime == null ||
        priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    if (fromLocation == toLocation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("From and To cannot be the same"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await Supabase.instance.client.from('rides').insert({
        'driver_id': user.id,
        'from_location': fromLocation,
        'to_location': toLocation,
        'available_seats': seats,
        'price_per_seat':
            double.tryParse(priceController.text) ?? 0.0,
        'ride_time': selectedDateTime!.toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ride Posted Successfully ✅"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  // ================= DISPOSE =================
  @override
  void dispose() {
    priceController.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Offer Ride"),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // CAR ICON
            const Icon(
              Icons.directions_car,
              size: 90,
              color: Colors.green,
            ),

            const SizedBox(height: 25),

            // ================= FROM =================
            DropdownButtonFormField<String>(
              value: fromLocation,
              decoration: InputDecoration(
                labelText: "From",
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              items: omanCities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  fromLocation = value;
                });
              },
            ),

            const SizedBox(height: 15),

            // ================= TO =================
            DropdownButtonFormField<String>(
              value: toLocation,
              decoration: InputDecoration(
                labelText: "To",
                prefixIcon: const Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              items: omanCities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  toLocation = value;
                });
              },
            ),

            const SizedBox(height: 15),

            // ================= SEATS =================
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(15),
              ),

              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [

                  const Row(
                    children: [
                      Icon(Icons.event_seat),
                      SizedBox(width: 10),
                      Text(
                        "Available Seats",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),

                  Row(
                    children: [

                      IconButton(
                        onPressed: () {
                          if (seats > 1) {
                            setState(() {
                              seats--;
                            });
                          }
                        },
                        icon: const Icon(Icons.remove_circle),
                        color: Colors.red,
                      ),

                      Text(
                        seats.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          setState(() {
                            seats++;
                          });
                        },
                        icon: const Icon(Icons.add_circle),
                        color: Colors.green,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // ================= PRICE =================
            TextField(
              controller: priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),

              decoration: InputDecoration(
                labelText: "Price per Seat (OMR)",
                hintText: "0.00",
                prefixIcon: const Icon(Icons.money),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= DATE & TIME =================
            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                ),

                onPressed: pickDateTime,

                icon: const Icon(
                  Icons.calendar_month,
                  color: Colors.white,
                ),

                label: const Text(
                  "Pick Date & Time",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // SHOW SELECTED DATE
            if (selectedDateTime != null)
              Container(
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Text(
                  DateFormat(
                    'dd MMM yyyy - hh:mm a',
                  ).format(selectedDateTime!),

                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const SizedBox(height: 30),

            // ================= POST BUTTON =================
            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                ),

                onPressed:
                    isLoading ? null : createRide,

                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        "Post Ride",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}