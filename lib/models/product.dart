import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final int quantity;
  final double buyPrice;
  final double sellPrice;
  final List<String> imageUrls;
  final String sku;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userId;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.buyPrice,
    required this.sellPrice,
    required this.imageUrls,
    required this.sku,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
  });

  double get profitPerUnit => sellPrice - buyPrice;
  double get profitMargin => (profitPerUnit / buyPrice) * 100;
  double get totalValue => quantity * buyPrice;

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      quantity: data['quantity'] ?? 0,
      buyPrice: (data['buyPrice'] ?? 0).toDouble(),
      sellPrice: (data['sellPrice'] ?? 0).toDouble(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      sku: data['sku'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'quantity': quantity,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
      'imageUrls': imageUrls,
      'sku': sku,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'userId': userId,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? category,
    int? quantity,
    double? buyPrice,
    double? sellPrice,
    List<String>? imageUrls,
    String? sku,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      imageUrls: imageUrls ?? this.imageUrls,
      sku: sku ?? this.sku,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }
}
