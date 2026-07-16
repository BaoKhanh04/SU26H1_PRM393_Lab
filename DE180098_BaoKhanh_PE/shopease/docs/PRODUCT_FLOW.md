# PRODUCT_FLOW — Danh sách / CRUD / Search / Sort

Tài liệu này mô tả chi tiết luồng xử lý **sản phẩm** trong ShopEase:

1. **Product List** (danh sách + Load từ server)
2. **Create** (thêm sản phẩm)
3. **Read Detail** (xem chi tiết)
4. **Update** (sửa sản phẩm)
5. **Delete** (xoá sản phẩm)
6. **Search** (tìm kiếm realtime)
7. **Sort** (sắp xếp theo giá)

---

## 0. Chuẩn bị: nguồn dữ liệu

ProductProvider (`lib/providers/product_provider.dart`) giữ:

```dart
List<ProductModel> _products = [];   // Dữ liệu thô từ server
String _searchQuery = '';            // Từ khoá search hiện tại
SortType _sortType = SortType.none;  // Kiểu sort hiện tại
bool _isLoading = false;             // Đang tải
```

Getter `products` **lọc + sort trên bộ nhớ** (client-side) trước khi trả về cho UI:

```dart
List<ProductModel> get products {
  final filtered = _searchQuery.isEmpty
      ? List.from(_products)
      : _products.where((p) =>
          p.name.toLowerCase().contains(_searchQuery.toLowerCase())
        ).toList();

  if (_sortType == SortType.priceAsc)  filtered.sort((a, b) => a.price.compareTo(b.price));
  if (_sortType == SortType.priceDesc) filtered.sort((a, b) => b.price.compareTo(a.price));

  return filtered;
}
```

> **Lưu ý**: lọc & sort phía client cho cảm giác **realtime** (gõ tới đâu lọc tới đó) và tránh phải gọi API mỗi lần gõ phím.

---

## 1. Product List — Hiển thị danh sách

### 1.1 Sơ đồ luồng

```
[ProductListScreen.initState()]
      │
      ▼  addPostFrameCallback
ProductProvider.loadProducts()
      │
      ▼  _isLoading = true → notifyListeners()
      │   ┌─ UI hiển thị CircularProgressIndicator
      │
      ▼  DatabaseService.getProducts(sortType: 'price_asc' | 'price_desc' | null)
      │   └─ GET /api/products?sortType=...
      │
      ◀── List<ProductModel>
      │
      ▼  _products = ... → notifyListeners()
      │
      └─ UI render ListView.builder(ProductCard)
```

### 1.2 UI render

Trong `lib/screens/product/product_list_screen.dart`:

```dart
Expanded(
  child: Consumer<ProductProvider>(
    builder: (context, provider, child) {
      if (provider.isLoading) return CircularProgressIndicator();
      final products = provider.products;
      if (products.isEmpty) return EmptyState(...);
      return RefreshIndicator(
        onRefresh: () => provider.loadProducts(),
        child: ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              onTap: () => context.push('/product/detail', extra: product),
              onAddToCart: () => context.read<CartProvider>().addToCart(product),
            );
          },
        ),
      );
    },
  ),
)
```

### 1.3 Refresh

- **Pull-to-refresh**: kéo từ trên xuống → gọi lại `loadProducts()`.
- **Refresh sau CRUD**: Sau khi `addProduct/updateProduct/deleteProduct` → `loadProducts()` → list tự cập nhật.

---

## 2. Create — Thêm sản phẩm

### 2.1 Sơ đồ luồng

```
[FAB "Thêm" trên ProductListScreen]
      │
      ▼  context.push('/product/add')
[AddProductScreen]
      │
      ▼  User nhập: name, description, price, imageUrl, category
      ▼  Validate form
      ▼  _handleAddProduct()
      │
      ▼  ProductProvider.addProduct(ProductModel)
      │      │
      │      ▼ DatabaseService.addProduct(product)
      │      │     └─ POST /api/products
      │      ▼ loadProducts()
      │
      ◀── AppSnackBar.success("Thêm sản phẩm thành công")
      ▼  context.pop()
      │
      └─ Quay lại ProductListScreen — list đã refresh
```

### 2.2 Validate (form)

