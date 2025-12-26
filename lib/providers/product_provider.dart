import 'package:flutter/foundation.dart';
import 'package:inventory_app/database/database_manager.dart';
import 'package:inventory_app/models/product.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider() {
    if (kDebugMode) {
      print('[ProductProvider] Initializing ProductProvider...');
    }
    loadProducts();
  }
  final DatabaseManager _databaseManager = DatabaseManager();

  List<Product> _products = [];

  Product? _selectedProduct;

  bool _isLoading = false;

  String? _errorMessage;

  List<Product> get products => _products;

  Product? get selectedProduct => _selectedProduct;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setError(String? error) {
    _errorMessage = error;
    if (error != null) {
      if (kDebugMode) {
        print('[ProductProvider] Error: $error');
      }
    }
    notifyListeners();
  }
  Future<void> loadProducts() async {
    if (kDebugMode) {
      print('[ProductProvider] Loading all products...');
    }
    _setLoading(true);
    _setError(null);

    try {
      _products = await _databaseManager.getAllProducts();
      if (kDebugMode) {
        print('[ProductProvider] Loaded ${_products.length} products');
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        print('[ProductProvider] Error loading products: $e');
      }
      _setError('Failed to load products: $e');
    } finally {
      _setLoading(false);
    }
  }
  Future<Product?> searchProductByBarcode(String barcodeNo) async {
    if (kDebugMode) {
      print('[ProductProvider] Searching for product: $barcodeNo');
    }
    _setError(null);

    if (barcodeNo.trim().isEmpty) {
      _selectedProduct = null;
      notifyListeners();
      return null;
    }

    try {
      final product =
          await _databaseManager.getProductByBarcode(barcodeNo.trim());
      _selectedProduct = product;

      if (product != null) {
        if (kDebugMode) {
          print('[ProductProvider] Product found: ${product.productName}');
        }
      } else {
        if (kDebugMode) {
          print('[ProductProvider] Product not found');
        }
      }

      notifyListeners();
      return product;
    } on Exception catch (e) {
      if (kDebugMode) {
        print('[ProductProvider] Error searching product: $e');
      }
      _setError('Failed to search product: $e');
      return null;
    }
  }
  Future<bool> addProduct(Product product) async {
    if (kDebugMode) {
      print('[ProductProvider] Adding product: ${product.barcodeNo}');
    }

    _setLoading(true);
    _setError(null);

    try {
      await _databaseManager.insertProduct(product);
      if (kDebugMode) {
        print('[ProductProvider] Product added successfully');
      }
      await loadProducts();

      _selectedProduct = product;

      return true;
    } on Exception catch (e) {
      if (kDebugMode) {
        print('[ProductProvider] Error adding product: $e');
      }
      _setError('Failed to add product: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  Future<bool> updateProduct(Product product) async {
    if (kDebugMode) {
      print('[ProductProvider] Updating product: ${product.barcodeNo}');
    }
    _setLoading(true);
    _setError(null);

    try {
      final result = await _databaseManager.updateProduct(product);

      if (result > 0) {
        if (kDebugMode) {
          print('[ProductProvider] Product updated successfully');
        }
        await loadProducts();

        if (_selectedProduct?.barcodeNo == product.barcodeNo) {
          _selectedProduct = product;
        }

        return true;
      } else {
        if (kDebugMode) {
          print('[ProductProvider] No product was updated');
        }
        _setError('Product not found');
        return false;
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        print('[ProductProvider] Error updating product: $e');
      }
      _setError('Failed to update product: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  Future<bool> deleteProduct(String barcodeNo) async {
    if (kDebugMode) {
      print('[ProductProvider] Deleting product: $barcodeNo');
    }
    _setLoading(true);
    _setError(null);

    try {
      final result = await _databaseManager.deleteProduct(barcodeNo);

      if (result > 0) {
        if (kDebugMode) {
          print('[ProductProvider] Product deleted successfully');
        }
        if (_selectedProduct?.barcodeNo == barcodeNo) {
          _selectedProduct = null;
        }
        await loadProducts();
        return true;
      } else {
        if (kDebugMode) {
          print('[ProductProvider] No product was deleted');
        }
        _setError('Product not found');
        return false;
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        print('[ProductProvider] Error deleting product: $e');
      }
      _setError('Failed to delete product: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  void clearSelection() {
    if (kDebugMode) {
      print('[ProductProvider] Clearing selection');
    }
    _selectedProduct = null;
    notifyListeners();
  }
  void clearError() {
    _setError(null);
  }
  Future<int> getProductCount() async {
    return _databaseManager.getProductCount();
  }
  @override
  void dispose() {
    if (kDebugMode) {
      print('[ProductProvider] Disposing ProductProvider');
    }
    super.dispose();
  }
}
