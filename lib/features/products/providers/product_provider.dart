import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../../../data/dummy_data.dart';
import '../../../core/utils/eco_calculator.dart';
import 'package:uuid/uuid.dart';

/// Product state manager.
class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;

  List<ProductModel> get products => _filteredProducts.isEmpty && _searchQuery.isEmpty && _selectedCategory == 'All'
      ? _products
      : _filteredProducts;
  List<ProductModel> get allProducts => _products;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  /// Featured products.
  List<ProductModel> get featuredProducts =>
      _products.where((p) => p.isFeatured && !p.isSold).toList();

  /// Load products from dummy data.
  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    _products = List.from(DummyData.products);
    _filteredProducts = [];
    _isLoading = false;
    notifyListeners();
  }

  /// Filter by category.
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  /// Search products.
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    var result = List<ProductModel>.from(_products);

    // Category filter
    if (_selectedCategory != 'All') {
      result = result.where((p) => p.category == _selectedCategory).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((p) =>
        p.title.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query) ||
        p.category.toLowerCase().contains(query)
      ).toList();
    }

    _filteredProducts = result;
  }

  /// Get product by ID.
  ProductModel? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get products by seller ID.
  List<ProductModel> getProductsBySeller(String sellerId) {
    return _products.where((p) => p.sellerId == sellerId).toList();
  }

  /// Add a new product listing.
  void addProduct({
    required String title,
    required String description,
    required double price,
    required List<String> imageUrls,
    required String category,
    required String condition,
    required bool isUsed,
    required bool isSustainable,
    required String sellerId,
    required String sellerName,
    String? sellerPhotoUrl,
    double sellerLat = 12.9352,
    double sellerLon = 77.6245,
    String? sellerLocation,
  }) {
    final product = ProductModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      price: price,
      imageUrls: imageUrls.isEmpty
          ? ['https://picsum.photos/seed/${title.hashCode}/600/400']
          : imageUrls,
      category: category,
      condition: condition,
      isUsed: isUsed,
      isSustainable: isSustainable,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhotoUrl: sellerPhotoUrl,
      sellerLat: sellerLat,
      sellerLon: sellerLon,
      sellerLocation: sellerLocation,
      co2Saved: EcoCalculator.calculateCo2Saved(category),
    );

    _products.insert(0, product);
    _applyFilters();
    notifyListeners();
  }

  /// Mark product as sold.
  void markAsSold(String productId) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index] = _products[index].copyWith(isSold: true);
      notifyListeners();
    }
  }

  /// Clear filters.
  void clearFilters() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _filteredProducts = [];
    notifyListeners();
  }
}
