import '../api/api_client.dart';
import '../models/api_models.dart';

class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<({UserModel user, String token})> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      'auth/login',
      body: {
        'email': email,
        'password': password,
        'device_name': 'flutter',
      },
    ) as Map<String, dynamic>;

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    await _client.setToken(token);

    return (
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: token,
    );
  }

  Future<({UserModel user, String token})> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
  }) async {
    final response = await _client.post(
      'auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        if (phone != null) 'phone': phone,
      },
    ) as Map<String, dynamic>;

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    await _client.setToken(token);

    return (
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: token,
    );
  }

  Future<UserModel?> me() async {
    if (!_client.isLoggedIn) return null;
    final response = await _client.get('auth/me', auth: true);
    if (response is Map<String, dynamic>) {
      final data = response['data'] ?? response;
      return UserModel.fromJson(data as Map<String, dynamic>);
    }
    return null;
  }

  Future<UserModel> updateProfile({
    required String name,
    String? phone,
  }) async {
    final response = await _client.put(
      'auth/profile',
      auth: true,
      body: {
        'name': name,
        if (phone != null) 'phone': phone,
      },
    ) as Map<String, dynamic>;

    final data = response['data'] ?? response;
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _client.put(
      'auth/password',
      auth: true,
      body: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<void> logout() async {
    try {
      if (_client.isLoggedIn) {
        await _client.post('auth/logout', auth: true);
      }
    } finally {
      await _client.setToken(null);
    }
  }
}
