import 'package:flutter/material.dart';

class StorageLocation {
  final String path;
  final String name;
  final String type;
  final IconData icon;
  final Color color;

  const StorageLocation({
    required this.path,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageLocation &&
          runtimeType == other.runtimeType &&
          path == other.path;

  @override
  int get hashCode => path.hashCode;

  @override
  String toString() {
    return 'StorageLocation{path: $path, name: $name, type: $type}';
  }
}