import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<TaskModel> get tasks => _tasks;
  List<TaskModel> get pendingTasks => 
    _tasks.where((t) => t.status == 'pending').toList();
  List<TaskModel> get completedTasks => 
    _tasks.where((t) => t.status == 'completed').toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchTasks({String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _apiService.getAllTasks(status: status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask({
    required String title,
    String? description,
    String? priority,
    DateTime? dueDate,
  }) async {
    try {
      final newTask = await _apiService.createTask(
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
      );
      _tasks.insert(0, newTask);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTask({
    required int id,
    required String title,
    String? description,
    String? priority,
    DateTime? dueDate,
  }) async {
    try {
      final updatedTask = await _apiService.updateTask(
        id: id,
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
      );

      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleTask(int taskId) async {
    try {
      final updatedTask = await _apiService.toggleTaskStatus(taskId);

      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTask(int taskId) async {
    try {
      await _apiService.deleteTask(taskId);
      _tasks.removeWhere((t) => t.id == taskId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}