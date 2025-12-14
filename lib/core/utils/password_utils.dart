import 'package:lookapp/core/constants/app_constants.dart';

class PasswordUtils {
  static bool isValidPassword(String password) {
    return password.length >= AppConstants.minPasswordLength;
  }

  static String validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    if (password.length < AppConstants.minPasswordLength) {
      return 'Password harus minimal ${AppConstants.minPasswordLength} karakter';
    }
    return '';
  }
}