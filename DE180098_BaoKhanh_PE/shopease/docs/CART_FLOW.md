# CART_FLOW — Thêm / Cập nhật số lượng / Xoá / Checkout

Tài liệu này mô tả luồng xử lý **giỏ hàng** trong ShopEase:

1. Add to cart (từ Product List / Product Detail)
2. Update quantity (tăng / giảm)
3. Remove (xoá khỏi giỏ)
4. Checkout (tạo Order + clear cart)

---

## 0. Cấu trúc dữ liệu

`lib/providers/cart_provider.dart` giữ:

```dart
final List<CartItemModel> _items = [];
```

`lib/models/cart_item_model.dart`:

```dart
class CartItemModel {
  final ProductModel product;   // Snapshot sản phẩm (id, name, price, image, ...)
  final int quantity;           // Số lượng trong giỏ
  double get subtotal => product.price * quantity;
}
```

> **Lưu ý quan trọng**: Mỗi `CartItemModel.product` là **object riêng** trong giỏ. Nếu user cập nhật sản phẩm trong Product Detail, giỏ hàng **không tự đồng bộ** (vì đây là bản snapshot, không phải reference). Đây là quyết định design đơn giản cho phần lớn app e-commerce (giá "chốt" tại thời điểm add).

---

## 1. Add to cart

### 1.1 Có 2 nguồn thêm vào giỏ

| Nguồn | UI | Hành động |
|---|---|---|
| **Product List** | Nút "Add to cart" trên `ProductCard` | `CartProvider.addToCart(product)` + SnackBar. |
| **Product Detail** | Nút "Thêm giỏ" / "Mua ngay" | `for (i = 0; i < _quantity; i++) addToCart(product)` (thêm nhiều lần). |

### 1.2 Sơ đồ luồng (Product List)

```
[ProductCard "Add to cart"]
      │
      ▼  onAddToCart()
      │  ├─ context.read<CartProvider>().addToCart(product)
      │  │     └─ Nếu đã có trong giỏ: quantity += 1
      │  │     └─ Nếu chưa có: thêm mới với quantity = 1
      │  │     └─ notifyListeners() → Badge + CartScreen rebuild
      │  └─ AppSnackBar.success("Đã thêm <name> vào giỏ hàng")
      │
      └─ Tab "Giỏ hàng" hiển thị badge số lượng mới
```

### 1.3 Code: `CartProvider.addToCart(...)`

```dart
void addToCart(ProductModel product) {
  final existingIndex = _items.indexWhere(
    (item) => item.product.id == product.id,
  );
  if (existingIndex != -1) {
    _items[existingIndex] = _items[existingIndex].copyWith(
      quantity: _items[existingIndex].quantity + 1,
    );
  } else {
    _items.add(CartItemModel(product: product, quantity: 1));
  }
  notifyListeners();
}
```

- Dùng `indexWhere` để tìm sản phẩm theo `id`.
- `copyWith` để tạo bản mới (immutable) — Dart thường dùng pattern này.
- `notifyListeners()` để mọi `Consumer<CartProvider>` rebuild.

---

## 2. Update Quantity — Tăng / giảm số lượng

### 2.1 Sơ đồ luồng

```
[CartScreen > CompactQty "+"]
      │
      ▼  onIncrease()
      │  └─ CartProvider.increaseQuantity(item.product.id)
      │       ├─ Tìm item theo id
      │       ├─ quantity += 1
      │       └─ notifyListeners()
      │
      └─ UI rebuild → qty hiển thị mới, subtotal = price * qty

[CartScreen > CompactQty "-"]
      │
      ▼  onDecrease()
      │  └─ CartProvider.decreaseQuantity(item.product.id)
      │       ├─ Tìm item theo id
      │       ├─ Nếu quantity > 1: quantity -= 1
      │       ├─ Nếu quantity == 1: xoá khỏi _items
      │       └─ notifyListeners()
      │
      └─ UI rebuild
```

### 2.2 Code

```dart
void increaseQuantity(String productId) {
  final index = _items.indexWhere((item) => item.product.id == productId);
  if (index != -1) {
    _items[index] = _items[index].copyWith(
      quantity: _items[index].quantity + 1,
    );
    notifyListeners();
  }
}

void decreaseQuantity(String productId) {
  final index = _items.indexWhere((item) => item.product.id == productId);
  if (index != -1) {
    if (_items[index].quantity > 1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity - 1,
      );
    } else {
      _items.removeAt(index); // qty = 1 → xoá luôn
    }
    notifyListeners();
  }
}
```

### 2.3 UI: CompactQty widget

Trong `lib/screens/cart/cart_screen.dart`:

```dart
class _CompactQty extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  // ...
}
```

Hiển thị nút `[-]  qty  [+]` gọn trong item cart.

---

## 3. Remove — Xoá khỏi giỏ

### 3.1 Sơ đồ luồng

