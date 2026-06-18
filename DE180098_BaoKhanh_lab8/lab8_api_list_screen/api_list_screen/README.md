# Lab 8: Building an API-powered List Screen (Flutter + REST API)

Dự án này đã thực hiện đầy đủ các yêu cầu của **Lab 8** với cấu trúc mã nguồn sạch, phân chia trách nhiệm rõ ràng (Separation of Concerns), và giao diện hiện đại (Slate/Indigo Design System).

---

## 1. Vai trò của từng thư mục trong cấu trúc dự án (`lib/`)

Dự án tuân thủ cấu trúc thư mục chuẩn được yêu cầu:

* **[models/]**:
  * Chứa lớp `PostModel` để định nghĩa cấu trúc dữ liệu của một bài đăng (post).
  * Chuyển đổi dữ liệu JSON thô nhận được từ API thành đối tượng Dart thông qua `factory PostModel.fromJson()`.
  * Không chứa bất kỳ logic nghiệp vụ hoặc logic gọi mạng (Networking) nào.
* **[services/]**:
  * Chứa lớp `ApiService` chịu trách nhiệm giao tiếp trực tiếp với REST API (sử dụng thư viện `http`).
  * Thực hiện việc gửi request, nhận response, kiểm tra mã trạng thái (`statusCode`), decode JSON và trả về kết quả kiểu `List<PostModel>`.
  * Giúp ẩn các chi tiết kỹ thuật HTTP khỏi lớp giao diện (UI Layer).
* **[screens/]**:
  * Chứa `PostListScreen` là màn hình chính của ứng dụng.
  * Chỉ chịu trách nhiệm quản lý trạng thái hiển thị (Loading, Error, Empty, Success) bằng cách sử dụng `FutureBuilder`.
* **[widgets/]**:
  * Chứa `PostCard` là một component UI nhỏ độc lập, chịu trách nhiệm render thông tin chi tiết của từng bài đăng.
  * Tách biệt widget giúp mã nguồn màn hình chính ngắn gọn và dễ bảo trì hơn.

---

## 2. Luồng chạy của ứng dụng (Data Flow)

Luồng hoạt động từ lúc khởi chạy ứng dụng đến khi hiển thị giao diện như sau:

```
Người dùng mở ứng dụng (main.dart)
       │
       ▼
Màn hình PostListScreen khởi chạy (initState)
       │
       ▼
Gọi ApiService.fetchPosts() để yêu cầu dữ liệu
       │
       ▼
Gửi HTTP GET Request tới REST API (jsonplaceholder.typicode.com/posts)
       │
       ▼
Nhận dữ liệu JSON từ API và chuyển đổi bằng PostModel.fromJson()
       │
       ▼
FutureBuilder lắng nghe trạng thái của Future:
  ├── [Trạng thái Chờ]    ==> Hiển thị CircularProgressIndicator (Loading)
  ├── [Trạng thái Lỗi]    ==> Hiển thị thông điệp lỗi + Nút "Retry" để tải lại
  └── [Trạng thái Thành công] ==> Truyền dữ liệu vào ListView.builder
       │
       ▼
ListView.builder lặp qua danh sách và hiển thị từng PostCard
```

---

## 3. Các điểm nổi bật trong việc tuân thủ yêu cầu

1. **Quản lý Trạng thái Mạng Tốt**: Việc gán `Future` vào biến trạng thái `_postsFuture` trong `initState` giúp ngăn chặn việc gọi lại API không cần thiết mỗi khi Widget build lại.
2. **Xử lý Lỗi & Tải lại (Error Handling & Retry)**: Khi gặp lỗi kết nối hoặc API trả về mã lỗi, ứng dụng hiển thị màn hình báo lỗi trực quan và cung cấp nút **Retry** giúp người dùng tải lại dữ liệu mà không cần khởi động lại ứng dụng.
3. **Giao diện Hiện đại (Modern UI)**:
   * Thanh appBar gọn gàng với viền phân cách mỏng.
   * Danh sách hiển thị dưới dạng các thẻ Card được bo góc tròn kèm bóng đổ nhẹ.
   * Cột hiển thị ID bên trái sử dụng dải màu Gradient Indigo thời thượng để tạo điểm nhấn thị giác.
4. **Code Style chuẩn**: Viết code an toàn với Null Safety, đặt tên biến tường minh (`posts`, `_apiService`, `_postsFuture`), comment ngắn gọn tại các điểm quan trọng để phục vụ quá trình trình bày/demo.

