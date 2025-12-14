import 'dart:io';
import 'dart:math';
import 'package:path/path.dart' as path;

class FileUtils {
  static String getFolderName(String folderPath) {
    return path.basename(folderPath);
  }

  static bool isHiddenFolder(String folderPath) {
    final name = getFolderName(folderPath);
    return name.startsWith('.') ||
        name.contains(r'$') ||
        name == 'System32' ||
        name == 'Windows' ||
        name.startsWith('AppData') ||
        name == 'Program Files' ||
        name == 'Program Files (x86)' ||
        name == 'Recovery' ||
        name == 'System Volume Information' ||
        name == '.DS_Store' ||
        name == '.Trash' ||
        name == '.tmp';
  }

  static Future<List<FileSystemEntity>> getFolders(String directoryPath) async {
    try {
      print('📁 === FileUtils.getFolders START: $directoryPath ===');

      final Directory dir = Directory(directoryPath);

      // Cek apakah directory ada
      if (!await dir.exists()) {
        print('❌ Directory does not exist: $directoryPath');
        return [];
      }

      print('✅ Directory exists: $directoryPath');

      // Debug: Tampilkan informasi directory
      try {
        final stat = await dir.stat();
        print('📊 Directory stats: ${stat.modified} | ${stat.modeString}');
      } catch (e) {
        print('⚠️ Cannot get directory stats: $e');
      }

      List<FileSystemEntity> entities = [];
      try {
        final list = dir.list();
        entities = await list.toList();
        print('✅ Successfully listed ${entities.length} entities');

        // Debug: Tampilkan semua entities yang ditemukan
        print('🔍 All entities found:');
        for (final entity in entities) {
          try {
            final stat = await entity.stat();
            final type = await FileSystemEntity.isDirectory(entity.path)
                ? 'DIR'
                : 'FILE';
            final name = getFolderName(entity.path);
            print('   - $type: $name (${stat.size} bytes)');
          } catch (e) {
            print('   - UNKNOWN: ${entity.path} (error: $e)');
          }
        }
      } catch (e) {
        print('❌ Error listing directory: $e');
        return [];
      }

      // Filter hanya folder yang bukan hidden dan bisa diakses
      final folders = <FileSystemEntity>[];

      for (final entity in entities) {
        try {
          // Cek apakah ini directory
          final isDirectory = await FileSystemEntity.isDirectory(entity.path);
          if (!isDirectory) {
            continue;
          }

          final entityPath = entity.path;
          final name = getFolderName(entityPath);

          // Skip hidden folders
          if (isHiddenFolder(entityPath)) {
            print('🚫 Skipping hidden folder: $name');
            continue;
          }

          // Coba akses folder untuk memastikan bisa dibuka
          try {
            await entity.stat();
            folders.add(entity);
            print('✅ Added folder: $name');
          } catch (e) {
            print('⚠️ Cannot access folder $name: $e');
          }
        } catch (e) {
          print('⚠️ Error processing entity: $e');
          continue;
        }
      }

      // Sort by name
      folders.sort(
        (a, b) => path
            .basename(a.path)
            .toLowerCase()
            .compareTo(path.basename(b.path).toLowerCase()),
      );

      print(
        '📁 === FileUtils.getFolders END: Found ${folders.length} folders ===',
      );
      return folders;
    } catch (e) {
      print('❌ ERROR in FileUtils.getFolders: $e');
      return [];
    }
  }

  // Method untuk mendapatkan parent directory
  static String getParentDirectory(String path) {
    return Directory(path).parent.path;
  }

  // Method untuk mengecek apakah path valid
  static Future<bool> isValidDirectory(String path) async {
    try {
      final dir = Directory(path);
      final exists = await dir.exists();
      if (!exists) {
        print('❌ Directory does not exist: $path');
        return false;
      }

      // Coba akses directory dengan cara yang lebih sederhana
      try {
        // Coba buka stream list (lebih ringan dari toList())
        final stream = dir.list();
        await stream.first.timeout(const Duration(seconds: 5));
        print('✅ Directory is accessible: $path');
        return true;
      } catch (e) {
        print('⚠️ Directory exists but not fully accessible: $path - $e');
        // Tetap return true karena directory ada, mungkin hanya permission terbatas
        return true;
      }
    } catch (e) {
      print('❌ Error checking directory validity: $path - $e');
      return false;
    }
  }

