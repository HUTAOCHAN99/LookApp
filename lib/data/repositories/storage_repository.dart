import 'dart:io';
import 'package:flutter/material.dart';
import '../models/storage_location_model.dart';
import '../../core/constants/app_constants.dart';

class StorageRepository {
  List<StorageLocation> getStorageLocations() {
    final locations = <StorageLocation>[];
    
    for (final storage in AppConstants.storageTypes) {
      locations.add(StorageLocation(
        path: storage,
        name: _getStorageDisplayName(storage),
        type: 'system',
        icon: Icons.storage,
        color: Colors.blue,
      ));
    }
    
    locations.addAll(_getUserDirectories());
    
    return locations;
  }

  List<StorageLocation> _getUserDirectories() {
    final userDirectories = <StorageLocation>[];
    
    if (Platform.isWindows) {
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null) {
        userDirectories.addAll([
          StorageLocation(
            path: userProfile,
            name: 'Profil Pengguna',
            type: 'user',
            icon: Icons.person,
            color: Colors.green,
          ),
          StorageLocation(
            path: '$userProfile\\Desktop',
            name: 'Desktop',
            type: 'user',
            icon: Icons.desktop_windows,
            color: Colors.orange,
          ),
          StorageLocation(
            path: '$userProfile\\Documents',
            name: 'Dokumen',
            type: 'user',
            icon: Icons.description,
            color: Colors.purple,
          ),
          StorageLocation(
            path: '$userProfile\\Downloads',
            name: 'Downloads',
            type: 'user',
            icon: Icons.download,
            color: Colors.blue,
          ),
          StorageLocation(
            path: '$userProfile\\Pictures',
            name: 'Gambar',
            type: 'user',
            icon: Icons.image,
            color: Colors.pink,
          ),
        ]);
      }
    } else {
      final home = Platform.environment['HOME'];
      if (home != null) {
        userDirectories.addAll([
          StorageLocation(
            path: home,
            name: 'Home',
            type: 'user',
            icon: Icons.home,
            color: Colors.green,
          ),
          StorageLocation(
            path: '$home/Desktop',
            name: 'Desktop',
            type: 'user',
            icon: Icons.desktop_mac,
            color: Colors.orange,
          ),
        ]);
      }
    }
    
    return userDirectories;
  }

  String _getStorageDisplayName(String path) {
    if (Platform.isWindows) {
      final Map<String, String> displayNames = {
        'C:': 'Local Disk (C:)',
        'D:': 'Local Disk (D:)',
        'E:': 'Local Disk (E:)',
        'F:': 'Local Disk (F:)',
        'C:\\Users': 'Users Directory',
        'C:\\Program Files': 'Program Files',
      };
      return displayNames[path] ?? path;
    }
    return path;
  }

  Future<bool> validatePath(String path) async {
    try {
      final dir = Directory(path);
      return await dir.exists();
    } catch (e) {
      return false;
    }
  }
}