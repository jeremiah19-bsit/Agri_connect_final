import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ProductModel> _products = [];
  bool _isLoading = false;

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchAllProducts() async {
    _isLoading = true;
    notifyListeners();

    final snapshot = await _firestore.collection('products').orderBy('createdAt', descending: true).get();
    _products = snapshot.docs.map((doc) => ProductModel.fromMap(doc.id, doc.data())).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchFarmerProducts(String farmerId) async {
    _isLoading = true;
    notifyListeners();

    final snapshot = await _firestore.collection('products').where('farmerId', isEqualTo: farmerId).orderBy('createdAt', descending: true).get();
    _products = snapshot.docs.map((doc) => ProductModel.fromMap(doc.id, doc.data())).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<String> addProduct({
    required String farmerId,
    required String farmerName,
    required String name,
    required String description,
    required double price,
    required int quantity,
    required dynamic imageFile,
  }) async {
    try {
      final imageUrl = '';
      final product = ProductModel(
        id: '',
        farmerId: farmerId,
        farmerName: farmerName,
        name: name,
        description: description,
        price: price,
        quantity: quantity,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      final docRef = await _firestore.collection('products').add(product.toMap());
      await _firestore.collection('products').doc(docRef.id).update({'id': docRef.id});
      return 'success';
    } catch (e) {
      return 'Failed to add product: $e';
    }
  }

  Future<String> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
      _products.removeWhere((product) => product.id == productId);
      notifyListeners();
      return 'success';
    } catch (e) {
      return 'Failed to delete product: $e';
    }
  }
}
