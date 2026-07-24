import '../api/api_client.dart';
import '../models/api_models.dart';

class OrderService {
  OrderService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<List<OrderModel>> fetchOrders({int perPage = 50}) async {
    final response = await _client.get(
      'orders',
      auth: true,
      query: {'per_page': perPage},
    );
    return _extractList(response).map(OrderModel.fromJson).toList();
  }

  Future<OrderModel> fetchOrder(int id) async {
    final response = await _client.get('orders/$id', auth: true);
    return OrderModel.fromJson(_extractData(response));
  }

  Future<OrderModel> payOrder(int id) async {
    final response = await _client.post('orders/$id/pay', auth: true);
    return OrderModel.fromJson(_extractData(response));
  }

  Future<OrderModel> cancelOrder(int id) async {
    final response = await _client.post('orders/$id/cancel', auth: true);
    return OrderModel.fromJson(_extractData(response));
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
    throw ApiException('Invalid order response');
  }
}
