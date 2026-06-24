import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/open_food_facts_service.dart';

class ProductProvider extends ChangeNotifier {
  final OpenFoodFactsService _service = OpenFoodFactsService();
  Product? _product;
  bool _isLoading = false;
  String? _error;

  Product? get product => _product;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProduct(String barcode) async {
    _isLoading = true;
    _product = null;
    _error = null;
    notifyListeners();

    try {
      _product = await _service.getProductByBarcode(barcode);
    } on ProductNotFoundException catch (e) {
      _error = e.toString();
    } on NetworkException catch (e) {
      _error = e.toString();
    } on ApiException catch (e) {
      _error = e.toString();
    } catch (e) {
      _error = 'Erreur inattendue : $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void reset() {
    _product = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
