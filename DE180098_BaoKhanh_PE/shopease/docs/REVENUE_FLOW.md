# REVENUE_FLOW — Order và Tính doanh thu

Tài liệu này mô tả luồng xử lý **doanh thu** trong ShopEase:

1. Order được tạo ra sao (xem thêm `CART_FLOW.md`).
2. Revenue tính như thế nào (client-side và server-side).
3. UI filter theo Ngày / Tháng / Năm.

---

## 1. Tổng quan

Khi user bấm **Thanh toán** trong CartScreen:

```
CartScreen._handleCheckout()
  └─ OrderProvider.createOrder(items, totalPrice)
       ├─ POST /api/orders
       └─ GET /api/orders  (refresh cache)
  └─ clearCart()
  └─ snackbar success
```

Sau đó, tab **Doanh thu** hiển thị:
- Tổng doanh thu (lọc theo all / day / month / year).
- Số đơn hàng.
- Lịch sử từng đơn.

---

## 2. Order model

`lib/models/order_model.dart`:

```dart
class OrderModel {
  final String id;
  final List<CartItemModel> items;
  final double totalPrice;
  final DateTime createdAt;

  OrderModel.fromMap(Map map):
    id = (map['_id'] ?? map['id']).toString(),
    items = (map['items'] as List).map((e) => CartItemModel.fromMap(e)).toList(),
    totalPrice = (map['totalPrice'] as num).toDouble(),
    createdAt = DateTime.parse(map['createdAt']);
}
```

`lib/models/cart_item_model.dart` cũng có `fromMap` để parse từng item trong đơn.

---

## 3. OrderProvider — các hàm

`lib/providers/order_provider.dart`:

| Hàm | Mô tả |
|---|---|
| `createOrder(items, totalPrice)` | `POST /api/orders` + `loadOrders()`. |
| `loadOrders()` | `GET /api/orders` → cập nhật `_orders` + notifyListeners. |
| `calculateTotalRevenue()` | Tổng `totalPrice` tất cả đơn (client-side). |
| `calculateRevenueByDay(day)` | Tổng các đơn có `createdAt.year/month/day == day`. |
| `calculateRevenueByMonth(year, month)` | Tổng các đơn trong tháng. |
| `calculateRevenueByYear(year)` | Tổng các đơn trong năm. |
| `fetchRevenue(type, date, month, year)` | `GET /api/orders/revenue?...` (server-side). |

### 3.1 Client-side vs Server-side

| Cách | Ưu | Nhược |
|---|---|---|
| **Client-side** (`calculate*`) | Nhanh, không phải gọi API mỗi lần đổi filter. | Chỉ chính xác với data đã cache; thiếu data khi user có nhiều đơn hàng. |
| **Server-side** (`fetchRevenue`) | Chính xác (MongoDB Aggregation). | Phải gọi API mỗi lần filter. |

> Trong ShopEase hiện tại, **UI dùng client-side** (vì danh sách đơn không quá lớn và đã được `loadOrders()` cache). `fetchRevenue` được giữ cho tương lai nếu cần filter chính xác hơn.

---

## 4. UI — RevenueScreen

`lib/screens/revenue/revenue_screen.dart`:

### 4.1 Cấu trúc

```
┌─────────────────────────────────────────┐
│  Header gradient: tổng doanh thu        │  ← từ _calculateRevenue()
│  (filter label + số tiền lớn + số đơn)  │
├─────────────────────────────────────────┤
│  Lọc doanh thu:                         │
│  [Tất cả] [Theo ngày] [Theo tháng] [Năm]│  ← filter chips
├─────────────────────────────────────────┤
│  (nếu day/month/year) [Picker button]   │
├─────────────────────────────────────────┤
│  Lịch sử đơn hàng:                      │
│   • Card 1 (items.length, time, total)  │
│   • Card 2                               │
│   • ...                                   │
└─────────────────────────────────────────┘
```

### 4.2 State (StatefulWidget)

```dart
String _filterType = 'all';       // 'all' | 'day' | 'month' | 'year'
DateTime _selectedDate = DateTime.now();
DateTime _selectedMonth = DateTime.now();
int _selectedYear = DateTime.now().year;
```

### 4.3 Hàm tính doanh thu

