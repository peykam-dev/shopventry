import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../provider/auth_provider.dart';
import '../../provider/product_provider.dart';
import '../../provider/sales_provider.dart';
import '../../provider/navigation_provider.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final authProvider = context.read<AuthProvider>();
    final productProvider = context.read<ProductProvider>();
    final salesProvider = context.read<SalesProvider>();

    if (authProvider.user != null) {
      productProvider.loadProducts(authProvider.user!.uid);
      salesProvider.loadSales(authProvider.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        _loadData();
      },
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: Text('dashboard'.tr()),
            elevation: 0,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Consumer<SalesProvider>(
                  builder: (context, salesProvider, _) {
                    final totalRevenue = salesProvider.getTotalRevenue();
                    final totalProfit = salesProvider.getTotalProfit();

                    return Column(
                      children: [
                        _buildStatCard(
                          context,
                          'total_revenue'.tr(),
                          '\$${totalRevenue.toStringAsFixed(2)}',
                          AppColors.primary,
                          Icons.attach_money,
                        ),
                        const SizedBox(height: 16),
                        _buildStatCard(
                          context,
                          'total_profit'.tr(),
                          '\$${totalProfit.toStringAsFixed(2)}',
                          Colors.green,
                          Icons.trending_up,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Stock Value Card
                Consumer<ProductProvider>(
                  builder: (context, productProvider, _) {
                    final stockValue = productProvider.getTotalStockValue();
                    return _buildStatCard(
                      context,
                      'stock_value'.tr(),
                      '\$${stockValue.toStringAsFixed(2)}',
                      AppColors.secondary,
                      Icons.inventory_2_outlined,
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Low Stock Alerts
                Consumer<ProductProvider>(
                  builder: (context, productProvider, _) {
                    final lowStockProducts = productProvider
                        .getLowStockProducts();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'low_stock_alerts'.tr(),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            if (lowStockProducts.isNotEmpty)
                              TextButton(
                                onPressed: () {
                                  context.read<NavigationProvider>().setIndex(
                                    1,
                                  );
                                },
                                child: Text('view_all'.tr()),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (lowStockProducts.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: Text(
                                  'No low stock alerts',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: lowStockProducts.length,
                            itemBuilder: (context, index) {
                              final product = lowStockProducts[index];
                              return _buildLowStockItem(context, product);
                            },
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Recent Transactions
                Consumer<SalesProvider>(
                  builder: (context, salesProvider, _) {
                    final recentSales = salesProvider.getRecentSales(limit: 5);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'recent_transactions'.tr(),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        if (recentSales.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: Text(
                                  'no_sales_yet'.tr(),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: recentSales.length,
                            itemBuilder: (context, index) {
                              final sale = recentSales[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(sale.productName),
                                  subtitle: Text(
                                    DateFormat(
                                      'yyyy-MM-dd HH:mm',
                                    ).format(sale.saleDate),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '\$${sale.totalAmount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Qty: ${sale.quantity}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockItem(BuildContext context, Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.warning_outlined,
            color: Colors.red,
            size: 20,
          ),
        ),
        title: Text(product.name),
        subtitle: Text('SKU: ${product.sku}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${product.quantity} left',
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Low Stock'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
