// ============================================================
// File: add_product_screen.dart
// Mô tả: Màn hình thêm sản phẩm mới.
//
// Style e-commerce pro:
//   - AppBar gradient (primary -> primaryDark).
//   - Card form: image preview 200x150, các field, submit button gradient.
//   - Dùng CachedNetworkImage cho preview.
//
// Luồng:
//   1. User nhập/chọn URL ảnh -> preview hiển thị ngay.
//   2. User nhập tên, mô tả, giá.
//   3. Nhấn "Thêm sản phẩm" -> validate -> gọi API POST /api/products.
//   4. Thành công -> SnackBar + quay lại Home.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/image_picker_field.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_snackbar.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Chung');
  final _imageUrlController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleAddProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final product = ProductModel(
      id:
          '${DateTime.now().millisecondsSinceEpoch}_${_nameController.text.hashCode.abs()}',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      imageUrl: _imageUrlController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? 'Chung'
          : _categoryController.text.trim(),
    );

    try {
      await context.read<ProductProvider>().addProduct(product);
      if (!mounted) return;
      AppSnackBar.success(context, 'Thêm sản phẩm thành công');
      context.pop();
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.error(context, 'Lỗi: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header gradient.
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 16, 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Thêm sản phẩm',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Body form.
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card chọn ảnh từ thiết bị + nhập URL.
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: ImagePickerField(
                        currentUrl: _imageUrlController.text,
                        onPicked: (v) {
                          setState(() => _imageUrlController.text = v);
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    // URL field (cho nhập URL hoặc sau khi chọn từ thiết bị).
                    CustomTextField(
                      controller: _imageUrlController,
                      label: 'URL hình ảnh (hoặc chọn từ thiết bị)',
                      hintText: 'Để trống nếu đã chọn ảnh ở trên',
                      icon: Icons.link,
                      keyboardType: TextInputType.url,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Tên sản phẩm',
                      hintText: 'Nhập tên sản phẩm',
                      icon: Icons.shopping_bag_outlined,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập tên sản phẩm';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _categoryController,
                      label: 'Danh mục',
                      hintText: 'VD: Điện tử, Thời trang, ...',
                      icon: Icons.category_outlined,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _descriptionController,
                      label: 'Mô tả',
                      hintText: 'Nhập mô tả sản phẩm',
                      icon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _priceController,
                      label: 'Giá (VNĐ)',
                      hintText: 'Nhập giá sản phẩm',
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập giá';
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return 'Giá phải là số';
                        }
                        if (double.parse(value.trim()) <= 0) {
                          return 'Giá phải lớn hơn 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    // Submit button gradient.
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleAddProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Thêm sản phẩm'),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