```
[CartScreen > IconButton delete_outline]
      │
      ▼  onPressed: CartProvider.removeFromCart(item.product.id)
      │   └─ removeWhere((item) => item.product.id == productId)
      │   └─ notifyListeners()
      │
      └─ UI rebuild → item biến mất
```

### 3.2 Code

```dart
void removeFromCart(String productId) {
  _items.removeWhere((item) => item.product.id == productId);
  notifyListeners();
}
```

> Hiện tại chưa có confirm dialog. Có thể cải tiến: thêm `AlertDialog` xác nhận xoá trước khi gọi `removeFromCart`.

---

## 4. Checkout — Thanh toán

### 4.1 Sơ đồ luồng

```
[CartScreen > Nút "Thanh toán"]
      │
      ▼  _handleCheckout(context)
      │   ├─ Lấy items + totalPrice từ CartProvider
      │   ├─ OrderProvider.createOrder(items, totalPrice)
      │   │     │
      │   │     ▼ DatabaseService.createOrder(items, totalPrice)
      │   │     │     └─ POST /api/orders
      │   │     ▼ loadOrders()
      │   │           └─ GET /api/orders để refresh tab Doanh thu
      │   │
      │   ├─ CartProvider.clearCart()
      │   │     └─ _items.clear() + notifyListeners()
      │   │
      │   └─ AppSnackBar.success("Thanh toán thành công!")
      │
      └─ UI CartScreen về trạng thái rỗng (Empty State)
```

### 4.2 Code: `CartScreen._handleCheckout`

```dart
Future<void> _handleCheckout(BuildContext context) async {
  final cartProvider = context.read<CartProvider>();
  final orderProvider = context.read<OrderProvider>();

  final items = cartProvider.items;
  final totalPrice = cartProvider.totalPrice;

  try {
    await orderProvider.createOrder(items, totalPrice);
  } catch (e) {
    if (!context.mounted) return;
    AppSnackBar.error(context, 'Thanh toán thất bại: $e');
    return;
  }

  cartProvider.clearCart();
  if (!context.mounted) return;
  AppSnackBar.success(context, 'Thanh toán thành công!');
  await orderProvider.loadOrders();
}
```

### 4.3 Code: `OrderProvider.createOrder`

```dart
Future<void> createOrder(
  List<CartItemModel> items,
  double totalPrice,
) async {
  await _databaseService.createOrder(items, totalPrice);
  await loadOrders();
}
```

### 4.4 Service

`lib/services/database_service.dart` → `createOrder(items, totalPrice)`:

```dart
Future<void> createOrder(List<CartItemModel> items, double totalPrice) async {
  await _apiClient.post('/api/orders', body: {
    'items': items.map((i) => {
      'productId': i.product.id,
      'name': i.product.name,
      'price': i.product.price,
      'quantity': i.quantity,
    }).toList(),
    'totalPrice': totalPrice,
  });
}
```

### 4.5 Xử lý lỗi

| Tình huống | UI |
|---|---|
| API lỗi | `AppSnackBar.error("Thanh toán thất bại: <error>")`, **giữ nguyên giỏ**. |
| API thành công | `AppSnackBar.success("Thanh toán thành công!")`, giỏ trống, tab Doanh thu load lại. |

> Lưu ý: nếu API thất bại, CartProvider **không bị clear**. Đây là design tốt — user có thể thử lại.

---

## 5. Computed values

`CartProvider` cung cấp 3 computed property:

| Getter | Tính | UI dùng |
|---|---|---|
| `items` | `_items` | Render list trong CartScreen |
| `itemCount` | `_items.fold(0, sum + quantity)` | Badge số trên icon giỏ ở HomeShell |
| `totalPrice` | `_items.fold(0.0, sum + subtotal)` | Hiển thị "Tổng cộng" ở footer |

### Ví dụ:

Giỏ gồm:
- Laptop × 2 (giá 20.000.000 đ)
- Tai nghe × 1 (giá 1.500.000 đ)

→ `itemCount = 3`
→ `totalPrice = 40.000.000 + 1.500.000 = 41.500.000 đ`

---

## 6. Tổng kết các hàm của CartProvider

| Hàm | Mô tả |
|---|---|
| `addToCart(product)` | Thêm / tăng số lượng. |
| `removeFromCart(productId)` | Xoá khỏi giỏ. |
| `increaseQuantity(productId)` | Tăng 1. |
| `decreaseQuantity(productId)` | Giảm 1; về 0 thì xoá. |
| `clearCart()` | Xoá toàn bộ (sau checkout). |
| `items` (getter) | List hiện tại. |
| `itemCount` (getter) | Tổng số lượng (qty cộng dồn). |
| `totalPrice` (getter) | Tổng tiền. |

## 7. Endpoint backend

| Method | Endpoint | Mô tả |
|---|---|---|
| `POST` | `/api/orders` | Tạo đơn từ `{ items, totalPrice }`. Server tự set `createdAt = now`. |
| `GET` | `/api/orders` | Lấy danh sách đơn cho user. |

Xem chi tiết tại `backend/docs/API.md` và `backend/docs/ORDER_FLOW.md`.
