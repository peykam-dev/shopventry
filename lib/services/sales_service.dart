import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sale.dart';

class SalesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> recordSale(Sale sale) async {
    try {
      final docRef = await _firestore
          .collection('sales')
          .add(sale.toFirestore());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Sale>> getSalesStream(String userId) {
    return _firestore
        .collection('sales')
        .where('userId', isEqualTo: userId)
        .orderBy('saleDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Sale.fromFirestore(doc)).toList(),
        );
  }

  Future<List<Sale>> getSales(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('sales')
          .where('userId', isEqualTo: userId)
          .orderBy('saleDate', descending: true)
          .get();
      return snapshot.docs.map((doc) => Sale.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Sale>> getSalesByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('sales')
          .where('userId', isEqualTo: userId)
          .where('saleDate', isGreaterThanOrEqualTo: startDate)
          .where('saleDate', isLessThanOrEqualTo: endDate)
          .orderBy('saleDate', descending: true)
          .get();
      return snapshot.docs.map((doc) => Sale.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  double getTotalRevenue(List<Sale> sales) {
    return sales.fold(0.0, (total, s) => total + s.totalAmount);
  }

  double getTotalProfit(List<Sale> sales) {
    return sales.fold(0.0, (total, s) => total + s.profitMade);
  }

  int getTotalItemsSold(List<Sale> sales) {
    return sales.fold(0, (total, s) => total + s.quantity);
  }

  List<Sale> getRecentSales(List<Sale> sales, {int limit = 10}) {
    return sales.take(limit).toList();
  }
}
