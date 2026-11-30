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

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        final tasks = data
            .map((item) => Task.fromJson(item as Map<String, dynamic>))
            .toList();
        return TaskApiResponse(
          tasks: tasks,
          statusCode: response.statusCode ?? 200,
        );
      } else {
        throw Exception('Error del servidor: Código ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('TaskApiService Error: ${e.message}');
      throw Exception('Fallo en la conexión: ${e.message}');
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
      debugPrint('TaskApiService Error (POST): ${e.message}');
      throw Exception('Fallo al crear la tarea: ${e.message}');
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
      debugPrint('TaskApiService Error (PATCH): ${e.message}');
      throw Exception('Fallo al actualizar la tarea: ${e.message}');
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      final response = await _dio.delete('/todos/$id');
      debugPrint(
        'TaskApiService: DELETE /todos/$id -> Status ${response.statusCode}',
      );
    } on DioException catch (e) {
      debugPrint('TaskApiService Error (DELETE): ${e.message}');
      throw Exception('Fallo al eliminar la tarea: ${e.message}');
    }
  }

  Future<Task> getTaskById(int id) async {
    try {
      final response = await _dio.get('/todos/$id');
      debugPrint(
        'TaskApiService: GET /todos/$id -> Status ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        return Task.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception(
          'Error al obtener la tarea $id: Código ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      debugPrint('TaskApiService Error: ${e.message}');
      throw Exception('Fallo en la conexión: ${e.message}');
    }
  }
}
