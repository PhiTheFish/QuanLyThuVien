# 📚 QUẢN LÝ THƯ VIỆN

Phần mềm Quản lý Thư viện được xây dựng bằng ngôn ngữ Java, sử dụng Java Swing để thiết kế giao diện và Microsoft SQL Server để lưu trữ dữ liệu.

Dự án hỗ trợ đăng nhập hệ thống và quản lý thông tin sách với các chức năng thêm, sửa, xóa và hiển thị dữ liệu.

## ✨ 1. Chức năng chính

### 🔐 Đăng nhập hệ thống
- Đăng nhập bằng tài khoản và mật khẩu.
- Kiểm tra thông tin đăng nhập.
- Truy cập giao diện quản lý sau khi đăng nhập.

### 📖 Quản lý sách
- Hiển thị danh sách sách.
- Thêm sách mới.
- Chỉnh sửa thông tin sách.
- Xóa thông tin sách.
- Chọn sách từ bảng để xem thông tin.
- Làm mới danh sách sau khi thao tác.

## 🛠 2. Công nghệ sử dụng

| Công nghệ | Mô tả |
|---|---|
| Java JDK 11 | Ngôn ngữ lập trình |
| Java Swing | Thiết kế giao diện |
| JDBC | Kết nối cơ sở dữ liệu |
| Microsoft SQL Server | Hệ quản trị cơ sở dữ liệu |
| SQL Server JDBC Driver | Thư viện kết nối SQL Server |
| Eclipse IDE | Môi trường phát triển |

## 📂 3. Cấu trúc dự án

```text
QuanLyThuVien/
│
├── src/
│   ├── Main/
│   │   ├── DangNhap.java
│   │   └── QuanLySach.java
│   │
│   └── module-info.java
│
├── libraries/
│   └── mssql-jdbc-13.6.0.jre11.jar
│
├── bin/
│
├── script.sql
├── .classpath
├── .project
└── README.md
```

## ⚙️ 4. Yêu cầu hệ thống

- Java JDK 11 trở lên.
- Eclipse IDE.
- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Microsoft SQL Server JDBC Driver.

## 🚀 5. Hướng dẫn cài đặt

### Bước 1: Tạo cơ sở dữ liệu

1. Mở SQL Server Management Studio.
2. Kết nối đến SQL Server.
3. Mở file `script.sql`.
4. Thực thi toàn bộ nội dung script để tạo cơ sở dữ liệu và các bảng cần thiết.

Tên cơ sở dữ liệu:

```sql
QuanLyThuvien
```

### Bước 2: Cấu hình kết nối SQL Server

Mở các file `DangNhap.java` và `QuanLySach.java`.

Tìm phần khai báo thông tin kết nối và điều chỉnh theo SQL Server trên máy tính của bạn.

Ví dụ:

```java
String url = "jdbc:sqlserver://localhost\\SQLEXPRESS:1433;databaseName=QuanLyThuvien;encrypt=true;trustServerCertificate=true;";
```

Thông tin tài khoản:

```java
String dbUser = "admin";
String dbPass = "123456";
```

Lưu ý: Thay `localhost\\SQLEXPRESS` bằng tên Server/Instance SQL Server thực tế của bạn.

### Bước 3: Import project vào Eclipse

1. Mở Eclipse IDE.
2. Chọn **File → Import**.
3. Chọn **General → Existing Projects into Workspace**.
4. Chọn thư mục chứa project.
5. Nhấn **Finish**.
6. Kiểm tra thư viện JDBC trong Build Path.

### Bước 4: Chạy chương trình

1. Mở file `DangNhap.java`.
2. Nhấn chuột phải.
3. Chọn **Run As → Java Application**.
4. Giao diện đăng nhập sẽ xuất hiện.

## 🔑 6. Tài khoản đăng nhập

Tài khoản SQL Server mặc định được thiết lập trong script:

| Tài khoản | Mật khẩu |
|---|---|
| admin | 123456 |

**Lưu ý bảo mật:** Tài khoản `admin` trong script được cấp quyền `sysadmin`. Đây là quyền quản trị toàn bộ SQL Server, chỉ nên sử dụng trong môi trường học tập và thử nghiệm. Không nên sử dụng cấu hình này khi triển khai thực tế.

## 📝 7. Kết quả thực hiện

Sau khi cài đặt và cấu hình thành công, chương trình có thể:

- Hiển thị giao diện đăng nhập.
- Kết nối với cơ sở dữ liệu SQL Server.
- Hiển thị danh sách sách.
- Thêm, sửa và xóa thông tin sách.
- Cập nhật dữ liệu trên giao diện.

## 👨‍💻 8. Thông tin dự án

- **Tên đề tài:** Phần mềm Quản lý Thư viện
- **Ngôn ngữ:** Java
- **Giao diện:** Java Swing
- **Cơ sở dữ liệu:** Microsoft SQL Server
- **IDE:** Eclipse

---

⭐ *Dự án được thực hiện với mục đích học tập và thực hành lập trình Java kết hợp cơ sở dữ liệu SQL Server.*
