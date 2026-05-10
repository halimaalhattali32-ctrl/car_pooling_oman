import 'package:flutter/material.dart';

class CategoryTabs extends StatelessWidget {
  final Function(String) onChanged;

  const CategoryTabs({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TabBar(
      indicatorColor: Colors.white,
      tabs: const [
        Tab(icon: Icon(Icons.apps), text: "All"),
        Tab(icon: Icon(Icons.wb_sunny), text: "Morning"),
        Tab(icon: Icon(Icons.nights_stay), text: "Evening"),
      ],
      onTap: (index) {
        final filters = ['all', 'morning', 'evening'];
        onChanged(filters[index]);
      },
    );
  }
}