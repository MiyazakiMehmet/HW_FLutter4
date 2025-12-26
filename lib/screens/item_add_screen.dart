import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:inventory_app/models/product.dart';
import 'package:inventory_app/providers/product_provider.dart';
import 'package:provider/provider.dart';

class ItemInventoryAdd extends StatefulWidget {
  const ItemInventoryAdd({
    super.key,
    this.barcodeNo,
    this.product,
  });
  final String? barcodeNo;
  final Product? product;
  @override
  State<ItemInventoryAdd> createState() => _ItemInventoryAddState();
}

class _ItemInventoryAddState extends State<ItemInventoryAdd>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _barcodeController;
  late final TextEditingController _productNameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _taxRateController;
  late final TextEditingController _stockInfoController;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final LinearGradient _mainGradient = LinearGradient(
    colors: [Colors.red[700]!, Colors.amber[400]!],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  bool get isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();

    _barcodeController = TextEditingController(
      text: widget.product?.barcodeNo ?? widget.barcodeNo ?? '',
    );
    _productNameController = TextEditingController(
      text: widget.product?.productName ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.product?.category ?? '',
    );
    _unitPriceController = TextEditingController(
      text: widget.product != null ? widget.product!.unitPrice.toString() : '',
    );
    _taxRateController = TextEditingController(
      text: widget.product != null ? widget.product!.taxRate.toString() : '',
    );
    _stockInfoController = TextEditingController(
      text: widget.product?.stockInfo?.toString() ?? '',
    );
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _productNameController.dispose();
    _categoryController.dispose();
    _unitPriceController.dispose();
    _taxRateController.dispose();
    _stockInfoController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar('Please fill the all required areas properly!',
          isError: true);
      return;
    }
    final barcodeNo = _barcodeController.text.trim();
    final productName = _productNameController.text.trim();
    final category = _categoryController.text.trim();
    final unitPrice = double.parse(_unitPriceController.text);
    final taxRate = int.parse(_taxRateController.text);
    final stockInfo = _stockInfoController.text.trim().isEmpty
        ? null
        : int.parse(_stockInfoController.text);

    final price = Product.calculatePrice(unitPrice, taxRate);
    final product = Product(
      barcodeNo: barcodeNo,
      productName: productName,
      category: category,
      unitPrice: unitPrice,
      taxRate: taxRate,
      price: price,
      stockInfo: stockInfo,
    );
    final provider = Provider.of<ProductProvider>(context, listen: false);
    bool success;

    if (isEditMode) {
      success = await provider.updateProduct(product);
    } else {
      success = await provider.addProduct(product);
    }
    if (success) {
      _showSnackBar(
        isEditMode ? 'Item updated!' : 'Item added!',
      );
      Navigator.of(context).pop(true);
    } else {
      final errorMessage = provider.errorMessage ?? 'Failed to save item';
      _showSnackBar(errorMessage, isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: isError ? Colors.red[900] : Colors.green[900],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(false);
          },
        ),
        title: Text(
          isEditMode ? 'Edit Item' : 'Add Item',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: _mainGradient),
        child: SafeArea(
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.90),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTextField(
                          controller: _barcodeController,
                          label: 'Barcode Number',
                          hint: 'Enter barcode',
                          enabled: !isEditMode,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Barcode is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _productNameController,
                          label: 'Product Name',
                          hint: 'Enter name',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Product name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _categoryController,
                          label: 'Category',
                          hint: 'Type Category',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Category is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _unitPriceController,
                          label: 'Unit Price',
                          hint: 'Enter price',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'),
                            ),
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Price is required';
                            }
                            final price = double.tryParse(value);
                            if (price == null) {
                              return 'Invalid number';
                            }
                            if (price <= 0) {
                              return 'Price must be > 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _taxRateController,
                          label: 'Tax Rate (%)',
                          hint: 'Enter tax',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Tax is required';
                            }
                            final taxRate = int.tryParse(value);
                            if (taxRate == null) {
                              return 'Invalid number';
                            }
                            if (taxRate < 0 || taxRate > 100) {
                              return 'Tax: 0-100';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _stockInfoController,
                          label: 'Stock Info (Optional)',
                          hint: 'Enter stock',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value != null && value.trim().isNotEmpty) {
                              final stock = int.tryParse(value);
                              if (stock == null) {
                                return 'Invalid number';
                              }
                              if (stock < 0) {
                                return 'Stock cannot be negative';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).pop(false);
                                },
                                style: OutlinedButton.styleFrom(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                                  side: BorderSide(color: Colors.grey[400]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: _mainGradient,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _handleSave,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Text(
                                    isEditMode ? 'Update' : 'Add',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_unitPriceController.text.isNotEmpty &&
                            _taxRateController.text.isNotEmpty)
                          _buildPricePreview(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            gradient: enabled
                ? _mainGradient
                : LinearGradient(
                colors: [Colors.grey[300]!, Colors.grey[400]!]),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                offset: Offset(0, 2),
                blurRadius: 4,
              )
            ],
          ),
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            validator: validator,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
              filled: true,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              errorStyle: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPricePreview() {
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    final taxRate = int.tryParse(_taxRateController.text) ?? 0;
    final finalPrice = Product.calculatePrice(unitPrice, taxRate);
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          gradient: _mainGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              offset: Offset(0, 4),
              blurRadius: 8,
            )
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calculate, color: Colors.white, size: 24),
              SizedBox(width: 12),
              Text(
                'Final Price Calculation',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPreviewRow('Unit Price', '\$${unitPrice.toStringAsFixed(2)}'),
          _buildPreviewRow('Tax Rate', '$taxRate%'),
          _buildPreviewRow(
            'Tax Amount',
            '\$${(finalPrice - unitPrice).toStringAsFixed(2)}',
          ),
          const Divider(height: 24, color: Colors.white54),
          _buildPreviewRow(
            'Final Price',
            '\$${finalPrice.toStringAsFixed(2)}',
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}