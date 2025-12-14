import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';

class PathBreadcrumb extends StatelessWidget {
  final String currentPath;
  final bool canGoBack;
  final VoidCallback onBack;

  const PathBreadcrumb({
    Key? key,
    required this.currentPath,
    required this.canGoBack,
    required this.onBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (canGoBack)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, size: 20, color: AppTheme.primaryColor),
                onPressed: onBack,
                tooltip: 'Kembali',
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ),
          if (canGoBack) const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Icon(
                    _getPathIcon(currentPath),
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getDisplayPath(currentPath),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPathIcon(String path) {
    if (path == 'C:\\') return Icons.storage;
    if (path.contains('Desktop')) return Icons.desktop_windows;
    if (path.contains('Documents')) return Icons.description;
    if (path.contains('Downloads')) return Icons.download;
    if (path.contains('Pictures')) return Icons.image;
    if (path.contains('Music')) return Icons.music_note;
    if (path.contains('Videos')) return Icons.video_library;
    if (path.contains('Users') || path.contains('User')) return Icons.person;
    return Icons.folder;
  }

  String _getDisplayPath(String path) {
    if (path == 'C:\\') return 'Local Disk (C:)';
    if (path.contains('C:\\Users')) {
      final parts = path.split('\\');
      if (parts.length > 3) {
        final userName = parts[2];
        final folderName = parts[3];
        
        if (folderName == 'Desktop') return 'Desktop ($userName)';
        if (folderName == 'Documents') return 'Documents ($userName)';
        if (folderName == 'Downloads') return 'Downloads ($userName)';
        if (folderName == 'Pictures') return 'Pictures ($userName)';
        if (folderName == 'Music') return 'Music ($userName)';
        if (folderName == 'Videos') return 'Videos ($userName)';
        
        return '$folderName ($userName)';
      }
      return path.replaceAll('C:\\Users\\', '');
    }
    
    if (path.length > 40) {
      final parts = path.split('\\');
      if (parts.length > 3) {
        return '...\\${parts[parts.length - 2]}\\${parts.last}';
      }
      return '...${path.substring(path.length - 35)}';
    }
    
    return path;
  }
}