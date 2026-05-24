import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> addProduct(Product product) async {
    try {
      final docRef = await _firestore
          .collection('products')
          .add(product.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _firestore
          .collection('products')
          .doc(product.id)
          .update(product.toFirestore());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Product>> getProductsStream(String userId) {
    return _firestore
        .collection('products')
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(),
        );
  }

  Future<List<Product>> getProducts(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('userId', isEqualTo: userId)
          .orderBy('updatedAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Product>> searchProducts(String userId, String query) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('userId', isEqualTo: userId)
          .get();

      final products = snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .toList();
      return products
          .where(
            (p) =>
                p.name.toLowerCase().contains(query.toLowerCase()) ||
                p.sku.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  List<Product> getLowStockProducts(
    List<Product> products, {
    int threshold = 5,
  }) {
    return products.where((p) => p.quantity <= threshold).toList();
  }

  double getTotalStockValue(List<Product> products) {
    return products.fold(0.0, (total, p) => total + p.totalValue);
  }

  double getEstimatedProfit(List<Product> products) {
    return products.fold(
      0.0,
      (total, p) => total + (p.profitPerUnit * p.quantity),
    );
  }
}
