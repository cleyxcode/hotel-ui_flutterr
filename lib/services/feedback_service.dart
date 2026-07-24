import '../api/api_client.dart';

class FeedbackService {
  FeedbackService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<void> submit({
    required String message,
    String? name,
    String? email,
  }) async {
    await _client.post(
      'feedback',
      body: {
        'message': message,
        if (name != null && name.isNotEmpty) 'name': name,
        if (email != null && email.isNotEmpty) 'email': email,
      },
      auth: ApiClient.instance.isLoggedIn,
    );
  }
}
