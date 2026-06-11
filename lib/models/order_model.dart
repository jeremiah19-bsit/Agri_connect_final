import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String productId;
  final String productName;
  final String buyerId;
  final String buyerName;
  final String farmerId;
  final String farmerName;
  final int quantity;
  final double totalPrice;
  final String status; // pending, accepted, shipped, delivered, cancelled
  final DateTime orderDate;
  final DateTime? updatedAt;

  OrderModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.buyerId,
    required this.buyerName,
    required this.farmerId,
    required this.farmerName,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.orderDate,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'farmerId': farmerId,
      'farmerName': farmerName,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'status': status,
      'orderDate': orderDate,
      'updatedAt': updatedAt ?? DateTime.now(),
    };
  }

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final orderDateValue = map['orderDate'];
    DateTime orderDate;
    if (orderDateValue is DateTime) {
      orderDate = orderDateValue;
    } else if (orderDateValue is Timestamp) {
      orderDate = orderDateValue.toDate();
    } else {
      orderDate = DateTime.now();
    }

    final updatedAtValue = map['updatedAt'];
    DateTime? updatedAt;
    if (updatedAtValue is DateTime) {
      updatedAt = updatedAtValue;
    } else if (updatedAtValue is Timestamp) {
      updatedAt = updatedAtValue.toDate();
    }

    return OrderModel(
      id: id,
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      buyerId: map['buyerId'] ?? '',
      buyerName: map['buyerName'] ?? '',
      farmerId: map['farmerId'] ?? '',
      farmerName: map['farmerName'] ?? '',
      quantity: map['quantity'] ?? 0,
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      orderDate: orderDate,
      updatedAt: updatedAt,
    );
  }
}