```dart
double _calculateRevenue(OrderProvider orderProvider) {
  switch (_filterType) {
    case 'day':   return orderProvider.calculateRevenueByDay(_selectedDate);
    case 'month': return orderProvider.calculateRevenueByMonth(
                      _selectedMonth.year, _selectedMonth.month);
    case 'year':  return orderProvider.calculateRevenueByYear(_selectedYear);
    default:      return orderProvider.calculateTotalRevenue();
  }
}
```

### 4.4 Hàm hiển thị label filter

```dart
String _getFilterLabel() {
  switch (_filterType) {
    case 'day':   return 'Ngày ${AppFormatters.formatDate(_selectedDate)}';
    case 'month': return 'Tháng ${_selectedMonth.month}/${_selectedMonth.year}';
    case 'year':  return 'Năm $_selectedYear';
    default:      return 'Tất cả';
  }
}
```

### 4.5 Date pickers

| Filter | Picker |
|---|---|
| `day` | `showDatePicker(initialDate: _selectedDate, firstDate: 2020, lastDate: now)` |
| `month` | `showDatePicker(... helpText: 'Chọn tháng')` |
| `year` | `SimpleDialog` list năm (2020 → currentYear) |

---

## 5. Hiển thị đơn hàng — `_OrderCard`

```dart
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  // ...
  Widget build() => Container(
    // Card với: icon hoá đơn, ${order.items.length} sản phẩm,
    // thời gian (formatDateTime), tổng tiền (formatPrice)
  );
}
```

Khi danh sách đơn rỗng → hiển thị `_EmptyOrders()` (icon + "Chưa có đơn hàng nào").

---

## 6. Pull-to-refresh

```dart
RefreshIndicator(
  onRefresh: () => orderProvider.loadOrders(),
  child: SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    // ...
  ),
)
```

User kéo từ trên xuống → `loadOrders()` → re-fetch.

---

## 7. Endpoint backend

| Method | Endpoint | Mô tả |
|---|---|---|
| `POST` | `/api/orders` | Tạo đơn. Body: `{ items: [...], totalPrice: number }`. |
| `GET` | `/api/orders` | Lấy danh sách đơn của user đang login (qua JWT). |
| `GET` | `/api/orders/revenue?type=day\|month\|year&date=YYYY-MM-DD\|month=YYYY-MM\|year=YYYY` | Aggregation doanh thu từ MongoDB. |

### 7.1 Ví dụ payload POST

```json
{
  "items": [
    { "productId": "...", "name": "Laptop Gaming", "price": 20000000, "quantity": 2 },
    { "productId": "...", "name": "Tai nghe Bluetooth", "price": 1500000, "quantity": 1 }
  ],
  "totalPrice": 41500000
}
```

### 7.2 Ví dụ response MongoDB

```json
{
  "totalRevenue": 41500000,
  "orderCount": 1,
  "totalItems": 3,
  "orders": [
    {
      "_id": "...",
      "items": [...],
      "totalPrice": 41500000,
      "createdAt": "2026-07-17T..."
    }
  ]
}
```

Xem chi tiết tại `backend/docs/API.md` và `backend/docs/ORDER_FLOW.md`.

---

## 8. Tổng kết các hàm của OrderProvider

| Hàm | File | Mô tả |
|---|---|---|
| `createOrder(items, totalPrice)` | `lib/providers/order_provider.dart` | Gọi `POST /api/orders` + `loadOrders()`. |
| `loadOrders()` | cùng file | Gọi `GET /api/orders`. |
| `calculateTotalRevenue()` | cùng file | Tổng tất cả. |
| `calculateRevenueByDay(day)` | cùng file | Tổng theo ngày. |
| `calculateRevenueByMonth(year, month)` | cùng file | Tổng theo tháng. |
| `calculateRevenueByYear(year)` | cùng file | Tổng theo năm. |
| `fetchRevenue(...)` | cùng file | Gọi `/api/orders/revenue` (server-side). |

---

## 9. Mở rộng có thể làm

1. Biểu đồ doanh thu (line chart / bar chart) — dùng package `fl_chart`.
2. Filter nâng cao: theo khoảng ngày (`from` - `to`).
3. Top sản phẩm bán chạy (dựa trên `items`).
4. Pagination cho `/api/orders` khi số lượng đơn lớn.
