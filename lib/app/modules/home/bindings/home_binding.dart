import 'package:get/get.dart';
import '../../../data/repositories/todo_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TodoRepository>()) {
      Get.lazyPut<TodoRepository>(
        () => TodoRepository(apiProvider: Get.find()),
      );
    }
    Get.lazyPut<HomeController>(
      () => HomeController(todoRepository: Get.find<TodoRepository>()),
    );
  }
}
