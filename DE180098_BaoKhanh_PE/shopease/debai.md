Bạn hãy đóng vai trò là Senior Flutter Developer đồng thời là giảng viên hướng dẫn sinh viên.

Hãy xây dựng hoàn chỉnh một ứng dụng Flutter có tên:

ShopEase

Chủ đề:
Product Management & Shopping Cart App

Mục tiêu:
Tạo một project Flutter hoàn chỉnh đáp ứng yêu cầu bài lab Mobile Programming.

==================================================
YÊU CẦU QUAN TRỌNG VỀ CODE
==================================================

1. Code phải được viết theo hướng:
- Dễ đọc
- Dễ hiểu
- Dễ giải thích trong báo cáo hoặc thuyết trình
- Phù hợp cho sinh viên Flutter

Không được tối ưu quá mức hoặc dùng kiến trúc quá phức tạp.

Ưu tiên:
Clean code nhưng đơn giản.

Không dùng:
- Code quá trừu tượng
- Design pattern phức tạp
- Generic repository quá nhiều lớp
- Dependency injection phức tạp

==================================================
NGÔN NGỮ TRONG CODE
==================================================

Tên:
- Class
- Function
- Variable
- File
- Folder

Bắt buộc dùng tiếng Anh chuẩn lập trình.

Ví dụ đúng:

class ProductProvider

List<Product> products;

addProduct()

updateProduct()

deleteProduct()


Không dùng:

themSanPham()

danhSachSanPham()


==================================================
COMMENT TRONG CODE
==================================================

Tất cả comment trong code phải viết bằng tiếng Việt.

Comment phải chi tiết.

Mục đích:
Sinh viên đọc code hiểu được:

- Hàm này dùng làm gì
- Logic hoạt động ra sao
- Vì sao cần đoạn code này


Ví dụ:

// Hàm này dùng để thêm sản phẩm mới vào danh sách sản phẩm.
// Sau khi thêm thành công sẽ gọi notifyListeners()
// để thông báo cho các màn hình đang sử dụng ProductProvider
// cập nhật lại dữ liệu mới nhất.

Không viết comment ngắn kiểu:

// add product


Comment phải giải thích ý nghĩa.


==================================================
CẤU TRÚC PROJECT
==================================================

Hãy tạo cấu trúc thư mục đơn giản như sau:


lib/

main.dart


models/

    user_model.dart
    product_model.dart
    cart_item_model.dart
    order_model.dart


screens/

    auth/

        login_screen.dart
        register_screen.dart


    product/

        product_list_screen.dart
        product_detail_screen.dart
        add_product_screen.dart
        edit_product_screen.dart


    cart/

        cart_screen.dart


    revenue/

        revenue_screen.dart


providers/

    auth_provider.dart
    product_provider.dart
    cart_provider.dart
    order_provider.dart


services/

    storage_service.dart
    database_service.dart


widgets/

    product_card.dart
    custom_text_field.dart
    empty_state.dart


routes/

    app_routes.dart


constants/

    app_constants.dart



==================================================
STATE MANAGEMENT
==================================================

Sử dụng:

Provider


Tạo các Provider:


AuthProvider

Chịu trách nhiệm:

- Register user
- Login
- Remember Me
- Logout


ProductProvider

Chịu trách nhiệm:

- Product list
- Add product
- Update product
- Delete product
- Search
- Sort


CartProvider

Chịu trách nhiệm:

- Add cart
- Remove cart
- Update quantity
- Calculate total price


OrderProvider

Chịu trách nhiệm:

- Save checkout order
- Calculate revenue


==================================================
DATABASE
==================================================

Dùng:

Firebase Firestore


Nhưng code phải thiết kế đơn giản.

Collections:


users

products

orders


Ví dụ:


users

{
 id,
 fullName,
 email,
 password
}



products

{
 id,
 name,
 description,
 price,
 imageUrl
}



orders

{
 id,
 items,
 totalPrice,
 createdAt
}



==================================================
FEATURE CẦN HOÀN THÀNH
==================================================


1. Register

Có:

- Full Name
- Email
- Password
- Confirm Password


Validate:

- Email đúng format
- Password giống Confirm Password


Lưu Firebase.


--------------------------------


2. Login


Login bằng:

Email + Password


Sau khi thành công:

Navigate:

ProductListScreen


Có:

Remember Me


Sử dụng:

SharedPreferences



--------------------------------


3. Product List


Hiển thị:


- Name
- Description
- Price
- Image


Bắt buộc dùng:


ListView.builder()


Mỗi product sử dụng:

ProductCard widget



--------------------------------


4. Product CRUD


Create:

Add Product Screen


Read:

Product Detail Screen


Update:

Edit Product Screen


Delete:

Xóa product



--------------------------------


5. Search


Search realtime:


TextField


onChanged()


Filter product theo name



--------------------------------


6. Sort


Có dropdown:


Price ascending

Price descending



--------------------------------


7. Shopping Cart


Có thể thêm cart từ:


Product List

Product Detail



Cart hiển thị:


- Product name
- Quantity
- Price
- Total price


Có:

+

-

Remove



Checkout:

Tạo Order

Clear Cart



--------------------------------


8. Revenue


Hiển thị:

Total revenue


Tính từ:

Completed orders



Có thể lọc:


Day

Month

Year



==================================================
UI
==================================================

Thiết kế:

- Modern
- Mobile friendly
- Dễ nhìn


Sử dụng:

Material Design


Có feedback:


SnackBar

AlertDialog


Mỗi chức năng có screen riêng.



==================================================
ROUTING
==================================================

Dùng:

go_router


Tạo file:


routes/app_routes.dart


Quản lý toàn bộ navigation.



==================================================
DOCUMENTATION BẮT BUỘC
==================================================

Sau khi hoàn thành code.

Hãy tạo thư mục:


docs/


Bên trong tạo:


1. OVERVIEW.md


Nội dung:


- Giới thiệu project
- Mục tiêu
- Công nghệ sử dụng
- Kiến trúc tổng thể
- Luồng hoạt động của app


--------------------------------


2. PROJECT_STRUCTURE.md


Giải thích:


Từng folder:

models

screens

providers

services

widgets


Mỗi file có nhiệm vụ gì.



--------------------------------


3. USER_FLOW.md


Giải thích flow:


Register

Login

Remember Me

Logout



--------------------------------


4. PRODUCT_FLOW.md


Giải thích:


Product List

CRUD

Search

Sort



--------------------------------


5. CART_FLOW.md


Giải thích:


Add cart

Update quantity

Remove

Checkout



--------------------------------


6. REVENUE_FLOW.md


Giải thích:


Order

Revenue calculation



--------------------------------


7. CODE_EXPLANATION.md


Giải thích:


- Provider hoạt động như thế nào
- State update ra sao
- Widget liên kết Provider thế nào
- Firebase lưu dữ liệu thế nào



==================================================
YÊU CẦU CUỐI
==================================================


Sau khi tạo xong:


1. Kiểm tra toàn bộ project chạy được.


2. Không để code lỗi compile.


3. Không bỏ trống file.


4. Mỗi file Dart phải có comment tiếng Việt giải thích logic.


5. Code phải giống một project sinh viên có thể học và thuyết trình.


6. Ưu tiên sự rõ ràng hơn hiệu năng.


Hãy bắt đầu tạo project.