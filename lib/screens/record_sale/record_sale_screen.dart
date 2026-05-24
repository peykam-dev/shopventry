import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../models/sale.dart';
import '../../provider/auth_provider.dart';
import '../../provider/product_provider.dart';
import '../../provider/sales_provider.dart';
import '../../theme/app_theme.dart';

class RecordSaleScreen extends StatefulWidget {
  const RecordSaleScreen({super.key});

  @override
  State<RecordSaleScreen> createState() => _RecordSaleScreenState();
}

class _RecordSaleScreenState extends State<RecordSaleScreen> {
  Product? _selectedProduct;
  late TextEditingController _quantityController;
  late TextEditingController _salePriceController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController();
    _salePriceController = TextEditingController();

    _quantityController.addListener(_onInputChanged);
    _salePriceController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    setState(() {});
  }

  void _showProductPicker(
    BuildContext context,
    ProductProvider productProvider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _ProductPickerSheet(
          products: productProvider.products,
          onSelected: (product) {
            setState(() {
              _selectedProduct = product;
              _salePriceController.text = product.sellPrice.toString();
            });
            Navigator.pop(context);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('record_sale'.tr())),
      body: Consumer2<ProductProvider, AuthProvider>(
        builder: (context, productProvider, authProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Selection
                Text(
                  'Select Product',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _showProductPicker(context, productProvider),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedProduct?.name ?? 'Choose product'.tr(),
                          style: TextStyle(
                            color: _selectedProduct == null
                                ? Colors.grey[600]
                                : Colors.black,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_selectedProduct != null) ...[
                  // Product Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Product Details',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('In Stock'),
                                  Text(
                                    '${_selectedProduct!.quantity}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Cost Price'),
                                  Text(
                                    '\$${_selectedProduct!.buyPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Sell Price'),
                                  Text(
                                    '\$${_selectedProduct!.sellPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Quantity
                  Text(
                    'quantity_to_sell'.tr(),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _quantityController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      hintText: 'Enter quantity',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),
                  // Sale Price
                  Text(
                    'sale_price'.tr(),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _salePriceController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixText: '\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Summary
                  _buildProfitSummary(),
                  const SizedBox(height: 24),
                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _recordSale,
                      child: Text('record'.tr()),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfitSummary() {
    if (_selectedProduct == null ||
        _quantityController.text.isEmpty ||
        _salePriceController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final salePrice = double.tryParse(_salePriceController.text) ?? 0;

    if (quantity == 0 || salePrice == 0) {
      return const SizedBox.shrink();
    }

    final totalAmount = salePrice * quantity;
    final costAmount = _selectedProduct!.buyPrice * quantity;
    final profitMade = totalAmount - costAmount;

    return Card(
      color: AppColors.primary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'confirmation_summary'.tr(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Selling $quantity units'),
                Text(
                  '× \$${salePrice.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Amount'),
                Text(
                  '\$${totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('estimated_profit'.tr()),
                Text(
                  '\$${profitMade.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: profitMade > 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _recordSale() async {
    if (_selectedProduct == null ||
        _quantityController.text.isEmpty ||
        _salePriceController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final quantity = int.tryParse(_quantityController.text);
    final salePrice = double.tryParse(_salePriceController.text);

    if (quantity == null || salePrice == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    if (quantity > _selectedProduct!.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity exceeds available stock')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final salesProvider = context.read<SalesProvider>();
    final productProvider = context.read<ProductProvider>();

    final totalAmount = salePrice * quantity;
    final costAmount = _selectedProduct!.buyPrice * quantity;
    final profitMade = totalAmount - costAmount;

    final sale = Sale(
      id: '',
      productId: _selectedProduct!.id,
      productName: _selectedProduct!.productName,
      quantity: quantity,
      salePrice: salePrice,
      totalAmount: totalAmount,
      profitMade: profitMade,
      saleDate: DateTime.now(),
      userId: authProvider.user!.uid,
    );

    try {
      // Record sale
      await salesProvider.recordSale(sale);

      // Update product quantity
      final updatedProduct = _selectedProduct!.copyWith(
        quantity: _selectedProduct!.quantity - quantity,
        updatedAt: DateTime.now(),
      );
      await productProvider.updateProduct(updatedProduct);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Sale recorded! Profit: \$${profitMade.toStringAsFixed(2)}',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _salePriceController.dispose();
    super.dispose();
  }
}

class _ProductPickerSheet extends StatefulWidget {
  final List<Product> products;
  final Function(Product) onSelected;

  const _ProductPickerSheet({
    super.key,
    required this.products,
    required this.onSelected,
  });

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  late List<Product> _filteredProducts;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _filteredProducts = widget.products;
    _searchController = TextEditingController();
  }

  void _filterProducts(String query) {
    setState(() {
      _filteredProducts = widget.products
          .where(
            (p) =>
                p.name.toLowerCase().contains(query.toLowerCase()) ||
                p.sku.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          TextField(
            controller: _searchController,
            onChanged: _filterProducts,
            decoration: InputDecoration(
              hintText: 'Search products...'.tr(),
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(child: Text('no_products_found'.tr()))
                : ListView.builder(
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Text(
                            product.name[0].toUpperCase(),
                            style: const TextStyle(color: AppColors.primary),
                          ),
                        ),
                        title: Text(product.name),
                        subtitle: Text(
                          'Stock: ${product.quantity} | SKU: ${product.sku}',
                        ),
                        trailing: Text(
                          '\$${product.sellPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => widget.onSelected(product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

extension on Product {
  String get productName => name;
}
