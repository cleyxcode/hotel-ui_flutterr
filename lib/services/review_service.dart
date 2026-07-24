import '../api/api_client.dart';
import '../models/api_models.dart';

class ReviewService {
  ReviewService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<List<ReviewModel>> fetchReviews(String slug) async {
    final response = await _client.get('products/$slug/reviews');
    return _extractList(response).map(ReviewModel.fromJson).toList();
  }

  Future<ReviewModel> submitReview({
    required String slug,
    required int rating,
    String? comment,
  }) async {
    final response = await _client.post(
      'products/$slug/reviews',
      auth: true,
      body: {
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
      },
    );
    return ReviewModel.fromJson(_extractData(response));
  }

  List<Map<String, dynamic>> _extractList(dynamic response) {
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      }
    }
    if (response is List) {
      return response.whereType<Map<String, dynamic>>().toList();
    }
    return const [];
  }

  Map<String, dynamic> _extractData(dynamic response) {
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return response;
    }
    throw ApiException('Invalid review response');
  }
}
