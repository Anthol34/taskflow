import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/user_preferences.dart';
import '../features/tasks/data/task_repository.dart';
import '../features/tasks/presentation/tasks_view_model.dart';
import 'router.dart';

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserPreferencesController>(
          create: (_) => UserPreferencesController(
            UserPreferences(SharedPreferencesAsync()),
          )..load(),
        ),
        Provider<TaskApiService>(create: (_) => TaskApiService()),
        Provider<TaskRepository>(
          create: (context) =>
              RemoteTaskRepository(apiService: context.read<TaskApiService>()),
        ),
        ChangeNotifierProvider<TasksViewModel>(
          create: (context) =>
              TasksViewModel(repository: context.read<TaskRepository>()),
        ),
      ],
      child: Builder(
        builder: (context) {
          final isDarkMode = context.select<UserPreferencesController, bool>(
            (prefs) => prefs.isDarkMode,
          );
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: AppConstants.appTitle,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.indigo,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
