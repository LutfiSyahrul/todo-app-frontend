import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';
import '../config/app_constants.dart';

class ApiService {
  static String? token; // Kept for compatibility with AuthProvider
  late Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }

  // Helper method to retrieve authorization headers dynamically from SharedPreferences
  Future<Options> _getOptions() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token') ?? ApiService.token;
    return Options(
      headers: {
        if (savedToken != null) 'Authorization': 'Bearer $savedToken',
      },
    );
  }

  // AUTH ENDPOINTS
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Register failed';
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Login failed';
    }
  }

  Future<UserModel> getProfile() async {
    try {
      final options = await _getOptions();
      final response = await _dio.get(
        '/auth/profile',
        options: options,
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Failed to get profile';
    }
  }

  // TASK ENDPOINTS
  Future<List<TaskModel>> getAllTasks({
    String? status,
    String? priority,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (status != null) params['status'] = status;
      if (priority != null) params['priority'] = priority;

      final options = await _getOptions();
      final response = await _dio.get(
        '/tasks',
        queryParameters: params,
        options: options,
      );

      final tasks = (response.data as List)
          .map((task) => TaskModel.fromJson(task))
          .toList();
      return tasks;
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Failed to fetch tasks';
    }
  }

  Future<TaskModel> createTask({
    required String title,
    String? description,
    String? priority,
    DateTime? dueDate,
  }) async {
    try {
      final options = await _getOptions();
      final response = await _dio.post(
        '/tasks',
        data: {
          'title': title,
          'description': description,
          'priority': priority ?? 'medium',
          'dueDate': dueDate?.toIso8601String(),
        },
        options: options,
      );
      return TaskModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Failed to create task';
    }
  }

  Future<TaskModel> updateTask({
    required int id,
    required String title,
    String? description,
    String? priority,
    DateTime? dueDate,
  }) async {
    try {
      final options = await _getOptions();
      final response = await _dio.put(
        '/tasks/$id',
        data: {
          'title': title,
          'description': description,
          'priority': priority,
          'dueDate': dueDate?.toIso8601String(),
        },
        options: options,
      );
      return TaskModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Failed to update task';
    }
  }

  Future<TaskModel> toggleTaskStatus(int taskId) async {
    try {
      final options = await _getOptions();
      final response = await _dio.patch(
        '/tasks/$taskId/toggle',
        options: options,
      );
      return TaskModel.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Failed to toggle task';
    }
  }

  Future<void> deleteTask(int taskId) async {
    try {
      final options = await _getOptions();
      await _dio.delete(
        '/tasks/$taskId',
        options: options,
      );
    } on DioException catch (e) {
      throw e.response?.data['error'] ?? 'Failed to delete task';
    }
  }
}