class FolderModel {
  final String path;
  final String name;
  final bool isHidden;
  final DateTime? lastModified;

  FolderModel({
    required this.path,
    required this.name,
    this.isHidden = false,
    this.lastModified,
  });

  FolderModel copyWith({
    String? path,
    String? name,
    bool? isHidden,
    DateTime? lastModified,
  }) {
    return FolderModel(
      path: path ?? this.path,
      name: name ?? this.name,
      isHidden: isHidden ?? this.isHidden,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  @override
  String toString() {
    return 'FolderModel(path: $path, name: $name, isHidden: $isHidden)';
  }
}