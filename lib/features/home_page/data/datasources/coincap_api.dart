import 'package:crypto_list/features/home_page/data/models/coin_model.dart';
import 'package:dio/dio.dart';

class CoincapApi {
  final String baseUrl = 'https://api.coincap.io/v3';
  final Dio _dio = Dio();

  Future<List<CoinModel>> getCoins({int offset = 0, int limit = 15}) async {
    try {
      final response = await _dio.get(
        '$baseUrl/assets',
        queryParameters: {
          'offset': offset,
          'limit': limit,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer fee845f8302b2ce98006e4d8c588f9ae7e1f3ab894e64507b17bfd9e22612541',
          },
        ),
      );

      final List coinsList = response.data['data'] as List<dynamic>;
      return coinsList.map((coin) => CoinModel(
        id: coin['id'] ?? '',
        name: coin['name'] ?? '',
        priceUsd: coin['priceUsd'] ?? '0',
      )).toList();
    } catch (e) {
      print('Error fetching coins: $e');
      return [];
    }
  }
}