import '../api/api_client.dart';
import '../models/api_models.dart';

class ProductService {
  ProductService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<List<ProductModel>> fetchProducts({
    String? type,
    String? search,
    String? category,
    String? tag,
    String? tags,
    bool? featured,
    bool? popular,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    double? maxDistance,
    String sort = 'newest',
    int perPage = 50,
  }) async {
    final query = <String, dynamic>{
      'per_page': perPage,
      'sort': sort,
      if (type != null) 'type': type,
      if (search != null && search.isNotEmpty) 'search': search,
      if (category != null) 'category': category,
      if (tag != null) 'tag': tag,
      if (tags != null) 'tags': tags,
      if (featured == true) 'featured': 1,
      if (popular == true) 'popular': 1,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (minRating != null) 'min_rating': minRating,
      if (maxDistance != null) 'max_distance': maxDistance,
    };

    final response = await _client.get('products', query: query);
    final list = _extractList(response);
    return list.map(ProductModel.fromJson).toList();
  }

  Future<ProductModel> fetchProduct(String slug) async {
    final response = await _client.get('products/$slug');
    final data = _extractData(response);
    return ProductModel.fromJson(data);
  }

  Future<List<TagModel>> fetchTags({String? type}) async {
    final response = await _client.get(
      'tags',
      query: {
        if (type != null) 'type': type,
      },
    );
    final list = _extractList(response);
    return list.map(TagModel.fromJson).toList();
  }

  Future<Map<String, dynamic>> fetchHome() async {
    final response = await _client.get('home') as Map<String, dynamic>;
    return (response['data'] as Map<String, dynamic>?) ?? response;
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
    throw ApiException('Invalid product response');
  }
}
