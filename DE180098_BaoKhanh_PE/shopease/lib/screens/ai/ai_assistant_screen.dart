// ============================================================
// File: ai_assistant_screen.dart
// Mô tả: AI Shopping Assistant — trò chuyện với AI để được tư vấn sản phẩm.
//
// Luồng:
//   1. User nhập câu hỏi (vd: "tư vấn laptop học tập dưới 20 triệu").
//   2. Flutter gửi POST /api/ai/ask { message } lên backend.
//   3. Backend gọi Gemini 2.0 Flash kèm danh sách sản phẩm từ DB.
//   4. Gemini trả về: tin nhắn tư vấn + danh sách product IDs gợi ý.
//   5. Flutter hiển thị:
//        - Tin nhắn AI (bubble trái).
//        - Cards sản phẩm gợi ý (tappable -> product detail).
//   6. User có thể tiếp tục hỏi hoặc tap sản phẩm để xem chi tiết.
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../models/product_model.dart';
import '../../constants/api_constants.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_formatters.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;

  // Lưu trữ product objects từ suggestedIds để user tap.
  final Map<String, ProductModel> _productCache = {};

  @override
  void initState() {
    super.initState();
    _messages.add(_ChatMessage(
      role: 'model',
      text: 'Xin chào! 👋 Mình là trợ lý mua sắm của ShopEase. '
          'Bạn cần tư vấn sản phẩm gì hôm nay? '
          'Ví dụ: "tư vấn laptop học tập dưới 20 triệu" hoặc '
          '"tai nghe chơi game tốt nhất" nhé!',
    ));
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _isLoading) return;

    _inputCtrl.clear();

    setState(() {
      _messages.add(_ChatMessage(role: 'user', text: text));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/ai/ask'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': text}),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          final data = body['data'];
          final reply = data['reply'] as String? ?? 'Mình chưa hiểu ý bạn. Bạn nói rõ hơn được không?';
          final rawProducts = data['suggestedProducts'] as List<dynamic>? ?? [];

          // Parse suggested products + cache.
          final suggested = <ProductModel>[];
          for (final p in rawProducts) {
            final model = ProductModel.fromMap(p as Map<String, dynamic>);
            _productCache[model.id] = model;
            suggested.add(model);
          }

          setState(() {
            _messages.add(_ChatMessage(
              role: 'model',
              text: reply,
              suggestedProducts: suggested,
            ));
            _isLoading = false;
          });
          _scrollToBottom();
          return;
        }
      }

      // Lấy message lỗi từ server (nếu có) để hiển thị cho user.
      String errMsg =
          'Xin lỗi, mình gặp chút trục trặc. Bạn thử hỏi lại nhé!';
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic> && body['message'] is String) {
          errMsg = body['message'] as String;
        }
      } catch (_) {}
      setState(() {
        _messages.add(_ChatMessage(
          role: 'model',
          text: errMsg,
        ));
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(
          role: 'model',
          text: 'Không thể kết nối tới trợ lý. Hãy kiểm tra kết nối mạng và thử lại.',
        ));
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // AppBar do HomeShell cung cấp (tránh render 2 header chồng lên nhau).
    return Scaffold(
      body: Column(
        children: [
          // Banner gợi ý câu hỏi (gradient đẹp, không trùng AppBar).
          _buildSuggestionBar(),
          // Chat messages.
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (_, i) {
                if (_isLoading && i == _messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessage(_messages[i]);
              },
            ),
          ),
          // Input bar.
          _buildInputBar(),
        ],
      ),
    );
  }

  /// _buildSuggestionBar: thanh gợi ý câu hỏi nhanh (chips cuộn ngang).
  Widget _buildSuggestionBar() {
    final suggestions = const [
      'Laptop học tập dưới 20 triệu',
      'Tai nghe chơi game tốt nhất',
      'Chuột gaming giá rẻ',
      'Sạc laptop nhanh',
      'Linh kiện nâng cấp PC',
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.primary.withValues(alpha: 0.02),
          ],
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: suggestions.map((s) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                avatar: const Icon(Icons.smart_toy,
                    size: 14, color: AppColors.primary),
                label: Text(s, style: const TextStyle(fontSize: 12)),
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
                onPressed: () {
                  _inputCtrl.text = s;
                  _sendMessage();
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Text('Đang tư vấn...', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(_ChatMessage msg) {
    final isUser = msg.role == 'user';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: const Icon(Icons.smart_toy,
                  size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Bubble.
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser
                        ? AppColors.primary
                        : AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft:
                          isUser ? const Radius.circular(16) : Radius.zero,
                      bottomRight:
                          isUser ? Radius.zero : const Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 14,
                      color: isUser ? Colors.white : AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
                // Suggested products cards.
                if (msg.suggestedProducts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 175,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: msg.suggestedProducts.length,
                      separatorBuilder: (a, b) => const SizedBox(width: 8),
                      itemBuilder: (_, j) {
                        final p = msg.suggestedProducts[j];
                        return _SuggestedProductCard(
                          product: p,
                          onTap: () => context.push(
                            AppRoutes.productDetail,
                            extra: p,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.person,
                  size: 18, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Hỏi AI về sản phẩm...',
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: AppColors.divider),
                ),
                filled: true,
                fillColor: AppColors.background,
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: IconButton(
              onPressed: _isLoading ? null : _sendMessage,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DTO
// ============================================================

class _ChatMessage {
  final String role; // 'user' | 'model'
  final String text;
  final List<ProductModel> suggestedProducts;

  _ChatMessage({
    required this.role,
    required this.text,
    this.suggestedProducts = const [],
  });
}

// ============================================================
// Widget: 1 card sản phẩm gợi ý.
// ============================================================

class _SuggestedProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const _SuggestedProductCard({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ảnh.
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: CachedNetworkImage(
                imageUrl: product.imageUrl,
                height: 80,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  height: 80,
                  color: AppColors.shimmerBase,
                ),
                errorWidget: (_, _, _) => Container(
                  height: 80,
                  color: AppColors.shimmerBase,
                  child: const Center(
                    child: Icon(Icons.image_outlined,
                        color: AppColors.textHint),
                  ),
                ),
              ),
            ),
            // Info.
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.formatPrice(product.finalPrice),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  if (!product.inStock)
                    const Text(
                      'Hết hàng',
                      style: TextStyle(
                        fontSize: 9,
                        color: AppColors.danger,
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
