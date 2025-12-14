import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/folder_provider.dart';
import '../../core/utils/dialog_utils.dart';
import '../../core/services/folder_hider_service.dart';
import '../../core/services/storage_service.dart';
import '../../themes/app_theme.dart';

class HiddenFoldersDialog extends StatefulWidget {
  const HiddenFoldersDialog({super.key});

  @override
  HiddenFoldersDialogState createState() => HiddenFoldersDialogState();
}

class HiddenFoldersDialogState extends State<HiddenFoldersDialog> {
  final FolderHiderService _folderHiderService = FolderHiderService();
  final StorageService _storageService = StorageService();
  List<String> _hiddenFolders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHiddenFolders();
  }

  Future<void> _loadHiddenFolders() async {
    try {
      final folders = await _storageService.getHiddenFolders();
      setState(() {
        _hiddenFolders = folders;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            _buildContent(),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.visibility_off, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Folder Tersembunyi',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: _refreshList,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: _isLoading
          ? _buildLoading()
          : _hiddenFolders.isEmpty
              ? _buildEmptyState()
              : _buildFolderList(),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Memuat folder...'),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.visibility, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          const Text(
            'Tidak Ada Folder Tersembunyi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Semua folder dalam keadaan terbuka. Sembunyikan folder dengan menekan ikon mata pada folder.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _hiddenFolders.length,
      itemBuilder: (context, index) => _buildFolderItem(_hiddenFolders[index]),
    );
  }

  Widget _buildFolderItem(String folderPath) {
    final folderName = _getFolderName(folderPath);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200, width: 1.5),
        ),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.visibility_off, color: Colors.orange, size: 20),
          ),
          title: Text(
            folderName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.orange,
            ),
          ),
          subtitle: Text(
            folderPath,
            style: TextStyle(
              color: Colors.orange.withOpacity(0.7),
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Container(
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.visibility, color: Colors.white, size: 18),
              tooltip: 'Tampilkan Folder',
              onPressed: () => _showFolder(context, folderPath, folderName),
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
          if (_hiddenFolders.isNotEmpty)
            ElevatedButton(
              onPressed: () => _showAllFolders(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.visibility, size: 16),
                  SizedBox(width: 6),
                  Text('Tampilkan Semua'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _getFolderName(String path) {
    if (path.contains('\\')) {
      return path.split('\\').last;
    } else {
      return path.split('/').last;
    }
  }

  Future<void> _refreshList() async {
    setState(() => _isLoading = true);
    await _loadHiddenFolders();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daftar folder diperbarui'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _showFolder(BuildContext context, String folderPath, String folderName) async {
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: 'Tampilkan Folder',
      content: 'Tampilkan folder "$folderName"?',
      confirmText: 'Tampilkan',
      cancelText: 'Batal',
    );

    if (confirmed != true) return;

    try {
      final success = await _folderHiderService.showFolder(folderPath);
      
      if (success) {
        await _storageService.removeHiddenFolder(folderPath);
        await _loadHiddenFolders();
        _refreshProvider(context);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('"$folderName" berhasil ditampilkan'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal menampilkan folder'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showAllFolders(BuildContext context) async {
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: 'Tampilkan Semua Folder',
      content: 'Tampilkan semua ${_hiddenFolders.length} folder tersembunyi?',
      confirmText: 'Ya, Tampilkan Semua',
      cancelText: 'Batal',
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      int successCount = 0;
      
      for (final folderPath in _hiddenFolders) {
        final success = await _folderHiderService.showFolder(folderPath);
        if (success) {
          await _storageService.removeHiddenFolder(folderPath);
          successCount++;
        }
      }
      
      await _loadHiddenFolders();
      _refreshProvider(context);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Berhasil menampilkan $successCount folder'),
            backgroundColor: successCount > 0 ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _refreshProvider(BuildContext context) {
    final provider = Provider.of<FolderProvider>(context, listen: false);
    provider.refresh();
  }
}