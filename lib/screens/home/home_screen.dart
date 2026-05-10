import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import '../../models/ride.dart';
import '../../widgets/custom_drawer.dart';
import '../../widgets/ride_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  List<Ride> rides = [];

  String filter = 'all';

  // ================= SEARCH =================
  String searchFrom = '';
  String searchTo = '';
  DateTime? searchDate;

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

  @override
  void initState() {
    super.initState();
    fetchRides();
  }

  // ================= FETCH RIDES =================
  // ================= FETCH RIDES =================
Future<void> fetchRides() async {
  try {

    final data = await supabase
        .from('rides')
        .select();

    setState(() {
      rides = (data as List)
          .map(
            (e) => Ride.fromMap(
              e as Map<String, dynamic>,
            ),
          )
          .toList();
    });

  } catch (e) {

    debugPrint("FETCH ERROR: $e");

  }
}

  // ================= DELETE =================
  Future<void> deleteRide(String id) async {
    try {
      await supabase
          .from('rides')
          .delete()
          .eq('id', id);

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text("Ride deleted"),
        ),
      );

      fetchRides();
    } catch (e) {
      debugPrint("DELETE ERROR: $e");
    }
  }

  // ================= UPDATE =================
  Future<void> updateRide(Ride ride) async {
    String fromLocation = ride.from;
    String toLocation = ride.to;

    int seats = ride.seats;

    final priceController =
        TextEditingController(
      text: ride.price.toStringAsFixed(2),
    );

    DateTime selectedDateTime = ride.time;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder:
              (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(20),
              ),

              title: const Center(
                child: Text(
                  "Edit Ride",
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              content:
                  SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [

                    // FROM
                    DropdownButtonFormField<
                        String>(
                      value: fromLocation,

                      decoration:
                          InputDecoration(
                        labelText: "From",
                        prefixIcon:
                            const Icon(
                          Icons.location_on,
                        ),
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      15),
                        ),
                      ),

                      items:
                          omanCities.map(
                        (city) {
                          return DropdownMenuItem(
                            value: city,
                            child: Text(
                                city),
                          );
                        },
                      ).toList(),

                      onChanged: (value) {
                        setStateDialog(() {
                          fromLocation =
                              value!;
                        });
                      },
                    ),

                    const SizedBox(
                        height: 15),

                    // TO
                    DropdownButtonFormField<
                        String>(
                      value: toLocation,

                      decoration:
                          InputDecoration(
                        labelText: "To",
                        prefixIcon:
                            const Icon(
                          Icons
                              .location_on_outlined,
                        ),
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      15),
                        ),
                      ),

                      items:
                          omanCities.map(
                        (city) {
                          return DropdownMenuItem(
                            value: city,
                            child: Text(
                                city),
                          );
                        },
                      ).toList(),

                      onChanged: (value) {
                        setStateDialog(() {
                          toLocation =
                              value!;
                        });
                      },
                    ),

                    const SizedBox(
                        height: 15),

                    // SEATS
                    Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),

                      decoration:
                          BoxDecoration(
                        border: Border.all(
                          color:
                              Colors.grey,
                        ),
                        borderRadius:
                            BorderRadius
                                .circular(
                                    15),
                      ),

                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,
                        children: [

                          const Row(
                            children: [
                              Icon(Icons
                                  .event_seat),
                              SizedBox(
                                  width:
                                      10),
                              Text(
                                "Available Seats",
                                style:
                                    TextStyle(
                                  fontSize:
                                      16,
                                ),
                              ),
                            ],
                          ),

                          Row(
                            children: [

                              IconButton(
                                onPressed:
                                    () {
                                  if (seats >
                                      1) {
                                    setStateDialog(
                                        () {
                                      seats--;
                                    });
                                  }
                                },
                                icon:
                                    const Icon(
                                  Icons
                                      .remove_circle,
                                ),
                                color:
                                    Colors.red,
                              ),

                              Text(
                                seats
                                    .toString(),
                                style:
                                    const TextStyle(
                                  fontSize:
                                      18,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),

                              IconButton(
                                onPressed:
                                    () {
                                  setStateDialog(
                                      () {
                                    seats++;
                                  });
                                },
                                icon:
                                    const Icon(
                                  Icons
                                      .add_circle,
                                ),
                                color:
                                    Colors
                                        .green,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                        height: 15),

                    // PRICE
                    TextField(
                      controller:
                          priceController,

                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),

                      decoration:
                          InputDecoration(
                        labelText:
                            "Price per Seat (OMR)",
                        prefixIcon:
                            const Icon(
                          Icons.money,
                        ),
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      15),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    // DATE TIME
                    SizedBox(
                      width:
                          double.infinity,
                      height: 50,

                      child:
                          ElevatedButton.icon(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              Colors.orange,
                        ),

                        onPressed:
                            () async {

                          final date =
                              await showDatePicker(
                            context:
                                context,
                            initialDate:
                                selectedDateTime,
                            firstDate:
                                DateTime.now(),
                            lastDate:
                                DateTime(
                                    2100),
                          );

                          if (date ==
                              null) return;

                          final time =
                              await showTimePicker(
                            context:
                                context,
                            initialTime:
                                TimeOfDay(
                              hour:
                                  selectedDateTime
                                      .hour,
                              minute:
                                  selectedDateTime
                                      .minute,
                            ),
                          );

                          if (time ==
                              null) return;

                          setStateDialog(
                              () {
                            selectedDateTime =
                                DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        },

                        icon: const Icon(
                          Icons
                              .calendar_month,
                          color:
                              Colors.white,
                        ),

                        label: const Text(
                          "Pick Date & Time",
                          style:
                              TextStyle(
                            color: Colors
                                .white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    Container(
                      padding:
                          const EdgeInsets
                              .all(12),

                      decoration:
                          BoxDecoration(
                        color: Colors
                            .green
                            .shade50,
                        borderRadius:
                            BorderRadius
                                .circular(
                                    12),
                      ),

                      child: Text(
                        DateFormat(
                          'dd MMM yyyy - hh:mm a',
                        ).format(
                            selectedDateTime),

                        style:
                            const TextStyle(
                          color:
                              Colors.green,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () =>
                      Navigator.pop(
                          context),
                  child:
                      const Text("Cancel"),
                ),

                ElevatedButton(
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        Colors.green,
                  ),

                  onPressed: () async {

                    await supabase
                        .from('rides')
                        .update({
                      'from_location':
                          fromLocation,
                      'to_location':
                          toLocation,
                      'available_seats':
                          seats,
                      'price_per_seat':
                          double.tryParse(
                                priceController
                                    .text,
                              ) ??
                              0.0,
                      'ride_time':
                          selectedDateTime
                              .toIso8601String(),
                    }).eq(
                            'id',
                            ride.id);

                    Navigator.pop(
                        context);

                    fetchRides();

                    ScaffoldMessenger.of(
                            context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Ride Updated ✅",
                        ),
                      ),
                    );
                  },

                  child: const Text(
                    "Save",
                    style: TextStyle(
                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= FILTER =================
  List<Ride> get filtered {
    List<Ride> result = rides;

    // TIME FILTER
    if (filter != 'all') {
      result = result.where((r) {
        final hour = r.time.hour;

        if (filter == 'morning') {
          return hour < 12;
        }

        if (filter == 'evening') {
          return hour >= 12;
        }

        return true;
      }).toList();
    }

    // FROM FILTER
    if (searchFrom.isNotEmpty) {
      result = result.where((r) {
        return r.from
            .toLowerCase()
            .contains(
              searchFrom.toLowerCase(),
            );
      }).toList();
    }

    // TO FILTER
    if (searchTo.isNotEmpty) {
      result = result.where((r) {
        return r.to
            .toLowerCase()
            .contains(
              searchTo.toLowerCase(),
            );
      }).toList();
    }

    // DATE FILTER
    if (searchDate != null) {
      result = result.where((r) {
        return r.time.year ==
                searchDate!.year &&
            r.time.month ==
                searchDate!.month &&
            r.time.day ==
                searchDate!.day;
      }).toList();
    }

    return result;
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),

      appBar: AppBar(
        title:
            const Text("Car Pooling Oman"),
        backgroundColor:
            Colors.green,

        actions: [

          // SEARCH
          IconButton(
            icon:
                const Icon(Icons.search),

            onPressed: () async {

              DateTime? tempDate =
                  searchDate;

              String tempFrom =
                  searchFrom;

              String tempTo =
                  searchTo;

              await showDialog(
                context: context,

                builder: (context) {
                  return StatefulBuilder(
                    builder:
                        (context,
                            setStateDialog) {
                      return AlertDialog(

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                                  20),
                        ),

                        title: const Text(
                          "Search Ride",
                        ),

                        content:
                            SingleChildScrollView(
                          child: Column(
                            mainAxisSize:
                                MainAxisSize.min,

                            children: [

                              // FROM
                              DropdownButtonFormField<
                                  String>(
                                value: tempFrom
                                        .isEmpty
                                    ? null
                                    : tempFrom,

                                decoration:
                                    InputDecoration(
                                  labelText:
                                      "From",

                                  prefixIcon:
                                      const Icon(
                                    Icons
                                        .location_on,
                                  ),

                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            15),
                                  ),
                                ),

                                items:
                                    omanCities
                                        .map(
                                  (city) {
                                    return DropdownMenuItem(
                                      value:
                                          city,
                                      child:
                                          Text(
                                        city,
                                      ),
                                    );
                                  },
                                ).toList(),

                                onChanged:
                                    (value) {
                                  setStateDialog(
                                      () {
                                    tempFrom =
                                        value!;
                                  });
                                },
                              ),

                              const SizedBox(
                                  height:
                                      15),

                              // TO
                              DropdownButtonFormField<
                                  String>(
                                value: tempTo
                                        .isEmpty
                                    ? null
                                    : tempTo,

                                decoration:
                                    InputDecoration(
                                  labelText:
                                      "To",

                                  prefixIcon:
                                      const Icon(
                                    Icons
                                        .location_on_outlined,
                                  ),

                                  border:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            15),
                                  ),
                                ),

                                items:
                                    omanCities
                                        .map(
                                  (city) {
                                    return DropdownMenuItem(
                                      value:
                                          city,
                                      child:
                                          Text(
                                        city,
                                      ),
                                    );
                                  },
                                ).toList(),

                                onChanged:
                                    (value) {
                                  setStateDialog(
                                      () {
                                    tempTo =
                                        value!;
                                  });
                                },
                              ),

                              const SizedBox(
                                  height:
                                      15),

                              // DATE
                              SizedBox(
                                width:
                                    double.infinity,

                                child:
                                    ElevatedButton.icon(
                                  style:
                                      ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.orange,
                                  ),

                                  onPressed:
                                      () async {

                                    final picked =
                                        await showDatePicker(
                                      context:
                                          context,
                                      initialDate:
                                          DateTime.now(),
                                      firstDate:
                                          DateTime.now(),
                                      lastDate:
                                          DateTime(
                                              2100),
                                    );

                                    if (picked !=
                                        null) {
                                      setStateDialog(
                                          () {
                                        tempDate =
                                            picked;
                                      });
                                    }
                                  },

                                  icon:
                                      const Icon(
                                    Icons
                                        .calendar_month,
                                    color: Colors
                                        .white,
                                  ),

                                  label: Text(
                                    tempDate ==
                                            null
                                        ? "Select Date"
                                        : DateFormat(
                                            'dd MMM yyyy',
                                          ).format(
                                            tempDate!,
                                          ),

                                    style:
                                        const TextStyle(
                                      color: Colors
                                          .white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        actions: [

                          TextButton(
                            onPressed: () {
                              Navigator.pop(
                                  context);
                            },

                            child:
                                const Text(
                              "Cancel",
                            ),
                          ),

                          TextButton(
                            onPressed: () {

                              setState(() {
                                searchFrom =
                                    '';
                                searchTo =
                                    '';
                                searchDate =
                                    null;
                              });

                              Navigator.pop(
                                  context);
                            },

                            child:
                                const Text(
                              "Clear",
                            ),
                          ),

                          ElevatedButton(
                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.green,
                            ),

                            onPressed: () {

                              setState(() {
                                searchFrom =
                                    tempFrom;

                                searchTo =
                                    tempTo;

                                searchDate =
                                    tempDate;
                              });

                              Navigator.pop(
                                  context);
                            },

                            child:
                                const Text(
                              "Search",
                              style:
                                  TextStyle(
                                color: Colors
                                    .white,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [

          // FILTER BUTTONS
          Padding(
            padding:
                const EdgeInsets.all(10),

            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceAround,

              children: [
                filterButton(
                    "All", "all"),
                filterButton(
                    "Morning",
                    "morning"),
                filterButton(
                    "Evening",
                    "evening"),
              ],
            ),
          ),

          // RIDES LIST
          Expanded(
            child: RefreshIndicator(
              onRefresh:
                  fetchRides,

              child:
                  filtered.isEmpty
                      ? const Center(
                          child: Text(
                            "No rides available",
                          ),
                        )
                      : ListView.builder(
                          itemCount:
                              filtered
                                  .length,

                          itemBuilder:
                              (context, i) {

                            final ride =
                                filtered[i];

                            return RideCard(
                              ride: ride,
                              onDelete: () =>
                                  deleteRide(
                                      ride.id),
                              onEdit: () =>
                                  updateRide(
                                      ride),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton
              .extended(
        onPressed: () async {

          await Navigator.pushNamed(
            context,
            '/offer',
          );

          fetchRides();
        },

        label:
            const Text("Offer Ride"),

        icon:
            const Icon(Icons.add),

        backgroundColor:
            Colors.green,
      ),
    );
  }

  // ================= FILTER BUTTON =================
  Widget filterButton(
    String title,
    String value,
  ) {
    final isSelected =
        filter == value;

    return ElevatedButton(
      style:
          ElevatedButton.styleFrom(
        backgroundColor:
            isSelected
                ? Colors.green
                : Colors.grey,
      ),

      onPressed: () {
        setState(() {
          filter = value;
        });
      },

      child: Text(title),
    );
  }
}