import 'package:flutter/material.dart';

class RoomListPage extends StatelessWidget {
  const RoomListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Select a room that suits your stay.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),

          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.person),
              title: const Text('Single Room'),
              subtitle: const Text('Suitable for one guest'),
              children: const [
                ListTile(
                  title: Text('Single Room'),
                  subtitle: Text('A room designed for individual stays.'),
                ),
              ],
            ),
          ),

          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.people),
              title: const Text('Double Room'),
              subtitle: const Text('Suitable for two guests'),
              children: const [
                ListTile(
                  title: Text('Double Room'),
                  subtitle: Text('A room designed for two guests.'),
                ),
              ],
            ),
          ),

          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.family_restroom),
              title: const Text('Family Room'),
              subtitle: const Text('Suitable for family stays'),
              children: const [
                ListTile(
                  title: Text('Family Room'),
                  subtitle: Text('A room designed for family stays.'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
