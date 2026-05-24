import 'package:flutter/material.dart';
import '../models/sale.dart';
import '../services/sales_service.dart';

class SalesProvider extends ChangeNotifier {
  final SalesService _salesService = SalesService();
  List<Sale> _sales = [];
  bool _isLoading = false;
  String? _error;

  List<Sale> get sales => _sales;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSales(String userId) async {
    _isLoading = true;
    // notifyListeners();

    try {
      _sales = await _salesService.getSales(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> recordSale(Sale sale) async {
    try {
      await _salesService.recordSale(sale);
      _sales.insert(0, sale);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  double getTotalRevenue() {
    return _salesService.getTotalRevenue(_sales);
  }

  double getTotalProfit() {
    return _salesService.getTotalProfit(_sales);
  }

  int getTotalItemsSold() {
    return _salesService.getTotalItemsSold(_sales);
  }

  List<Sale> getRecentSales({int limit = 10}) {
    return _salesService.getRecentSales(_sales, limit: limit);
  }

  List<Sale> getSalesByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return _sales
        .where((s) => s.saleDate.isAfter(startOfDay) && s.saleDate.isBefore(endOfDay))
        .toList();
  }
}
