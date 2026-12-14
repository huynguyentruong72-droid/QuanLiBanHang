# Website Quản Lý Bán Hàng Online

Đồ án Java nâng cao: Servlet + JSP + JDBC (MySQL), Maven, Bootstrap 5.

## 📁 Kiến trúc

```
model      -> đối tượng dữ liệu (User, Product, Category, Order...)
dao        -> tầng truy xuất database (PreparedStatement, chống SQL Injection)
util       -> DBConnection, PasswordUtil (BCrypt)
controller -> Servlet xử lý request (dùng @WebServlet, không cần khai báo trong web.xml)
filter     -> AuthFilter (yêu cầu đăng nhập), AdminFilter (yêu cầu quyền admin)
webapp     -> các trang JSP (Bootstrap 5, JSTL)
```

## 🛠️ Yêu cầu cài đặt

- JDK 11+
- Eclipse IDE for Enterprise Java Developers (có hỗ trợ Maven + Dynamic Web Project)
- Apache Tomcat 9 (hoặc 10, nhưng project này dùng namespace `javax.servlet` nên khuyên dùng Tomcat 9)
- MySQL 8.x
- Maven (đã tích hợp sẵn trong Eclipse)

## 🚀 Các bước chạy project trên Eclipse

### 1. Tạo database
Mở MySQL Workbench (hoặc terminal), chạy toàn bộ nội dung file `database/schema.sql`.
File này sẽ tự tạo database `quanlybanhang`, các bảng, và dữ liệu mẫu (8 sản phẩm, 4 danh mục, 1 tài khoản admin).

```
mysql -u root -p < database/schema.sql
```

### 2. Cấu hình kết nối database
Mặc định app kết nối `jdbc:mysql://localhost:3306/quanlybanhang` với user `root`, mật khẩu rỗng
(xem `src/main/java/com/cuahang/util/DBConnection.java`). Nếu MySQL của bạn có mật khẩu khác,
không cần sửa code — đặt biến môi trường trước khi chạy Tomcat:
```
export DB_USER=root
export DB_PASSWORD=mat_khau_mysql_cua_ban
# tuỳ chọn: export DB_URL="jdbc:mysql://host:3306/quanlybanhang?..."
```
(hoặc truyền `-Ddb.user=... -Ddb.password=...` vào JVM của Tomcat, ví dụ qua VM arguments trong Eclipse.)

### 3. Import project vào Eclipse
- Mở Eclipse → `File` → `Import` → `Maven` → `Existing Maven Projects`
- Chọn thư mục `QuanLyBanHang` (thư mục chứa file `pom.xml`)
- Eclipse sẽ tự tải các thư viện (MySQL connector, JSTL, jBCrypt...) — chờ Maven build xong.

Nếu Eclipse không tự nhận là Dynamic Web Project, chuột phải vào project → `Properties` →
`Project Facets` → tick `Dynamic Web Module` (version 4.0) và `Java` (version 11).

### 4. Gắn Tomcat Server
- Chuột phải project → `Run As` → `Run on Server`
- Chọn Apache Tomcat 9 (nếu chưa có, tải tại tomcat.apache.org và add vào Eclipse qua `Window` → `Preferences` → `Server` → `Runtime Environments`)

### 5. Truy cập ứng dụng
Mặc định: `http://localhost:8080/QuanLyBanHang/`

**Tài khoản admin có sẵn:**
- Email: `admin@shop.com`
- Mật khẩu: `admin123`

Hoặc tự đăng ký tài khoản khách hàng mới qua trang `/register`.

## ✅ Danh sách chức năng

**Khách hàng:**
- Đăng ký / đăng nhập (mật khẩu mã hóa BCrypt)
- Xem, tìm kiếm, lọc theo danh mục, phân trang sản phẩm
- Xem chi tiết sản phẩm
- Giỏ hàng: thêm / cập nhật số lượng / xóa
- Đặt hàng (transaction đảm bảo không bị âm kho khi 2 người mua cùng lúc)
- Xem lịch sử đơn hàng và chi tiết từng đơn

**Admin** (`/admin/...`, được bảo vệ bởi `AdminFilter`):
- CRUD sản phẩm (thêm/sửa/xóa, gán danh mục, quản lý tồn kho)
- CRUD danh mục
- Xem danh sách đơn hàng của toàn hệ thống, cập nhật trạng thái đơn hàng

## 🔒 Các điểm bảo mật đã áp dụng (điểm cộng khi báo cáo)

1. **PreparedStatement mọi truy vấn** → chống SQL Injection hoàn toàn
2. **BCrypt hash mật khẩu** với salt ngẫu nhiên → không lưu plain text, chống rainbow table
3. **Transaction JDBC** khi tạo đơn hàng (`conn.setAutoCommit(false)`) → nếu hết hàng giữa chừng sẽ rollback toàn bộ, không tạo đơn hàng "ma"
4. **Filter kiểm tra session** → chặn truy cập trực tiếp URL giỏ hàng/đơn hàng/admin khi chưa đăng nhập hoặc không đủ quyền
5. **Kiểm tra quyền sở hữu đơn hàng** → user A không thể xem đơn hàng của user B bằng cách đổi `id` trên URL
6. **Validate dữ liệu ở server**, không chỉ tin tưởng JavaScript phía client

## 💡 Gợi ý mở rộng nếu muốn nâng điểm thêm

- Thêm biểu đồ thống kê doanh thu (Chart.js) ở trang admin
- Upload ảnh sản phẩm thật thay vì dán link URL
- Thêm chức năng đánh giá/bình luận sản phẩm
- Gửi email xác nhận đơn hàng (JavaMail API)
- Áp dụng mã giảm giá (voucher)
