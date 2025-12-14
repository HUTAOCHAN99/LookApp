import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/folder_provider.dart';
import 'file_manager_screen.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/password_utils.dart';
import '../../core/utils/dialog_utils.dart';
import '../../themes/app_theme.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  PasswordScreenState createState() => PasswordScreenState();
}

class PasswordScreenState extends State<PasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final StorageService _storageService = StorageService();
  bool _isFirstTime = true;
  String _storedPassword = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkFirstTime();
  }

  Future<void> _checkFirstTime() async {
    setState(() {
      _isLoading = true;
    });
    
    final savedPassword = await _storageService.getPassword();
    
    if (mounted) {
      setState(() {
        _isFirstTime = (savedPassword == null || savedPassword.isEmpty);
        _storedPassword = savedPassword ?? '';
        _isLoading = false;
      });
    }
  }

  Future<void> _setPassword() async {
    final validationError = PasswordUtils.validatePassword(_passwordController.text);
    if (validationError.isNotEmpty) {
      if (mounted) {
        DialogUtils.showSnackBar(context, validationError, isError: true);
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _storageService.setPassword(_passwordController.text);
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Password berhasil diset!');
        _navigateToMain();
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showSnackBar(context, 'Error: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _verifyPassword() {
    if (_passwordController.text == _storedPassword) {
      _navigateToMain();
    } else {
      DialogUtils.showSnackBar(context, 'Password salah!', isError: true);
    }
  }

  void _navigateToMain() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider(
          create: (_) => FolderProvider(),
          child: const FileManagerScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Folder Hider - Login'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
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
                    _isFirstTime ? 'Buat Password Baru' : 'Masukkan Password',
                    style: AppTheme.titleStyle,
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: AppTheme.inputDecoration.copyWith(
                      labelText: 'Password',
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              if (_isFirstTime) {
                                _setPassword();
                              } else {
                                _verifyPassword();
                              }
                            },
                      style: AppTheme.primaryButtonStyle,
                      child: Text(
                        _isFirstTime ? 'Set Password' : 'Masuk',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}