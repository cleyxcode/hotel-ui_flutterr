import '../api/api_client.dart';
import '../models/api_models.dart';

class CartService {
  CartService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<CartModel> fetchCart() async {
    final response = await _client.get('cart', auth: true);
    return CartModel.fromJson(_extractData(response));
  }

  Future<CartModel> addItem({
    required int productId,
    int quantity = 1,
    DateTime? checkIn,
    DateTime? checkOut,
  }) async {
    final response = await _client.post(
      'cart',
      auth: true,
      body: {
        'product_id': productId,
        'quantity': quantity,
        if (checkIn != null)
          'check_in': checkIn.toIso8601String().split('T').first,
        if (checkOut != null)
          'check_out': checkOut.toIso8601String().split('T').first,
      },
    );
    return CartModel.fromJson(_extractData(response));
  }

  Future<CartModel> updateItem({required int itemId, required int quantity}) async {
    final response = await _client.put(
      'cart/items/$itemId',
      auth: true,
      body: {'quantity': quantity},
    );
    return CartModel.fromJson(_extractData(response));
  }

  Future<CartModel> removeItem(int itemId) async {
    final response = await _client.delete('cart/items/$itemId', auth: true);
    return CartModel.fromJson(_extractData(response));
  }

  Future<void> clear() async {
    await _client.delete('cart', auth: true);
  }

  Future<OrderModel> checkout({
    int? addressId,
    Map<String, dynamic>? shippingAddress,
    double shippingCost = 0,
    String? notes,
  }) async {
    final response = await _client.post(
      'orders',
      auth: true,
      body: {
        if (addressId != null) 'address_id': addressId,
        if (shippingAddress != null) 'shipping_address': shippingAddress,
        'shipping_cost': shippingCost,
        if (notes != null) 'notes': notes,
      },
    );
    return OrderModel.fromJson(_extractData(response));
  }

  Map<String, dynamic> _extractData(dynamic response) {
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return response;
    }
    throw ApiException('Invalid cart response');
  }
}
