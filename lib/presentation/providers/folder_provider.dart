import 'package:flutter/material.dart';
import '../../data/models/folder_model.dart';
import '../../data/repositories/folder_repository.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/file_utils.dart';

class FolderProvider with ChangeNotifier {
  final FolderRepository _repository = FolderRepository();

  List<FolderModel> _folders = [];
  List<String> _hiddenFolders = [];
  String _currentPath = '';
  final List<String> _pathHistory = [];
  bool _isLoading = false;

  List<FolderModel> get folders => List.unmodifiable(_folders);
  List<String> get hiddenFolders => List.unmodifiable(_hiddenFolders);
  String get currentPath => _currentPath;
  bool get isLoading => _isLoading;
  bool get canGoBack => _pathHistory.isNotEmpty;

  Future<void> setInitialPath(String path) async {
    if (_isLoading) return;

    _setLoading(true);
    try {
      _pathHistory.clear();
      _currentPath = path;
      await _loadFolders(path);
      await _loadHiddenFolders();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadDesktopFolders() async {
    if (_isLoading) return;

    _setLoading(true);
    try {
      _currentPath = AppConstants.desktopPath;
      final isDesktopValid = await FileUtils.isValidDirectory(_currentPath);

      if (isDesktopValid) {
        await _loadFolders(_currentPath);
      } else {
        await _loadAvailableDrives();
      }

      await _loadHiddenFolders();
    } catch (e) {
      await _loadAvailableDrives();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> navigateToFolder(String path) async {
    if (_isLoading) return;

    _pathHistory.add(_currentPath);
    _currentPath = path;
    await _loadFolders(path);
  }

  Future<void> goBack() async {
    if (_pathHistory.isNotEmpty && !_isLoading) {
      final previousPath = _pathHistory.removeLast();
      _currentPath = previousPath;
      await _loadFolders(previousPath);
    } else {
      await _loadAvailableDrives();
    }
  }

  Future<void> refresh() async {
    if (_isLoading) return;

    try {
      await _loadFolders(_currentPath);
      await _loadHiddenFolders();
    } catch (e) {
      _showErrorSnackbar('Gagal memperbarui folder: $e');
    }
  }

  Future<void> hideFolder(FolderModel folder) async {
    if (_isLoading) return;

    try {
      final success = await _repository.hideFolder(folder);

      if (success) {
        await _loadHiddenFolders();
        _updateFolderHiddenStatus(folder.path, true);
        _showSuccessSnackbar('${folder.name} berhasil disembunyikan');
      } else {
        _showErrorSnackbar('Gagal menyembunyikan folder ${folder.name}');
      }
    } catch (e) {
      _showErrorSnackbar('Error menyembunyikan folder: $e');
      rethrow;
    }
  }

  Future<void> showFolder(FolderModel folder) async {
    if (_isLoading) return;

    try {
      final success = await _repository.showFolder(folder);

      if (success) {
        await _loadHiddenFolders();
        _updateFolderHiddenStatus(folder.path, false);
        _showSuccessSnackbar('${folder.name} berhasil ditampilkan');
      } else {
        _showErrorSnackbar('Gagal menampilkan folder ${folder.name}');
      }
    } catch (e) {
      _showErrorSnackbar('Error menampilkan folder: $e');
      rethrow;
    }
  }

  Future<void> _loadFolders(String path) async {
    _setLoading(true);
    try {
      final isValid = await FileUtils.isValidDirectory(path);
      if (!isValid) {
        _folders = [];
        _safeNotifyListeners();
        _showErrorSnackbar('Tidak dapat mengakses path: $path');
        return;
      }

      final newFolders = await _repository.getFolders(path);
      _folders = newFolders;
      _safeNotifyListeners();
    } catch (e) {
      _folders = [];
      _safeNotifyListeners();
      _showErrorSnackbar('Gagal memuat folder: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadAvailableDrives() async {
    _setLoading(true);
    try {
      final commonDirs = FileUtils.getCommonDirectories();
      final drives = <FolderModel>[];

      for (final dir in commonDirs) {
        if (await FileUtils.isValidDirectory(dir)) {
          drives.add(FolderModel(
            path: dir,
            name: FileUtils.formatPathForDisplay(dir),
            isHidden: false,
          ));
        }
      }

      _folders = drives;
      _currentPath = 'Computer';
      _safeNotifyListeners();
    } catch (e) {
      _folders = [];
      _currentPath = 'Error';
      _safeNotifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadHiddenFolders() async {
    try {
      _hiddenFolders = await _repository.getHiddenFolders();
      _safeNotifyListeners();
    } catch (e) {
      _hiddenFolders = [];
    }
  }

  void _updateFolderHiddenStatus(String folderPath, bool isHidden) {
    final index = _folders.indexWhere((folder) => folder.path == folderPath);
    if (index != -1) {
      _folders[index] = _folders[index].copyWith(isHidden: isHidden);
      _safeNotifyListeners();
    }
  }

  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      _safeNotifyListeners();
    }
  }

  void _safeNotifyListeners() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      notifyListeners();
    });
  }

  void _showSuccessSnackbar(String message) {
    debugPrint('✅ $message');
  }

  void _showErrorSnackbar(String message) {
    debugPrint('❌ $message');
  }
}