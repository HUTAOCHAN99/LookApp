import 'package:flutter/material.dart';
import '../../data/models/folder_model.dart';

class FolderItem extends StatelessWidget {
  final FolderModel folder;
  final VoidCallback onTap;
  final VoidCallback onHide;
  final VoidCallback onShow;

  const FolderItem({
    super.key,
    required this.folder,
    required this.onTap,
    required this.onHide,
    required this.onShow,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = _getFolderIcon(folder.path, folder.name);
    final iconColor = _getFolderColor(folder.path, folder.name);
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: folder.isHidden 
                ? Colors.orange.shade50 
                : iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: folder.isHidden 
                  ? Colors.orange.shade200 
                  : iconColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Icon(
            folder.isHidden ? Icons.visibility_off : iconData,
            color: folder.isHidden ? Colors.orange : iconColor,
            size: 26,
          ),
        ),
        title: Text(
          folder.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: folder.isHidden ? Colors.orange.shade800 : Colors.black87,
            fontSize: 16,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          _getDisplayPath(folder.path),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (folder.isHidden)
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Icon(Icons.visibility, size: 18, color: Colors.green.shade700),
                ),
                tooltip: 'Tampilkan Folder',
                onPressed: onShow,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            if (!folder.isHidden)
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Icon(Icons.visibility_off, size: 18, color: Colors.orange.shade700),
                ),
                tooltip: 'Sembunyikan Folder',
                onPressed: onHide,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            const SizedBox(width: 4),
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.blue.shade700),
              ),
              tooltip: 'Buka Folder',
              onPressed: onTap,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ],
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  String _getDisplayPath(String path) {
    if (path.length > 50) {
      return '...${path.substring(path.length - 47)}';
    }
    return path;
  }

  IconData _getFolderIcon(String path, String name) {
    if (path.endsWith(':\\')) return Icons.storage;
    if (name.contains('Desktop') || path.contains('Desktop')) return Icons.desktop_windows;
    if (name.contains('Documents') || path.contains('Documents')) return Icons.description;
    if (name.contains('Downloads') || path.contains('Downloads')) return Icons.download;
    if (name.contains('Pictures') || path.contains('Pictures')) return Icons.image;
    if (name.contains('Music') || path.contains('Music')) return Icons.music_note;
    if (name.contains('Videos') || path.contains('Videos')) return Icons.video_library;
    if (name.contains('Users') || path.contains('Users')) return Icons.people;
    return Icons.folder;
  }

  Color _getFolderColor(String path, String name) {
    if (path.endsWith(':\\')) return Colors.blue.shade700;
    if (name.contains('Desktop') || path.contains('Desktop')) return Colors.orange.shade700;
    if (name.contains('Documents') || path.contains('Documents')) return Colors.purple.shade700;
    if (name.contains('Downloads') || path.contains('Downloads')) return Colors.green.shade700;
    if (name.contains('Pictures') || path.contains('Pictures')) return Colors.pink.shade600;
    if (name.contains('Music') || path.contains('Music')) return Colors.deepOrange.shade600;
    if (name.contains('Videos') || path.contains('Videos')) return Colors.red.shade600;
    if (name.contains('Users') || path.contains('Users')) return Colors.teal.shade700;
    return Colors.blue.shade600;
  }
}