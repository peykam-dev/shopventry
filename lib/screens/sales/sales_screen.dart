import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../models/sale.dart';
import '../../provider/auth_provider.dart';
import '../../provider/sales_provider.dart';
import '../../theme/app_theme.dart';
import '../record_sale/record_sale_screen.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  void _loadSales() {
    final authProvider = context.read<AuthProvider>();
    final salesProvider = context.read<SalesProvider>();
    if (authProvider.user != null) {
      salesProvider.loadSales(authProvider.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('sales_history'.tr()), elevation: 0),
      body: Consumer<SalesProvider>(
        builder: (context, salesProvider, _) {
          if (salesProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Summary Section
          final totalRevenue = salesProvider.getTotalRevenue();
          final totalProfit = salesProvider.getTotalProfit();

          return Column(
            children: [
              _buildSummaryHeader(context, totalRevenue, totalProfit),
              if (salesProvider.sales.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.receipt_long_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'no_sales_yet'.tr(),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _loadSales();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _groupSalesByDate(
                        salesProvider.sales,
                      ).keys.length,
                      itemBuilder: (context, index) {
                        final salesByDate = _groupSalesByDate(
                          salesProvider.sales,
                        );
                        final date = salesByDate.keys.toList()[index];
                        final sales = salesByDate[date]!;
                        return _buildDateSection(context, date, sales);
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const RecordSaleScreen()));
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Map<String, List<Sale>> _groupSalesByDate(List<Sale> sales) {
    final Map<String, List<Sale>> grouped = {};
    for (final sale in sales) {
      final dateKey = DateFormat('yyyy-MM-dd').format(sale.saleDate);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(sale);
    }
    return grouped;
  }

  Widget _buildDateSection(
    BuildContext context,
    String date,
    List<Sale> sales,
  ) {
    final totalAmount = sales.fold<double>(0, (sum, s) => sum + s.totalAmount);
    final totalProfit = sales.fold<double>(0, (sum, s) => sum + s.profitMade);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Amount: \$${totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Profit: \$${totalProfit.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ...List.generate(
          sales.length,
          (index) => _buildSaleItem(context, sales[index]),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSaleItem(BuildContext context, Sale sale) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(sale.productName),
        subtitle: Text(DateFormat('HH:mm').format(sale.saleDate)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${sale.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              '${sale.quantity} units',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(
    BuildContext context,
    double totalRevenue,
    double totalProfit,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.05),
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2))),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard(
              context,
              'total_revenue'.tr(),
              '\$${totalRevenue.toStringAsFixed(2)}',
              AppColors.primary,
              Icons.attach_money,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSummaryCard(
              context,
              'total_profit_summary'.tr(),
              '\$${totalProfit.toStringAsFixed(2)}',
              AppColors.secondary,
              Icons.trending_up,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
