import 'hash_service.dart';
import 'secure_storage_service.dart';

class AuthService {
  final HashService _hashService = HashService();
  final SecureStorageService _storageService = SecureStorageService();

  static const String _emailKey = "user_email";
  static const String _passwordKey = "user_password_hash";

  // 🔐 REGISTRO
  Future<bool> register(String email, String password) async {
    final existingEmail = await _storageService.read(_emailKey);

    // Si ya existe usuario, no permitir registrar otro
    if (existingEmail != null) {
      return false;
    }

    final hashedPassword = _hashService.hashPassword(password);

    await _storageService.save(_emailKey, email);
    await _storageService.save(_passwordKey, hashedPassword);

    return true;
  }

  // 🔐 LOGIN
  Future<bool> login(String email, String password) async {
    final storedEmail = await _storageService.read(_emailKey);
    final storedPasswordHash = await _storageService.read(_passwordKey);

    if (storedEmail == null || storedPasswordHash == null) {
      return false;
    }

    final hashedInputPassword = _hashService.hashPassword(password);

    return email == storedEmail &&
           hashedInputPassword == storedPasswordHash;
  }

  // 🚪 LOGOUT (opcional)
  Future<void> logout() async {
    await _storageService.delete(_emailKey);
    await _storageService.delete(_passwordKey);
  }
}