  // Method untuk mendapatkan root directories
  static List<String> getRootDirectories() {
    if (Platform.isWindows) {
      return ['C:\\', 'D:\\', 'E:\\', 'F:\\'];
    } else if (Platform.isMacOS) {
      return ['/', '/Users', '/Volumes'];
    } else {
      return ['/', '/home', '/mnt', '/media'];
    }
  }

  // Method untuk mendapatkan common directories
  static List<String> getCommonDirectories() {
    if (Platform.isWindows) {
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null) {
        return [
          userProfile,
          '$userProfile\\Desktop',
          '$userProfile\\Documents',
          '$userProfile\\Downloads',
          '$userProfile\\Pictures',
          '$userProfile\\Music',
          '$userProfile\\Videos',
        ];
      }
      return ['C:\\Users'];
    } else {
      final home = Platform.environment['HOME'];
      if (home != null) {
        return [
          home,
          '$home/Desktop',
          '$home/Documents',
          '$home/Downloads',
          '$home/Pictures',
          '$home/Music',
          '$home/Videos',
        ];
      }
      return ['/'];
    }
  }

  // Method untuk mengecek apakah path adalah root
  static bool isRootDirectory(String path) {
    if (Platform.isWindows) {
      return path.length == 3 && path.endsWith(':\\');
    } else {
      return path == '/';
    }
  }

  // Method untuk format path display
  static String formatPathForDisplay(String path) {
    if (Platform.isWindows) {
      if (path.length == 3 && path.endsWith(':\\')) {
        return 'Drive $path';
      }
    }
    return path;
  }

  // Method untuk mendapatkan readable size
  static String getReadableSize(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    var i = (log(bytes) / log(1024)).floor();
    return ((bytes / pow(1024, i)).toStringAsFixed(1)) + ' ' + suffixes[i];
  }

  // Method untuk mendapatkan available drives dengan pengecekan
  static Future<List<String>> getAvailableDrives() async {
    final drives = <String>[];

    if (Platform.isWindows) {
      final possibleDrives = ['C:\\', 'D:\\', 'E:\\', 'F:\\', 'G:\\', 'H:\\'];

      for (final drive in possibleDrives) {
        if (await isValidDirectory(drive)) {
          drives.add(drive);
          print('💽 Found accessible drive: $drive');
        }
      }

      // Tambahkan user directories
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null) {
        final userDirs = [
          userProfile,
          '$userProfile\\Desktop',
          '$userProfile\\Documents',
          '$userProfile\\Downloads',
          '$userProfile\\Pictures',
        ];

        for (final dir in userDirs) {
          if (await isValidDirectory(dir)) {
            drives.add(dir);
            print('💽 Found user directory: $dir');
          }
        }
      }
    } else {
      final commonDirs = getCommonDirectories();
      for (final dir in commonDirs) {
        if (await isValidDirectory(dir)) {
          drives.add(dir);
          print('💽 Found directory: $dir');
        }
      }
    }

    return drives;
  }

  static Future<void> debugDirectoryContents(String path) async {
    try {
      print('🔍 === DEBUG DIRECTORY CONTENTS: $path ===');
      final dir = Directory(path);

      if (!await dir.exists()) {
        print('❌ Directory does not exist');
        return;
      }

      print('✅ Directory exists, listing contents...');

      final entities = await dir.list().toList();
      print('📊 Total entities found: ${entities.length}');

      int dirCount = 0;
      int fileCount = 0;
      int errorCount = 0;

      for (final entity in entities) {
        try {
          final stat = await entity.stat();
          final type = stat.type;
          final name = getFolderName(entity.path);

          if (type == FileSystemEntityType.directory) {
            dirCount++;
            print('   📁 DIR: "$name" | Modified: ${stat.modified}');
          } else if (type == FileSystemEntityType.file) {
            fileCount++;
            print('   📄 FILE: "$name" | Size: ${getReadableSize(stat.size)}');
          } else {
            print('   ❓ OTHER: "$name" | Type: $type');
          }
        } catch (e) {
          errorCount++;
          print('   ❌ ERROR: ${entity.path} - $e');
        }
      }

      print(
        '📊 Summary: $dirCount directories, $fileCount files, $errorCount errors',
      );
      print('🔍 === END DEBUG ===');
    } catch (e) {
      print('❌ Error in debugDirectoryContents: $e');
    }
  }
}
