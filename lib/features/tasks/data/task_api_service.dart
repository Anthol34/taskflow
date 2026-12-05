import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../domain/task.dart';

class TaskApiResponse {
  const TaskApiResponse({required this.tasks, required this.statusCode});

  final List<Task> tasks;
  final int statusCode;
}

class TaskApiService {
  TaskApiService({Dio? dio, String? baseUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl ?? 'https://jsonplaceholder.typicode.com',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          );

  final Dio _dio;

  Future<TaskApiResponse> getTasks({int limit = 10}) async {
    try {
      final response = await _dio.get(
        '/todos',
        queryParameters: {'_limit': limit},
      );

      debugPrint('TaskApiService: GET /todos -> Status ${response.statusCode}');

      final data = response.data;
      if (data is! List<dynamic>) {
        throw const FormatException('Formato de listado inválido.');
      }

      final tasks = data
          .map((item) => Task.fromJson(item as Map<String, dynamic>))
          .toList();
      return TaskApiResponse(
        tasks: tasks,
        statusCode: response.statusCode ?? 200,
      );
    } on DioException catch (e) {
      debugPrint(
        'TaskApiService Error (GET): ${e.type} · ${e.response?.statusCode} · ${e.message}',
      );
      rethrow;
    }
  }

  Future<Task> createTask(String title, {int userId = 1}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/todos',
        data: {'title': title, 'completed': false, 'userId': userId},
      );
      debugPrint(
        'TaskApiService: POST /todos -> Status ${response.statusCode}',
      );
      final json = response.data;
      if (json == null) {
        throw const FormatException('Respuesta vacía al crear la tarea.');
      }
      return Task.fromJson(json);
    } on DioException catch (e) {
      debugPrint(
        'TaskApiService Error (POST): ${e.type} · ${e.response?.statusCode} · ${e.message}',
      );
      rethrow;
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      final response = await _dio.patch(
        '/todos/${task.id}',
        data: {'title': task.title, 'completed': task.isCompleted},
      );
      debugPrint(
        'TaskApiService: PATCH /todos/${task.id} -> Status ${response.statusCode}',
      );
    } on DioException catch (e) {
      debugPrint(
        'TaskApiService Error (PATCH): ${e.type} · ${e.response?.statusCode} · ${e.message}',
      );
      rethrow;
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      final response = await _dio.delete('/todos/$id');
      debugPrint(
        'TaskApiService: DELETE /todos/$id -> Status ${response.statusCode}',
      );
    } on DioException catch (e) {
      debugPrint(
        'TaskApiService Error (DELETE): ${e.type} · ${e.response?.statusCode} · ${e.message}',
      );
      rethrow;
    }
  }

  Future<Task> getTaskById(int id) async {
    try {
      final response = await _dio.get('/todos/$id');
      debugPrint(
        'TaskApiService: GET /todos/$id -> Status ${response.statusCode}',
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Formato de tarea inválido.');
      }
      return Task.fromJson(data);
    } on DioException catch (e) {
      debugPrint(
        'TaskApiService Error (GET/$id): ${e.type} · ${e.response?.statusCode} · ${e.message}',
      );
      rethrow;
    }
  }
}
