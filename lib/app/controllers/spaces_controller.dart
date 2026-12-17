import 'package:get/get.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/database_service.dart';
import 'main_controller.dart';

class SpacesController extends GetxController {
  final DatabaseService db;
  final MainController mainController;

  SpacesController({required this.db, required this.mainController});

  final spaces = <Space>[].obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSpaces();
  }

  Future<void> loadSpaces() async {
    spaces.value = await db.getAllSpaces();
  }

  Future<String?> createSpace({
    required String name,
    required SpaceType type,
    required String template,
    required String colorKey,
  }) async {
    if (name.trim().isEmpty) return 'Nama folder wajib diisi.';
    if (isSaving.value) return null;
    isSaving.value = true;
    try {
      await db.insertSpaceWithTemplate(
        Space(
          type: type,
          name: name.trim(),
          colorKey: colorKey,
          iconKey: type == SpaceType.kuliah ? 'book' : 'folder',
          createdAtMs: DateTime.now().millisecondsSinceEpoch,
        ),
        template: template,
      );
      await mainController.refreshAllData();
      return null;
    } finally {
      isSaving.value = false;
    }
  }
}
