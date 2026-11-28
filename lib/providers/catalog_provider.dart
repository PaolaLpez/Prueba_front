import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/services/product_service.dart';

class CatalogProvider extends ChangeNotifier {
  final ProductService _productService;

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<String> _categories = ['Todos'];
  String _selectedCategory = 'Todos';
  List<String> _companies = ['Todas'];
  String _selectedCompany = 'Todas';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  CatalogProvider({ProductService? productService})
      : _productService = productService ?? ProductService();

  List<ProductModel> get products => _filteredProducts;
  List<ProductModel> get allProducts => _allProducts;
  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  List<String> get companies => _companies;
  String get selectedCompany => _selectedCompany;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int getCountForCategory(String category) {
    if (category == 'Todos') return _allProducts.length;
    return _allProducts.where((p) =>
      p.categoria.toLowerCase() == category.toLowerCase() ||
      (category == 'Servicios y Recargas' && (p.categoria == '0' || p.categoria.isEmpty))
    ).length;
  }

  int getCountForCompany(String company) {
    if (company == 'Todas') return _allProducts.length;
    return _allProducts.where((p) =>
      p.companiaDetectada.toLowerCase() == company.toLowerCase()
    ).length;
  }

  /// Carga el catálogo de productos dinámicamente desde la API de GestoPago
  Future<void> loadCatalog({String? token, bool forceRefresh = false}) async {
    if (_allProducts.isNotEmpty && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = await _productService.getProducts(token: token);
      _allProducts = items;

      // Extraer categorías únicas
      final catSet = <String>{'Todos'};
      final compSet = <String>{'Todas'};

      for (final p in items) {
        if (p.categoria.isNotEmpty && p.categoria != '0') {
          catSet.add(p.categoria);
        } else {
          catSet.add('Servicios y Recargas');
        }
        compSet.add(p.companiaDetectada);
      }
      _categories = catSet.toList();
      _companies = compSet.toList();

      // Ordenar productos por precio para priorizar montos bajos ($5, $10, etc.)
      _allProducts.sort((a, b) => a.precio.compareTo(b.precio));

      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Selecciona una categoría de filtro
  void setCategory(String category) {
    _selectedCategory = category;
    if (category != 'Todos') {
      _selectedCompany = 'Todas';
    }
    _applyFilters();
    notifyListeners();
  }

  /// Selecciona una compañía o empresa de filtro
  void setCompany(String company) {
    _selectedCompany = company;
    if (company != 'Todas') {
      _selectedCategory = 'Todos';
    }
    _applyFilters();
    notifyListeners();
  }

  /// Restablece todos los filtros
  void resetFilters() {
    _selectedCategory = 'Todos';
    _selectedCompany = 'Todas';
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  /// Actualiza la búsqueda por texto
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Aplica filtros combinados de búsqueda, categoría y compañía
  void _applyFilters() {
    _filteredProducts = _allProducts.where((product) {
      // Filtro de categoría
      final matchesCategory = _selectedCategory == 'Todos' ||
          product.categoria.toLowerCase() == _selectedCategory.toLowerCase() ||
          (_selectedCategory == 'Servicios y Recargas' && (product.categoria == '0' || product.categoria.isEmpty));

      // Filtro de compañía
      final matchesCompany = _selectedCompany == 'Todas' ||
          product.companiaDetectada.toLowerCase() == _selectedCompany.toLowerCase();

      // Filtro de texto
      final matchesQuery = _searchQuery.isEmpty ||
          product.nombre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.companiaDetectada.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (product.descripcion?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      return matchesCategory && matchesCompany && matchesQuery;
    }).toList();

    // Ordenar ascendentemente por precio para que aparezcan primero las opciones de $5, $10, etc.
    _filteredProducts.sort((a, b) => a.precio.compareTo(b.precio));
  }
}
