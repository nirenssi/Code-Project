import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/assignment_provider.dart';
import 'assignments_screen.dart';
import 'schedule_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssignmentProvider>();
    final upcoming = provider.assignments.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('AI Study Planner')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Plan smarter, study with less stress',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('${provider.assignments.length} assignment(s) saved locally.'),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: provider.assignments.isEmpty
                        ? null
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ScheduleScreen()),
                            ),
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate AI Study Schedule'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Upcoming Assignments',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No assignments yet. Add your first assignment to get started.'),
              ),
            )
          else
            ...upcoming.map((a) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_outlined),
                    title: Text(a.title),
                    subtitle: Text('Due: ${a.dueDate.month}/${a.dueDate.day}/${a.dueDate.year}'),
                  ),
                )),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AssignmentsScreen()),
            ),
            icon: const Icon(Icons.add_task),
            label: const Text('Manage Assignments'),
          ),
        ],
      ),
    );
  }
}
