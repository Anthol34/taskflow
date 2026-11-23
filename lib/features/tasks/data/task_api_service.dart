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
