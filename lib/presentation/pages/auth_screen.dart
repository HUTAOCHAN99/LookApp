import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/folder_provider.dart';
import 'storage_selection_screen.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/password_utils.dart';
import '../../core/utils/dialog_utils.dart';
import '../../themes/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  AuthScreenState createState() => AuthScreenState();
}

class AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final StorageService _storageService = StorageService();
  
  late TabController _tabController;
  bool _isLoading = false;
  bool _isCheckingUser = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkExistingUser();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingUser() async {
    try {
      final credentials = await _storageService.getStoredCredentials();
      if (credentials.isEmpty) {
        setState(() {
          _isCheckingUser = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _tabController.animateTo(1);
          }
        });
      } else {
        setState(() {
          _isCheckingUser = false;
        });
      }
    } catch (e) {
      setState(() {
        _isCheckingUser = false;
      });
    }
  }

  Future<void> _login() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Username dan password harus diisi', isError: true);
      }
      return;
    }

    setState(() { _isLoading = true; });

    try {
      final success = await _storageService.loginUser(
        _usernameController.text, 
        _passwordController.text
      );
      
      if (mounted) {
        if (success) {
          _navigateToStorageSelection();
        } else {
          DialogUtils.showSnackBar(context, 'Username atau password salah', isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Error saat login: $e', isError: true);
      }
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _register() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Username dan password harus diisi', isError: true);
      }
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Password tidak cocok', isError: true);
      }
      return;
    }

    final validationError = PasswordUtils.validatePassword(_passwordController.text);
    if (validationError.isNotEmpty) {
      if (mounted) {
        DialogUtils.showSnackBar(context, validationError, isError: true);
      }
      return;
    }

    setState(() { _isLoading = true; });

    try {
      final success = await _storageService.registerUser(
        _usernameController.text, 
        _passwordController.text
      );
      
      if (mounted) {
        if (success) {
          DialogUtils.showSnackBar(context, 'Registrasi berhasil! Silakan login.');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _tabController.animateTo(0);
            }
          });
          _confirmPasswordController.clear();
        } else {
          DialogUtils.showSnackBar(context, 'Username sudah digunakan', isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Error saat registrasi: $e', isError: true);
      }
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  void _navigateToStorageSelection() {
    if (!mounted) return;
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider(
              create: (_) => FolderProvider(),
              child: const StorageSelectionScreen(),
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingUser) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Memuat...'),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Folder Hider'),
        backgroundColor: AppTheme.primaryColor,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Login'),
            Tab(text: 'Register'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoginTab(),
          _buildRegisterTab(),
        ],
      ),
    );
  }

  Widget _buildLoginTab() {
    return _buildAuthForm(
      title: 'Login',
      buttonText: 'Masuk',
      onPressed: _login,
      showConfirmPassword: false,
    );
  }

  Widget _buildRegisterTab() {
    return _buildAuthForm(
      title: 'Register',
      buttonText: 'Daftar',
      onPressed: _register,
      showConfirmPassword: true,
    );
  }

  Widget _buildAuthForm({
    required String title,
    required String buttonText,
    required VoidCallback onPressed,
    required bool showConfirmPassword,
  }) {
    return Container(
      padding: const EdgeInsets.all(30.0),
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lock_outline,
            size: 80,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: AppTheme.titleStyle,
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _usernameController,
            decoration: AppTheme.inputDecoration.copyWith(
              labelText: 'Username',
              prefixIcon: const Icon(Icons.person),
            ),
            textInputAction: showConfirmPassword ? TextInputAction.next : TextInputAction.done,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: AppTheme.inputDecoration.copyWith(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock),
            ),
            textInputAction: showConfirmPassword ? TextInputAction.next : TextInputAction.done,
            onSubmitted: showConfirmPassword ? null : (_) => onPressed(),
          ),
          if (showConfirmPassword) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: AppTheme.inputDecoration.copyWith(
                labelText: 'Konfirmasi Password',
                prefixIcon: const Icon(Icons.lock_outline),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onPressed(),
            ),
          ],
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : onPressed,
              style: AppTheme.primaryButtonStyle.copyWith(
                backgroundColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.disabled)) {
                      return Colors.grey;
                    }
                    return AppTheme.primaryColor;
                  },
                ),
              ),
              child: _isLoading 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}