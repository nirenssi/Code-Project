import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CircleAvatar(
            radius: 36,
            child: Icon(Icons.person, size: 36),
          ),
          const SizedBox(height: 16),
          Text('Student Profile',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Local data storage'),
              subtitle: Text('Assignments are saved on this device using Hive.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.auto_awesome),
              title: Text('AI feature'),
              subtitle: Text('AI generates study schedules from your assignment information.'),
            ),
          ),
        ],
      ),
    );
  }
}
