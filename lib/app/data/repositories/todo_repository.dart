import '../models/todo_model.dart';
import '../providers/api_provider.dart';

class TodoRepository {
  final ApiProvider apiProvider;

  TodoRepository({required this.apiProvider});

  /// Mengambil daftar todo dari backend dengan filter
  Future<List<TodoModel>> getTodos({
    String? status,
    String? priority,
    String? search,
  }) async {
    final response = await apiProvider.getTodos(
      status: status,
      priority: priority,
      search: search,
    );

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }

    final dynamic data = response.body['data'];
    if (data is List) {
      return data
          .map((item) => TodoModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    }
    return [];
  }

  /// Membuat todo baru di backend
  Future<TodoModel> createTodo({
    required String title,
    String description = '',
    String priority = 'medium',
  }) async {
    final response = await apiProvider.postTodo({
      'title': title.trim(),
      'description': description.trim(),
      'priority': priority,
      'isCompleted': false,
    });

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }

    return TodoModel.fromJson(Map<String, dynamic>.from(response.body['data']));
  }

  /// Update data todo di backend
  Future<TodoModel> updateTodo({
    required String id,
    required String title,
    String description = '',
    String priority = 'medium',
    required bool isCompleted,
  }) async {
    final response = await apiProvider.putTodo(id, {
      'title': title.trim(),
      'description': description.trim(),
      'priority': priority,
      'isCompleted': isCompleted,
    });

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }

    return TodoModel.fromJson(Map<String, dynamic>.from(response.body['data']));
  }

  /// Toggle status selesai todo di backend
  Future<TodoModel> toggleTodo(String id) async {
    final response = await apiProvider.patchToggleTodo(id);

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }

    return TodoModel.fromJson(Map<String, dynamic>.from(response.body['data']));
  }

  /// Hapus todo dari backend
  Future<void> deleteTodo(String id) async {
    final response = await apiProvider.deleteTodo(id);

    if (!response.isOk || response.body == null || response.body['success'] != true) {
      throw Exception(apiProvider.extractErrorMessage(response));
    }
  }
}

