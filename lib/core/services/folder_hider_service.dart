import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

class FolderHiderService {
  static final FolderHiderService _instance = FolderHiderService._internal();
  factory FolderHiderService() => _instance;
  FolderHiderService._internal();

  Future<bool> hideFolder(String folderPath) async {
    try {
      debugPrint('👻 Menyembunyikan folder: $folderPath');
      
      final dir = Directory(folderPath);
      if (!await dir.exists()) {
        debugPrint('❌ Folder tidak ditemukan: $folderPath');
        return false;
      }

      if (Platform.isWindows) {
        return await _hideFolderWindows(folderPath);
      } else {
        return await _hideFolderUnix(folderPath);
      }
    } catch (e) {
      debugPrint('❌ Error menyembunyikan folder: $e');
      return false;
    }
  }

  Future<bool> showFolder(String folderPath) async {
    try {
      debugPrint('👻 Menampilkan folder: $folderPath');
      
      final dir = Directory(folderPath);
      if (!await dir.exists()) {
        debugPrint('❌ Folder tidak ditemukan: $folderPath');
        return false;
      }

      if (Platform.isWindows) {
        return await _showFolderWindows(folderPath);
      } else {
        return await _showFolderUnix(folderPath);
      }
    } catch (e) {
      debugPrint('❌ Error menampilkan folder: $e');
      return false;
    }
  }

  Future<bool> isFolderHidden(String folderPath) async {
    try {
      if (Platform.isWindows) {
        return await _isFolderHiddenWindows(folderPath);
      } else {
        return await _isFolderHiddenUnix(folderPath);
      }
    } catch (e) {
      debugPrint('❌ Error cek status folder: $e');
      return false;
    }
  }

  // Windows Methods
  Future<bool> _hideFolderWindows(String folderPath) async {
    try {
      final result = await Process.run('attrib', ['+h', '+s', folderPath]);
      
      if (result.exitCode == 0) {
        debugPrint('✅ Folder berhasil disembunyikan dengan attrib');
        return true;
      }

      return await _renameFolder(folderPath, true);
    } catch (e) {
      debugPrint('❌ Error _hideFolderWindows: $e');
      return false;
    }
  }

  Future<bool> _showFolderWindows(String folderPath) async {
    try {
      final result = await Process.run('attrib', ['-h', '-s', folderPath]);
      
      if (result.exitCode == 0) {
        debugPrint('✅ Folder berhasil ditampilkan');
        return true;
      }

      return await _renameFolder(folderPath, false);
    } catch (e) {
      debugPrint('❌ Error _showFolderWindows: $e');
      return false;
    }
  }

  Future<bool> _isFolderHiddenWindows(String folderPath) async {
    try {
      final result = await Process.run('attrib', [folderPath]);
      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        return output.contains('H') || output.contains('S');
      }
      return false;
    } catch (e) {
      debugPrint('❌ Error _isFolderHiddenWindows: $e');
      return false;
    }
  }

  // Unix/Mac Methods
  Future<bool> _hideFolderUnix(String folderPath) async {
    return await _renameFolder(folderPath, true);
  }

  Future<bool> _showFolderUnix(String folderPath) async {
    return await _renameFolder(folderPath, false);
  }

  Future<bool> _isFolderHiddenUnix(String folderPath) async {
    try {
      final folderName = path.basename(folderPath);
      return folderName.startsWith('.');
    } catch (e) {
      debugPrint('❌ Error _isFolderHiddenUnix: $e');
      return false;
    }
  }

  // Methods
  Future<bool> _renameFolder(String folderPath, bool hide) async {
    try {
      final folderName = path.basename(folderPath);
      final parentPath = path.dirname(folderPath);
      
      String newName;
      if (hide) {
        newName = folderName.startsWith('.') ? folderName : '.$folderName';
      } else {
        newName = folderName.startsWith('.') ? folderName.substring(1) : folderName;
      }

      final newPath = path.join(parentPath, newName);

      if (await Directory(newPath).exists()) {
        debugPrint('⚠️ Target folder sudah ada: $newPath');
        return false;
      }

      await Directory(folderPath).rename(newPath);
      debugPrint('✅ Folder berhasil di-rename: $newName');
      
      return true;
    } catch (e) {
      debugPrint('❌ Error _renameFolder: $e');
      return false;
    }
  }
}