| Field | Validate |
|---|---|
| `imageUrl` | Không rỗng |
| `name` | Không rỗng |
| `price` | Không rỗng + parse được `double` + > 0 |
| `description` | optional |
| `category` | optional, mặc định `Chung` |

### 2.3 Code chính

- **UI**: `lib/screens/product/add_product_screen.dart` → `_handleAddProduct()`.
- **Provider**: `lib/providers/product_provider.dart` → `addProduct(product)`.
- **Service**: `lib/services/database_service.dart` → `addProduct(product)` gọi `POST /api/products`.
- **Backend**: `backend/src/controllers/productController.js` → `createProduct`.

---

## 3. Read Detail — Xem chi tiết

### 3.1 Sơ đồ luồng

```
[Tap vào ProductCard]
      │
      ▼  context.push('/product/detail', extra: product)
[ProductDetailScreen.build()]
      │
      ▼  context.watch<ProductProvider>()        // <— Single Source of Truth
      ▼  _toProductModel(provider)
      │   ├─ Tìm trong provider.products theo id
      │   └─ Fallback: dùng widget.product (nếu chưa load)
      │
      └─ Hiển thị: ảnh hero, tên, giá, qty selector, nút Add cart / Mua ngay
```

### 3.3 Tại sao dùng `context.watch` mà không dùng `widget.product`?

Sau khi Edit một sản phẩm, `Provider.loadProducts()` đã refresh list. Nếu detail chỉ dựa vào `widget.product` (object cũ trong bộ nhớ) → user vẫn thấy data cũ.

`ProductDetailScreen` được sửa để luôn lấy data **mới nhất** từ provider:

```dart
@override
Widget build(BuildContext context) {
  final product = _toProductModel(context.watch<ProductProvider>());
  // ...
}
```

### 3.4 Thao tác trên detail

| Nút | Hành động |
|---|---|
| Icon "Sửa" | `context.push('/product/edit', extra: product)` |
| Icon "Xoá" | AlertDialog xác nhận → `deleteProduct(product.id)` → pop về list |
| Nút "+/- số lượng" | `setState(() => _quantity = v)` |
| Nút "Thêm giỏ" | `CartProvider.addToCart(product)` × số lượng |
| Nút "Mua ngay" | Giống "Thêm giỏ" (UX đơn giản) |

---

## 4. Update — Sửa sản phẩm

### 4.1 Sơ đồ luồng

```
[ProductDetailScreen → Icon Sửa]
      │
      ▼  context.push('/product/edit', extra: product)
[EditProductScreen]
      │
      ▼  initState() → controllers = TextEditingController(text: widget.product.*)
      │   (pre-fill form với data hiện tại)
      │
      ▼  User sửa + bấm "Cập nhật"
      │   validate + ProductModel.copyWith(...)
      │
      ▼  ProductProvider.updateProduct(updatedProduct)
      │      │
      │      ▼ DatabaseService.updateProduct(product)
      │      │     └─ PUT /api/products/:id
      │      ▼ loadProducts() → notifyListeners()
      │           └─ ProductDetailScreen tự rebuild với data mới
      │
      ◀── AppSnackBar.success("Cập nhật thành công")
      ▼  context.pop()
```

### 4.2 Code chính

- **UI**: `lib/screens/product/edit_product_screen.dart` → `_handleUpdate()`.
- **Provider**: `updateProduct(product)` → gọi `loadProducts()` sau khi PUT thành công.
- **Service**: `DatabaseService.updateProduct(product)` → `PUT /api/products/${product.id}`.

### 4.3 Single Source of Truth cho Product

```dart
// ProductProvider.updateProduct()
Future<void> updateProduct(ProductModel product) async {
  await _databaseService.updateProduct(product);
  await loadProducts();  // ← Refresh list → detail screen rebuild qua context.watch
}
```

Sau khi update, `context.pop()` quay lại detail. Nhờ `context.watch<ProductProvider>()`, detail sẽ tự thấy data mới trong `provider.products` mà **không cần back ra list rồi vào lại**.

---

## 5. Delete — Xoá sản phẩm

### 5.1 Sơ đồ luồng

