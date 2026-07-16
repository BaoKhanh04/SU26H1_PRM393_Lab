// ============================================================
// File: image_picker_field.dart
// Mô tả: Widget chọn ảnh từ thiết bị (gallery) để upload sản phẩm.
//
// image_picker lưu ảnh vào file -> đọc bytes -> encode base64
// -> lưu vào imageUrl (string). Vì backend không có file storage,
// ta lưu base64 trực tiếp trong MongoDB (đơn giản cho bài lab).
//
// Frontend đã bật ImagePicker cho Android (xem AndroidManifest).
// ============================================================

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';

class ImagePickerField extends StatelessWidget {
  /// currentUrl: URL hiện tại (có thể là URL mạng HOẶC base64).
  /// onPicked: callback khi user chọn ảnh mới -> trả về chuỗi mới.
  final String? currentUrl;
  final ValueChanged<String> onPicked;
  final double height;

  const ImagePickerField({
    super.key,
    this.currentUrl,
    required this.onPicked,
    this.height = 160,
  });

  Future<void> _pickFromGallery(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await File(file.path).readAsBytes();
      // Encode thành base64 data URL.
      final b64 = base64Encode(bytes);
      // Đoán mime type từ extension.
      final ext = file.path.split('.').last.toLowerCase();
      final mime = ext == 'png'
          ? 'image/png'
          : ext == 'webp'
              ? 'image/webp'
              : 'image/jpeg';
      final dataUrl = 'data:$mime;base64,$b64';
      onPicked(dataUrl);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi chọn ảnh: $e')),
        );
      }
    }
  }

  bool _isBase64(String url) => url.startsWith('data:image');

  @override
  Widget build(BuildContext context) {
    final hasImage = currentUrl != null && currentUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hình ảnh sản phẩm',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.divider,
              style: BorderStyle.solid,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasImage
              ? _isBase64(currentUrl!)
                  ? Image.memory(
                      base64Decode(currentUrl!.split(',').last),
                      fit: BoxFit.cover,
                    )
                  : Image.network(
                      currentUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _Placeholder(),
                    )
              : const _Placeholder(),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            TextButton.icon(
              onPressed: () => _pickFromGallery(context),
              icon: const Icon(Icons.image_outlined, size: 18),
              label: const Text('Chọn từ thiết bị'),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
            const Spacer(),
            if (hasImage)
              TextButton.icon(
                onPressed: () => onPicked(''),
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: AppColors.danger),
                label: const Text('Xoá ảnh',
                    style: TextStyle(color: AppColors.danger)),
              ),
          ],
        ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.add_photo_alternate_outlined,
              size: 40, color: AppColors.textHint),
          SizedBox(height: 4),
          Text(
            'Chưa có ảnh. Bấm "Chọn từ thiết bị" để thêm.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}