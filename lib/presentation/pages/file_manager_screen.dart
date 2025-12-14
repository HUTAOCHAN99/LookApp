import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/folder_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/folder_item.dart';
import '../widgets/path_breadcrumb.dart';
import '../widgets/hidden_folders_dialog.dart';
import '../widgets/empty_state.dart';
import '../../data/models/folder_model.dart';
import '../../core/utils/dialog_utils.dart';
import '../../core/constants/app_constants.dart';
import '../../themes/app_theme.dart';
import 'auth_screen.dart';
import '../../core/services/storage_service.dart';
import 'storage_selection_screen.dart';

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({super.key});

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  final StorageService _storageService = StorageService();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    if (!mounted) return;
    
    final provider = Provider.of<FolderProvider>(context, listen: false);
    
    try {
      if (provider.currentPath.isEmpty) {
        await provider.loadDesktopFolders();
      } else {
        await provider.refresh();
      }
      
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('❌ Initialization error: $e');
    }
  }

  List<FolderModel> _getFilteredFolders(FolderProvider provider, SearchProvider searchProvider) {
    if (!searchProvider.hasQuery()) return provider.folders;

    return provider.folders.where((folder) {
      final name = folder.name.toLowerCase();
      final path = folder.path.toLowerCase();
      final query = searchProvider.query.toLowerCase();
      return name.contains(query) || path.contains(query);
    }).toList();
  }

  Future<void> _logout() async {
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: 'Konfirmasi Logout',
      content: 'Apakah Anda yakin ingin logout?',
      confirmText: 'Ya, Logout',
      cancelText: 'Batal',
    );

    if (confirmed == true) {
      try {
        await _storageService.logout();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AuthScreen()),
          );
        }
      } catch (e) {
        if (mounted) {
          DialogUtils.showSnackBar(context, 'Gagal logout: $e', isError: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchProvider(),
      child: Consumer2<FolderProvider, SearchProvider>(
        builder: (context, provider, searchProvider, child) {
          final filteredFolders = _getFilteredFolders(provider, searchProvider);
          
          return Scaffold(
            appBar: _buildAppBar(context, searchProvider, provider),
            body: Column(
              children: [
                PathBreadcrumb(
                  currentPath: provider.currentPath,
                  canGoBack: provider.canGoBack,
                  onBack: () => _goBack(context),
                ),
                _buildInfoPanel(provider, filteredFolders.length),
                Expanded(
                  child: _buildContent(provider, searchProvider, filteredFolders),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _refresh(context),
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.refresh, color: Colors.white),
              tooltip: 'Refresh Folder',
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, SearchProvider searchProvider, FolderProvider provider) {
    return AppBar(
      title: searchProvider.isSearching
          ? TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Cari folder...',
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: searchProvider.setQuery,
            )
          : const Text(AppConstants.appName),
      backgroundColor: AppTheme.primaryColor,
      actions: _buildAppBarActions(context, searchProvider, provider),
    );
  }

  List<Widget> _buildAppBarActions(BuildContext context, SearchProvider searchProvider, FolderProvider provider) {
    final actions = <Widget>[];

    if (searchProvider.isSearching) {
      actions.addAll([
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: searchProvider.clearQuery,
        ),
      ]);
    } else {
      actions.addAll([
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () => searchProvider.setQuery(' '),
          tooltip: 'Cari Folder',
        ),
        IconButton(
          icon: const Icon(Icons.visibility_off),
          tooltip: 'Folder Tersembunyi',
          onPressed: () => _showHiddenFoldersDialog(context),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) => _handlePopupSelection(context, value, provider),
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem<String>(
              value: 'storage_selection',
              child: Row(
                children: [
                  Icon(Icons.storage, size: 20),
                  SizedBox(width: 8),
                  Text('Pilih Penyimpanan Lain'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, size: 20),
                  SizedBox(width: 8),
                  Text('Logout'),
                ],
              ),
            ),
          ],
        ),
      ]);
    }

    return actions;
  }

  void _handlePopupSelection(BuildContext context, String value, FolderProvider provider) {
    switch (value) {
      case 'logout':
        _logout();
        break;
      case 'storage_selection':
        _goBackToStorageSelection(context);
        break;
    }
  }

  Widget _buildInfoPanel(FolderProvider provider, int filteredCount) {
    final hiddenCount = provider.hiddenFolders.length;
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoChip(
            icon: Icons.folder,
            value: '$filteredCount',
            label: 'Folder',
            color: Colors.blue,
          ),
          
          if (hiddenCount > 0) 
            _buildInfoChip(
              icon: Icons.visibility_off,
              value: '$hiddenCount',
              label: 'Tersembunyi',
              color: Colors.orange,
            ),
          
          Expanded(
            child: Text(
              _getCurrentLocation(provider.currentPath),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
                fontSize: 12,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentLocation(String path) {
    if (path == AppConstants.desktopPath) return 'Desktop';
    if (path == 'C:\\') return 'Drive C:';
    if (path == 'Computer') return 'Computer';
    
    final name = path.split('\\').last;
    if (name.isNotEmpty) return name;
    
    return path;
  }

  Widget _buildContent(FolderProvider provider, SearchProvider searchProvider, List<FolderModel> filteredFolders) {
    if (!_isInitialized) {
      return _buildLoadingState('Memuat folder...');
    }

    if (provider.currentPath.isEmpty) {
      return _buildErrorState(provider);
    }

    if (provider.isLoading) {
      return _buildLoadingState('Memuat folder...');
    }

    if (filteredFolders.isEmpty) {
      if (searchProvider.hasQuery()) {
        return EmptyState(
          icon: Icons.search_off,
          title: 'Tidak ada hasil untuk "${searchProvider.query}"',
          subtitle: 'Coba dengan kata kunci lain',
        );
      } else {
        return _buildEmptyState(provider);
      }
    }

    return _buildFolderList(filteredFolders);
  }

  Widget _buildLoadingState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }

  Widget _buildEmptyState(FolderProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 60,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada folder ditemukan',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Path: ${provider.currentPath}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _refresh(context),
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(FolderProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 60,
            color: Colors.red.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak dapat memuat folder',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Path: ${provider.currentPath}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _refresh(context),
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _goBackToStorageSelection(context),
            icon: const Icon(Icons.storage),
            label: const Text('Pilih Penyimpanan Lain'),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderList(List<FolderModel> folders) {
    return ListView.builder(
      itemCount: folders.length,
      itemBuilder: (context, index) {
        final folder = folders[index];
        return FolderItem(
          folder: folder,
          onTap: () => _navigateToFolder(context, folder),
          onHide: () => _hideFolder(context, folder),
          onShow: () => _showFolder(context, folder),
        );
      },
    );
  }

  // Action methods
  void _refresh(BuildContext context) {
    final provider = Provider.of<FolderProvider>(context, listen: false);
    provider.refresh().then((_) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          DialogUtils.showSnackBar(context, 'Folder diperbarui');
        });
      }
    });
  }

  void _showHiddenFoldersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const HiddenFoldersDialog(),
    );
  }

  void _goBack(BuildContext context) {
    final provider = Provider.of<FolderProvider>(context, listen: false);
    provider.goBack();
  }

  void _goBackToStorageSelection(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const StorageSelectionScreen()),
    );
  }

  void _navigateToFolder(BuildContext context, FolderModel folder) {
    final provider = Provider.of<FolderProvider>(context, listen: false);
    provider.navigateToFolder(folder.path);
  }

  Future<void> _hideFolder(BuildContext context, FolderModel folder) async {
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: 'Sembunyikan Folder',
      content: 'Apakah Anda yakin ingin menyembunyikan folder "${folder.name}"?',
      confirmText: 'Ya, Sembunyikan',
      cancelText: 'Batal',
    );

    if (confirmed != true) return;

    final provider = Provider.of<FolderProvider>(context, listen: false);
    try {
      await provider.hideFolder(folder);
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          DialogUtils.showSnackBar(context, '${folder.name} berhasil disembunyikan');
        });
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Gagal menyembunyikan folder: $e', isError: true);
      }
    }
  }

  Future<void> _showFolder(BuildContext context, FolderModel folder) async {
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: 'Tampilkan Folder',
      content: 'Apakah Anda yakin ingin menampilkan folder "${folder.name}"?',
      confirmText: 'Ya, Tampilkan',
      cancelText: 'Batal',
    );

    if (confirmed != true) return;

    final provider = Provider.of<FolderProvider>(context, listen: false);
    try {
      await provider.showFolder(folder);
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          DialogUtils.showSnackBar(context, '${folder.name} berhasil ditampilkan');
        });
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Gagal menampilkan folder: $e', isError: true);
      }
    }
  }
}