```
[ProductDetailScreen → Icon Xoá]
      │
      ▼  AlertDialog "Bạn có chắc muốn xoá?"
      ▼  User chọn "Xoá"
      │
      ▼  ProductProvider.deleteProduct(product.id)
      │      │
      │      ▼ DatabaseService.deleteProduct(id)
      │      │     └─ DELETE /api/products/:id
      │      ▼ loadProducts()
      │
      ◀── AppSnackBar.success("Đã xoá sản phẩm")
      ▼  context.pop()  (về ProductList)
```

### 5.2 Code chính

- **UI**: `lib/screens/product/product_detail_screen.dart` → `_showDeleteDialog()`.
- **Provider**: `deleteProduct(productId)`.
- **Service**: `DatabaseService.deleteProduct(id)`.

---

## 6. Search — Tìm kiếm realtime

### 6.1 Sơ đồ luồng

```
[ProductListScreen > TextField search]
      │
      ▼  onChanged(value)
      │   ├─ ProductProvider.setSearchQuery(value)
      │   │     └─ _searchQuery = value → notifyListeners()
      │   └─ setState(() {})   (để xoá icon clear)
      │
      ▼  Consumer<ProductProvider> rebuild
      ▼  final products = provider.products
      │   └─ Lọc theo _searchQuery (client-side)
      │
      └─ ListView chỉ còn các sản phẩm khớp
```

### 6.2 Chi tiết lọc (trong ProductProvider.products)

```dart
final filtered = _searchQuery.isEmpty
    ? List.from(_products)
    : _products.where((p) =>
        p.name.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
```

- So sánh **không phân biệt hoa thường** (`toLowerCase()` cả 2 phía).
- Dùng `contains` → khớp một phần tên (gõ "lap" khớp "Laptop Gaming").

---

## 7. Sort — Sắp xếp theo giá

### 7.1 Sơ đồ luồng

```
[ProductListScreen > Dropdown sort]
      │
      ▼  onChanged(newSortType)
      │   └─ ProductProvider.setSortType(newSortType)
      │         └─ _sortType = ... → notifyListeners()
      │
      ▼  Provider.products getter gọi filtered.sort(...)
      │
      └─ UI cập nhật thứ tự
```

### 7.2 3 kiểu sort (enum `SortType`)

| Giá trị | Hành vi |
|---|---|
| `SortType.none` | Mặc định, giữ nguyên thứ tự server trả về. |
| `SortType.priceAsc` | `a.price.compareTo(b.price)` → rẻ → đắt. |
| `SortType.priceDesc` | `b.price.compareTo(a.price)` → đắt → rẻ. |

### 7.3 Phía server

Khi `setSortType`, provider cũng có thể truyền `sortType` cho API để sort từ MongoDB (xem `loadProducts()`):

```dart
String? sortTypeStr;
if (_sortType == SortType.priceAsc)  sortTypeStr = 'price_asc';
if (_sortType == SortType.priceDesc) sortTypeStr = 'price_desc';

_products = await _databaseService.getProducts(sortType: sortTypeStr);
```

---

## 8. Tóm tắt các hàm quan trọng của ProductProvider

| Hàm | File | Mô tả |
|---|---|---|
| `loadProducts()` | `lib/providers/product_provider.dart` | Gọi `GET /api/products` (kèm sortType). |
| `addProduct(product)` | cùng file | `POST` + refresh. |
| `updateProduct(product)` | cùng file | `PUT /api/products/:id` + refresh. |
| `deleteProduct(id)` | cùng file | `DELETE /api/products/:id` + refresh. |
| `setSearchQuery(value)` | cùng file | Lưu `_searchQuery`, notify. |
| `setSortType(sortType)` | cùng file | Lưu `_sortType`, notify. |
| getter `products` | cùng file | Filter + sort trả về list hiển thị. |
| getter `isLoading`, `sortType` | cùng file | State phụ để UI render. |

## 9. Endpoint backend liên quan

| Method | Endpoint | Mô tả |
|---|---|---|
| `GET` | `/api/products?sortType=price_asc\|price_desc` | Danh sách sản phẩm |
| `POST` | `/api/products` | Thêm sản phẩm |
| `GET` | `/api/products/:id` | Chi tiết 1 sản phẩm |
| `PUT` | `/api/products/:id` | Cập nhật sản phẩm |
| `DELETE` | `/api/products/:id` | Xoá sản phẩm |

Xem chi tiết tại `backend/docs/API.md` và `backend/docs/PRODUCT_FLOW.md`.
