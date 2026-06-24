import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/product.dart';

class OpenFoodFactsService {
  Future<Product> getProductByBarcode(String barcode) async {
    try {
      final response = await http
          .get(Uri.parse('${AppConstants.baseUrl}$barcode.json'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['status'] == 1) {
          return Product.fromJson(barcode, data);
        } else {
          throw ProductNotFoundException(barcode);
        }
      } else {
        throw ApiException('Erreur API : ${response.statusCode}');
      }
    } on ProductNotFoundException {
      rethrow;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        'Impossible de contacter le serveur. Vérifiez votre connexion.',
      );
    }
  }
}

class ProductNotFoundException implements Exception {
  final String barcode;
  ProductNotFoundException(this.barcode);

  @override
  String toString() => 'Produit $barcode introuvable.';
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);

  @override
  String toString() => message;
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
