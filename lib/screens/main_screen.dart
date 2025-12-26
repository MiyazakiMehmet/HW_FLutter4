import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/models/product.dart';
import 'package:inventory_app/providers/product_provider.dart';
import 'package:inventory_app/screens/item_add_screen.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  late AnimationController _animController;
  late Animation<double> _opacityAnim;

  final LinearGradient _mainGradient = LinearGradient(
    colors: [Colors.red[700]!, Colors.amber[400]!],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    if (kDebugMode) {
      print('MainScreen Initialized');
    }

    _animController = AnimationController(
      duration: const Duration(milliseconds: 275),
      vsync: this,
    );

    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.decelerate,
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    if (kDebugMode) {
      print('MainScreen Disposed');
    }
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onSearchPressed() async {
    if (kDebugMode) {
      print('Action: User clicked search button.');
    }

    final barcodeNo = _searchController.text.trim();

    if (barcodeNo.isEmpty) {
      _displayFeedback('Please type a barcode number first', isError: true);
      return;
    }

    final provider = Provider.of<ProductProvider>(context, listen: false);
    final item = await provider.searchProductByBarcode(barcodeNo);

    if (item == null) {
      _displayAddItemDialog(barcodeNo);
    } else {
      _displayFeedback('Item located: ${item.productName}');
    }
  }

  void _displayAddItemDialog(String barcodeNo) {
    if (kDebugMode) {
      print('Displaying dialog to add item for barcode: $barcodeNo');
    }

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'No Item Found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 21,
            ),
          ),
          content: const Text(
            'Do you want to add a new one?',
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (kDebugMode) {
                  print('MainScreen: User cancelled creation');
                }
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey[700],
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontSize: 18),
              ),
            ),

            Container(
              decoration: BoxDecoration(
                gradient: _mainGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ElevatedButton(
                onPressed: () {
                  if (kDebugMode) {
                    print('MainScreen: Redirecting to editor...');
                  }
                  Navigator.of(context).pop();
                  _openEditor(barcodeNo: barcodeNo);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Add Item',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openEditor({
    String? barcodeNo,
    Product? product,
  }) async {
    if (kDebugMode) {
      print('Navigating to form of item');
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (context) => ItemInventoryAdd(
          barcodeNo: barcodeNo,
          product: product,
        ),
      ),
    );

    if (result ?? false) {
      _searchController.clear();
      if (mounted) {
        Provider.of<ProductProvider>(context, listen: false).clearSelection();
      }
    }
  }

  Future<void> _showDeleteConfirmation(Product product) async {
    if (kDebugMode) {
      print(
        'Displaying delete confirmation for: ${product.barcodeNo}',
      );
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Delete Product',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 22,
            ),
          ),
          content: Text(
            'Do you want to delete item: "${product.productName}"?',
            style: const TextStyle(fontSize: 17),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (kDebugMode) {
                  print('Deleting cancelled');
                }
                Navigator.of(context).pop(false);
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 18,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                if (kDebugMode) {
                  print('Deleting confirmed');
                }
                Navigator.of(context).pop(true);
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 1),
                child: Text(
                  'Delete',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      final provider = Provider.of<ProductProvider>(context, listen: false);
      final success = await provider.deleteProduct(product.barcodeNo);

      if (success) {
        _displayFeedback('Item deleted from inventory successfully');
      } else {
        _displayFeedback('Failed to delete item', isError: true);
      }
    }
  }

  void _displayFeedback(String message, {bool isError = false}) {
    if (kDebugMode) {
      print('Displaying : $message');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 14),
        ),
        backgroundColor:
        isError ? Colors.redAccent[700] : Colors.green[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'INVENTORY MANAGEMENT SYSTEM',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
      ),

      body: Container(
        decoration: BoxDecoration(gradient: _mainGradient),
        child: SafeArea(
          child: FadeTransition(
            opacity: _opacityAnim,
            child: Column(
              children: [
                _buildSearchSection(),
                Expanded(
                  child: _buildProductsGrid(),
                ),
              ],
            ),
          ),
        ),
      ),

      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: _mainGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _openEditor,
          icon: const Icon(Icons.add),
          label: const Text(
            'Add Item',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '                  Item Inquiry',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: 'Type barcode number...',
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 15,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _onSearchPressed(),
                ),
              ),
              const SizedBox(width: 12),

              Container(
                decoration: BoxDecoration(
                  gradient: _mainGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton(
                  onPressed: _onSearchPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Search',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductsGrid() {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: provider.products.length,
          itemBuilder: (context, index) {
            final product = provider.products[index];
            final isSelected =
                provider.selectedProduct?.barcodeNo == product.barcodeNo;

            return _buildProductCard(product, isSelected);
          },
        );
      },
    );
  }

  Widget _buildProductCard(Product product, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: isSelected
            ? Border.all(
          color: Colors.amber[400]!,
          width: 3,
        )
            : Border.all(color: Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? Colors.amber.withOpacity(0.3)
                : Colors.black12,
            offset: const Offset(0, 2),
            blurRadius: isSelected ? 12 : 8,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (kDebugMode) {
              print('User tapped: ${product.barcodeNo}');
            }
            _searchController.text = product.barcodeNo;
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.productName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.category,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openEditor(product: product),
                      icon: const Icon(Icons.edit_outlined),
                      color: Colors.amber[800], // Gradient tonu
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      onPressed: () => _showDeleteConfirmation(product),
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red[700], // Gradient tonu
                      tooltip: 'Delete',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow('Barcode', product.barcodeNo),
                      _buildDetailRow(
                        'Unit Price',
                        '\$${product.unitPrice.toStringAsFixed(2)}',
                      ),
                      _buildDetailRow('Tax Rate', '${product.taxRate}%'),
                      _buildDetailRow(
                        'Final Price',
                        '\$${product.price.toStringAsFixed(2)}',
                      ),
                      _buildDetailRow(
                        'Stock',
                        product.stockInfo != null
                            ? '${product.stockInfo} units'
                            : '?',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}