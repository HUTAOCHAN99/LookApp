import 'dart:io';

class AppConstants {
  static const String appName = 'Folder Hider';
  static const String userCredentialsKey = 'user_credentials';
  static const String hiddenFoldersKey = 'hidden_folders';
  static const String currentUserKey = 'current_user';
  static const int minPasswordLength = 4;
  
  static String get desktopPath {
    if (Platform.isWindows) {
      return '${Platform.environment['USERPROFILE']!}\\Desktop';
    } else {
      return '${Platform.environment['HOME']!}/Desktop';
    }
  }

  static List<String> get storageTypes {
    if (Platform.isWindows) {
      return ['C:', 'D:', 'E:', 'F:', 'C:\\Users', 'C:\\Program Files'];
    } else if (Platform.isMacOS) {
      return ['/Users', '/System', '/Applications', '/Volumes'];
    } else {
      return ['/home', '/usr', '/var', '/opt'];
    }
  }
}