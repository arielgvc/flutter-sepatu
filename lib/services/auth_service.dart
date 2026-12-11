import '../models/user.dart';
import 'api_client.dart';

/// Autentikasi ke backend (api-sepatu) yang menyimpan akun di Neon.
/// Token JWT disimpan di [ApiClient]; sesi hilang saat aplikasi ditutup.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiClient _api = ApiClient.instance;

  AppUser? currentUser;

  bool get isLoggedIn => currentUser != null;

  /// Melempar [ApiException] jika email/password salah atau server bermasalah.
  Future<void> login(String email, String password) async {
    final data = await _api.post('/api/auth/login', {
      'email': email.trim(),
      'password': password,
    }) as Map<String, dynamic>;
    _api.token = data['token'] as String;
    currentUser = AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Melempar [ApiException] (mis. 409) jika email sudah terdaftar.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    await _api.post('/api/auth/register', {
      'nama': name.trim(),
      'email': email.trim(),
      'password': password,
      'phone': phone.trim(),
    });
  }

  Future<ProfileStats> fetchStats() async {
    final data = await _api.get('/api/profile/stats') as Map<String, dynamic>;
    return ProfileStats.fromJson(data);
  }

  void logout() {
    currentUser = null;
    _api.token = null;
  }
}
