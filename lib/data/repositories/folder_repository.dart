import 'dart:io';
import '../models/folder_model.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/folder_hider_service.dart';
import '../../core/utils/file_utils.dart';

class FolderRepository {
  final StorageService _storageService = StorageService();
  final FolderHiderService _folderHiderService = FolderHiderService();

  Future<List<FolderModel>> getFolders(String path) async {
    try {
      final entities = await FileUtils.getFolders(path);
      final hiddenFolders = await _storageService.getHiddenFolders();

      final folders = <FolderModel>[];

      for (final entity in entities) {
        try {
          final entityPath = entity.path;
          final isHidden = hiddenFolders.contains(entityPath);

          final folder = FolderModel(
            path: entityPath,
            name: FileUtils.getFolderName(entityPath),
            isHidden: isHidden,
          );

          folders.add(folder);
        } catch (e) {
          continue;
        }
      }

      folders.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );

      return folders;
    } catch (e) {
      return [];
    }
  }

  Future<bool> hideFolder(FolderModel folder) async {
    try {
      final hideSuccess = await _folderHiderService.hideFolder(folder.path);

      if (hideSuccess) {
        final storageSuccess = await _storageService.addHiddenFolder(folder.path);
        return storageSuccess;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> showFolder(FolderModel folder) async {
    try {
      final showSuccess = await _folderHiderService.showFolder(folder.path);

      if (showSuccess) {
        final storageSuccess = await _storageService.removeHiddenFolder(folder.path);
        return storageSuccess;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<List<String>> getHiddenFolders() async {
    try {
      return await _storageService.getHiddenFolders();
    } catch (e) {
      return [];
    }
  }
}