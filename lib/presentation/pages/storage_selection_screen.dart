import 'package:flutter/material.dart';
import 'package:lookapp/data/models/storage_location_model.dart';
import 'package:provider/provider.dart';
import '../providers/folder_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/search_app_bar.dart';
import '../widgets/storage_location_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import 'file_manager_screen.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/storage_repository.dart';
import 'auth_screen.dart';
import '../../themes/app_theme.dart';

class StorageSelectionScreen extends StatefulWidget {
  const StorageSelectionScreen({super.key});

  @override
  State<StorageSelectionScreen> createState() => _StorageSelectionScreenState();
}

class _StorageSelectionScreenState extends State<StorageSelectionScreen> {
  final StorageService _storageService = StorageService();
  final StorageRepository _storageRepository = StorageRepository();

  String? _currentUser;
  bool _isLoading = true;
  List<StorageLocation> _storageLocations = [];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      final user = await _storageService.getCurrentUser();
      final locations = _storageRepository.getStorageLocations();

      setState(() {
        _currentUser = user;
        _storageLocations = locations;
        _isLoading = false;
      });
    } catch (e) {
      _handleError('Gagal memuat data penyimpanan: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  List<StorageLocation> _getFilteredLocations(SearchProvider searchProvider) {
    if (!searchProvider.hasQuery()) return _storageLocations;

    return _storageLocations.where((location) {
      final name = location.name.toLowerCase();
      final path = location.path.toLowerCase();
      final query = searchProvider.query.toLowerCase();
      return name.contains(query) || path.contains(query);
    }).toList();
  }

  List<StorageLocation> _getSystemStorages(SearchProvider searchProvider) => 
      _getFilteredLocations(searchProvider)
          .where((location) => location.type == 'system')
          .toList();

  List<StorageLocation> _getUserStorages(SearchProvider searchProvider) => 
      _getFilteredLocations(searchProvider)
          .where((location) => location.type == 'user')
          .toList();

  Future<void> _navigateToFileManager(String storagePath) async {
    try {
      final isValid = await _storageRepository.validatePath(storagePath);

      if (!isValid) {
        _handleError('Path tidak ditemukan: $storagePath');
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Membuka penyimpanan...'),
            ],
          ),
        ),
      );

      final fileManagerProvider = FolderProvider();
      await fileManagerProvider.setInitialPath(storagePath);

      if (mounted) {
        Navigator.of(context).pop();
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider.value(
              value: fileManagerProvider,
              child: const FileManagerScreen(),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        _handleError('Gagal membuka penyimpanan: $e');
      }
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _storageService.logout();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      }
    }
  }

  Widget _buildUserInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            _currentUser ?? 'Pengguna',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih lokasi penyimpanan yang ingin dijelajahi:',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(SearchProvider searchProvider) {
    final filteredLocations = _getFilteredLocations(searchProvider);
    final systemStorages = _getSystemStorages(searchProvider);
    final userStorages = _getUserStorages(searchProvider);

    if (filteredLocations.isEmpty && searchProvider.hasQuery()) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'Tidak ada hasil untuk "${searchProvider.query}"',
        subtitle: 'Coba dengan kata kunci lain',
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (systemStorages.isNotEmpty) ...[
          const SectionHeader(title: 'Penyimpanan Sistem'),
          ...systemStorages.map(
            (location) => StorageLocationTile(
              location: location,
              onTap: () => _navigateToFileManager(location.path),
            ),
          ),
        ],

        if (userStorages.isNotEmpty) ...[
          const SectionHeader(title: 'Direktori Pengguna'),
          ...userStorages.map(
            (location) => StorageLocationTile(
              location: location,
              onTap: () => _navigateToFileManager(location.path),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchProvider(),
      child: Scaffold(
        appBar: SearchAppBar(
          title: 'Pilih Penyimpanan',
          hintText: 'Cari penyimpanan...',
          onLogout: _logout,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildUserInfo(),
                  ),
                  Expanded(
                    child: Consumer<SearchProvider>(
                      builder: (context, searchProvider, child) {
                        return _buildContent(searchProvider);
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}