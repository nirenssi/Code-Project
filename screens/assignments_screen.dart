import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/assignment.dart';
import '../providers/assignment_provider.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  Future<void> _addAssignment(BuildContext context) async {
    final titleController = TextEditingController();
    final hoursController = TextEditingController(text: '2');
    DateTime dueDate = DateTime.now().add(const Duration(days: 7));
    int difficulty = 2;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Assignment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Assignment name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Estimated hours'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due date'),
                  subtitle: Text('${dueDate.month}/${dueDate.day}/${dueDate.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: dueDate,
                    );
                    if (picked != null) setDialogState(() => dueDate = picked);
                  },
                ),
                DropdownButtonFormField<int>(
                  value: difficulty,
                  decoration: const InputDecoration(labelText: 'Difficulty'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Easy')),
                    DropdownMenuItem(value: 2, child: Text('Medium')),
                    DropdownMenuItem(value: 3, child: Text('Hard')),
                  ],
                  onChanged: (value) => setDialogState(() => difficulty = value ?? 2),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final hours = double.tryParse(hoursController.text.trim()) ?? 0;
                if (title.isEmpty || hours <= 0) return;
                await context.read<AssignmentProvider>().add(
                      Assignment(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: title,
                        dueDate: dueDate,
                        difficulty: difficulty,
                        estimatedHours: hours,
                      ),
                    );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    hoursController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assignments = context.watch<AssignmentProvider>().assignments;

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addAssignment(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: assignments.isEmpty
          ? const Center(child: Text('No assignments saved.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: assignments.length,
              itemBuilder: (context, index) {
                final a = assignments[index];
                final difficulty = ['Easy', 'Medium', 'Hard'][a.difficulty - 1];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(a.title),
                    subtitle: Text(
                      'Due ${a.dueDate.month}/${a.dueDate.day}/${a.dueDate.year} • '
                      '$difficulty • ${a.estimatedHours} hrs',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => context.read<AssignmentProvider>().remove(a.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
