import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import '../constants/app_constants.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> registerUser(String username, String password) async {
    final prefs = await _prefs;
    final credentials = await getStoredCredentials();
    
    if (credentials.containsKey(username)) {
      return false;
    }
    
    credentials[username] = _hashPassword(password);
    return await prefs.setString(AppConstants.userCredentialsKey, json.encode(credentials));
  }

  Future<bool> loginUser(String username, String password) async {
    final credentials = await getStoredCredentials();
    final hashedPassword = _hashPassword(password);
    
    if (credentials[username] == hashedPassword) {
      final prefs = await _prefs;
      await prefs.setString(AppConstants.currentUserKey, username);
      return true;
    }
    return false;
  }

  Future<Map<String, String>> getStoredCredentials() async {
    final prefs = await _prefs;
    final credentialsJson = prefs.getString(AppConstants.userCredentialsKey);
    if (credentialsJson != null) {
      try {
        final Map<String, dynamic> credentials = json.decode(credentialsJson);
        return credentials.map((key, value) => MapEntry(key, value.toString()));
      } catch (e) {
        return {};
      }
    }
    return {};
  }

  Future<String?> getCurrentUser() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.currentUserKey);
  }

  Future<List<String>> getHiddenFolders() async {
    try {
      final prefs = await _prefs;
      final user = await getCurrentUser();
      
      if (user == null) return [];
      
      final key = '${AppConstants.hiddenFoldersKey}_$user';
      final foldersJson = prefs.getString(key);
      
      if (foldersJson != null) {
        try {
          final List<dynamic> foldersList = json.decode(foldersJson);
          return foldersList.map((e) => e.toString()).toList();
        } catch (e) {
          final foldersList = prefs.getStringList(key);
          return foldersList ?? [];
        }
      }
      
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> setHiddenFolders(List<String> folders) async {
    try {
      final prefs = await _prefs;
      final user = await getCurrentUser();
      
      if (user == null) return false;
      
      final key = '${AppConstants.hiddenFoldersKey}_$user';
      return await prefs.setString(key, json.encode(folders));
    } catch (e) {
      return false;
    }
  }

  Future<bool> addHiddenFolder(String folderPath) async {
    try {
      final List<String> hiddenFolders = await getHiddenFolders();
      
      if (!hiddenFolders.contains(folderPath)) {
        hiddenFolders.add(folderPath);
        return await setHiddenFolders(hiddenFolders);
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeHiddenFolder(String folderPath) async {
    try {
      final List<String> hiddenFolders = await getHiddenFolders();
      hiddenFolders.remove(folderPath);
      return await setHiddenFolders(hiddenFolders);
    } catch (e) {
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      final prefs = await _prefs;
      await prefs.remove(AppConstants.currentUserKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getPassword() async {
  final prefs = await _prefs;
  return prefs.getString('app_password');
}

Future<bool> setPassword(String password) async {
  final prefs = await _prefs;
  return await prefs.setString('app_password', password);
}
}