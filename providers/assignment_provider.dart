import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/assignment.dart';

class AssignmentProvider extends ChangeNotifier {
  static const String boxName = 'assignments';
  final List<Assignment> _assignments = [];

  List<Assignment> get assignments => List.unmodifiable(_assignments);

  Future<void> load() async {
    final box = await Hive.openBox<String>(boxName);
    _assignments
      ..clear()
      ..addAll(box.values.map((value) =>
          Assignment.fromMap(jsonDecode(value) as Map<String, dynamic>)));
    _assignments.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    notifyListeners();
  }

  Future<void> add(Assignment assignment) async {
    final box = await Hive.openBox<String>(boxName);
    await box.put(assignment.id, jsonEncode(assignment.toMap()));
    _assignments.add(assignment);
    _assignments.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    notifyListeners();
  }

  Future<void> remove(String id) async {
    final box = await Hive.openBox<String>(boxName);
    await box.delete(id);
    _assignments.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  double get totalHours =>
      _assignments.fold(0, (sum, item) => sum + item.estimatedHours);
}
