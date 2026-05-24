import 'package:cloud_firestore/cloud_firestore.dart';

class Sale {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final double salePrice;
  final double totalAmount;
  final double profitMade;
  final DateTime saleDate;
  final String userId;

  Sale({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.salePrice,
    required this.totalAmount,
    required this.profitMade,
    required this.saleDate,
    required this.userId,
  });

  factory Sale.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Sale(
      id: doc.id,
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      quantity: data['quantity'] ?? 0,
      salePrice: (data['salePrice'] ?? 0).toDouble(),
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      profitMade: (data['profitMade'] ?? 0).toDouble(),
      saleDate: (data['saleDate'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'salePrice': salePrice,
      'totalAmount': totalAmount,
      'profitMade': profitMade,
      'saleDate': saleDate,
      'userId': userId,
    };
  }
}
