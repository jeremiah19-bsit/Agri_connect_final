import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchBuyerOrders(String buyerId) async {
    _isLoading = true;
    notifyListeners();

    final snapshot = await _firestore
        .collection('orders')
        .where('buyerId', isEqualTo: buyerId)
        .orderBy('orderDate', descending: true)
        .get();

    _orders = snapshot.docs.map((doc) => OrderModel.fromMap(doc.id, doc.data())).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchFarmerOrders(String farmerId) async {
    _isLoading = true;
    notifyListeners();

    final snapshot = await _firestore
        .collection('orders')
        .where('farmerId', isEqualTo: farmerId)
        .orderBy('orderDate', descending: true)
        .get();

    _orders = snapshot.docs.map((doc) => OrderModel.fromMap(doc.id, doc.data())).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<String> placeOrder({
    required String productId,
    required String productName,
    required String buyerId,
    required String buyerName,
    required String farmerId,
    required String farmerName,
    required int quantity,
    required double totalPrice,
  }) async {
    try {
      final order = OrderModel(
        id: '',
        productId: productId,
        productName: productName,
        buyerId: buyerId,
        buyerName: buyerName,
        farmerId: farmerId,
        farmerName: farmerName,
        quantity: quantity,
        totalPrice: totalPrice,
        status: 'pending',
        orderDate: DateTime.now(),
      );

      final docRef = await _firestore.collection('orders').add(order.toMap());
      await _firestore.collection('orders').doc(docRef.id).update({'id': docRef.id});

      return 'success';
    } catch (e) {
      return 'Failed to place order: $e';
    }
  }

  Future<String> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus,
        'updatedAt': DateTime.now(),
      });
      return 'success';
    } catch (e) {
      return 'Failed to update order: $e';
    }
  }
}