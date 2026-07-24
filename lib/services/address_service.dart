import '../api/api_client.dart';
import '../models/api_models.dart';

class AddressService {
  AddressService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  final ApiClient _client;

  Future<List<AddressModel>> fetchAddresses() async {
    final response = await _client.get('addresses', auth: true);
    return _extractList(response).map(AddressModel.fromJson).toList();
  }

  Future<AddressModel> createAddress(Map<String, dynamic> body) async {
    final response = await _client.post('addresses', auth: true, body: body);
    return AddressModel.fromJson(_extractData(response));
  }

  Future<AddressModel> updateAddress(int id, Map<String, dynamic> body) async {
    final response = await _client.put('addresses/$id', auth: true, body: body);
    return AddressModel.fromJson(_extractData(response));
  }

  Future<void> deleteAddress(int id) async {
    await _client.delete('addresses/$id', auth: true);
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
    throw ApiException('Invalid address response');
  }
}
