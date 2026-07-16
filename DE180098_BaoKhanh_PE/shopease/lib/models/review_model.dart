// ============================================================
// File: review_model.dart
// Mô tả: Model đại diện cho 1 đánh giá sản phẩm.
// ============================================================

class ReviewModel {
  /// id: ObjectId MongoDB.
  final String id;

  /// productId: id sản phẩm được đánh giá.
  final String productId;

  /// userId: id user viết review.
  final String userId;

  /// userName: tên user (cache để hiển thị nhanh).
  final String userName;

  /// userAvatar: avatar user.
  final String userAvatar;

  /// rating: số sao 1-5.
  final int rating;

  /// comment: nội dung đánh giá.
  final String comment;

  /// createdAt: thời điểm tạo.
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    DateTime createdAt;
    try {
      createdAt = DateTime.parse(map['createdAt'].toString()).toLocal();
    } catch (_) {
      createdAt = DateTime.now();
    }
    return ReviewModel(
      id: (map['_id'] ?? map['id']).toString(),
      productId: (map['productId'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userName: (map['userName'] ?? '').toString(),
      userAvatar: (map['userAvatar'] ?? '').toString(),
      rating: ((map['rating'] as num?) ?? 5).toInt(),
      comment: (map['comment'] ?? '').toString(),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'rating': rating,
        'comment': comment,
      };
}