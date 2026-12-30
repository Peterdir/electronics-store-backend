# Electronics Store Backend (`ecommerce-backend`)

Hệ thống Backend RESTful API cho nền tảng thương mại điện tử kinh doanh thiết bị điện tử, được xây dựng bằng **Spring Boot 4** và **Java 21** theo kiến trúc **Modular Monolith**. Hệ thống phục vụ đầy đủ cả luồng mua sắm cho khách hàng (thành viên & khách vãng lai) lẫn trang quản trị vận hành, phân tích doanh thu và báo cáo.

---

## Tổng quan kiến trúc

```mermaid
flowchart TB
    subgraph Client["Client Tier (Frontend)"]
        CS["Customer Storefront (ReactJS)"]
        AD["Admin Dashboard (ReactJS)"]
    end

    subgraph App["Application Tier (Spring Boot 4 · Java 21)"]
        BE["RESTful API Core\nJWT + Google OAuth2 · Caffeine Cache · Scheduled Workers"]
    end

    subgraph ThirdParty["External Services"]
        GOOGLE["Google Identity Services (JWKS)"]
        VNP["VNPay Payment Gateway"]
        MAIL["Email Service (Brevo API / Gmail SMTP)"]
    end

    subgraph Data["Data Tier"]
        DB[("MySQL 8+ (InnoDB)")]
        REDIS[("Redis (Token Blacklist & Rate Limit)")]
    end

    CS & AD -- "HTTPS / JSON" --> BE
    BE -- "Verify ID Token" --> GOOGLE
    BE -- "Payment URL / IPN" --> VNP
    BE -- "Transactional Email" --> MAIL
    BE -- "JPA / HikariCP" --> DB
    BE -- "Auth & Rate Limit" --> REDIS
```

### Điểm nổi bật về kỹ thuật
- **Kiến trúc Modular Monolith (16 module nghiệp vụ):** Tách biệt rõ `controller`, `service`, `repository`, `entity`, `dto`, `mapper` theo từng miền nghiệp vụ, dễ bảo trì và mở rộng.
- **Bảo mật Stateless JWT & OAuth2:** Xác thực bằng Access Token (HS256), hỗ trợ đăng nhập Google thông qua xác thực ID Token với JWKS; tích hợp **Redis** để lưu danh sách thu hồi token (`blacklist`) khi đăng xuất và khóa phiên tức thì (`user_blocked`) khi khóa tài khoản. Phân quyền chi tiết theo 4 vai trò (`ADMIN`, `MANAGER`, `STAFF`, `CUSTOMER`).
- **Giữ chỗ tồn kho khi Checkout & Chống bán vượt tồn:** Hỗ trợ phiên giữ hàng (`Checkout Session`, mặc định giữ chỗ **10 phút**, giới hạn tần suất tạo phiên qua Redis), khóa bi quan / cập nhật nguyên tử theo thứ tự SKU tăng dần để chống deadlock và đảm bảo toàn vẹn tồn kho khi nhiều người mua đồng thời.
- **Tác vụ nền tự động (Scheduled Workers):**
  - `CheckoutSessionCleanupWorker`: Tự động thu hồi tồn kho từ các phiên giữ chỗ quá hạn.
  - `OrderPaymentExpirationWorker`: Tự động hủy đơn VNPay chưa thanh toán sau **15 phút** và hoàn lại tồn kho / lượt mã giảm giá.
  - `OrderEmailWorker`: Gửi email xác nhận đơn hàng theo cơ chế outbox bất đồng bộ.
- **Tối ưu hiệu năng & Caching:** Sử dụng **Caffeine Cache** cho 6 nhóm dữ liệu đọc nhiều (`categories`, `brands`, `products`, `product_details`, `product_suggestions`, `product_reviews`) kết hợp `TransactionAwareCacheDecorator` để đảm bảo xóa cache sau khi giao dịch DB commit thành công; bật nén Gzip, tắt Open Session in View (`open-in-view=false`), cấu hình batch fetch (`default_batch_fetch_size=50`) và HikariCP tối ưu.
- **Định danh phân tán TSID 64-bit:** Sinh khóa chính bằng `tsid-creator` và tuần tự hóa dạng `String` trên JSON để tương thích an toàn với JavaScript/TypeScript.
- **Gửi email linh hoạt:** Tự động sử dụng **Brevo HTTP API** (khi có `BREVO_API_KEY`) hoặc **Gmail SMTP** kết hợp template HTML bằng **Thymeleaf**.

---

## Công nghệ sử dụng

| Nhóm | Công nghệ |
|---|---|
| **Ngôn ngữ & Framework** | Java 21, Spring Boot 4.1.1 (WebMVC, Data JPA, Validation, Cache) |
| **Bảo mật & Xác thực** | Spring Security, OAuth2 Resource Server (JWT HS256), Google ID Token (JWKS), BCrypt |
| **Cơ sở dữ liệu & Cache** | MySQL 8+ (InnoDB, HikariCP), Redis, Caffeine Cache |
| **Thanh toán & Email** | VNPay Sandbox Gateway (Payment URL + IPN/Return), Brevo API / JavaMail SMTP, Thymeleaf |
| **Tài liệu API** | SpringDoc OpenAPI 3 / Swagger UI (`springdoc-openapi-starter-webmvc-ui 3.1.0`) |
| **Khác** | Lombok, TSID Creator (`5.2.6`) |
| **Kiểm thử & DevOps** | JUnit 5, Mockito, JaCoCo (`0.8.12`), k6 (Load Testing), Docker (Multi-stage), GitHub Actions CI |

---

## Tính năng chính

### Khách hàng & Khách vãng lai (Customer / Guest)
- **Tài khoản & Hồ sơ:** Đăng ký, xác thực email, đăng nhập tài khoản nội bộ hoặc **Google Sign-In**, quên/đặt lại mật khẩu, đổi mật khẩu, cập nhật thông tin cá nhân, sổ địa chỉ giao hàng.
- **Khám phá & Mua sắm:** Duyệt sản phẩm theo danh mục/thương hiệu, tìm kiếm gợi ý (`suggest`), lọc, sắp xếp, xem chi tiết đa biến thể (SKU), so sánh sản phẩm, danh sách yêu thích (`wishlist`), xem chính sách cửa hàng.
- **Giỏ hàng & Khuyến mãi:** Quản lý giỏ hàng, kiểm tra tồn kho trước khi đặt hàng, xem và thu thập mã giảm giá (`coupon`).
- **Đặt hàng & Thanh toán:** Giữ chỗ tồn kho khi vào trang checkout, đặt hàng cho cả thành viên và khách vãng lai (**Guest Checkout**), thanh toán **COD** hoặc trực tuyến qua **VNPay**, tra cứu / thanh toán lại / hủy đơn khách vãng lai bằng liên kết bảo mật qua email (`HttpOnly Cookie`).
- **Hậu mãi:** Theo dõi lịch sử đơn hàng, mua lại, hủy đơn, gửi yêu cầu trả hàng kèm ảnh minh chứng, viết/chỉnh sửa đánh giá sản phẩm đã mua.

### Quản trị & Vận hành (Admin / Manager / Staff)
- **Quản lý danh mục & sản phẩm:** CRUD danh mục, thương hiệu (kèm logo), sản phẩm, biến thể (SKU), quản lý hình ảnh sản phẩm.
- **Quản lý kho hàng:** Theo dõi tồn kho, tồn khả dụng, điều chỉnh nhập/xuất kho và lưu lịch sử biến động tồn kho (`inventory_history`).
- **Quản lý đơn hàng & trả hàng:** Xác nhận, cập nhật trạng thái giao vận, hủy đơn, xét duyệt/từ chối yêu cầu trả hàng và hoàn tồn kho tự động.
- **Quản lý người dùng, mã giảm giá & đánh giá:** Phân quyền, khóa/mở khóa tài khoản, tạo và quản lý coupon, kiểm duyệt và phản hồi đánh giá khách hàng.
- **Thống kê & Báo cáo:** Dashboard tổng quan kinh doanh theo thời gian, xem trước báo cáo doanh thu và xuất file **CSV** (`UTF-8`).

---

## Cấu trúc dự án & Nhóm API

```text
ecommerce-backend/
├── .github/workflows/ci.yml        # GitHub Actions CI (Build, Unit Test, JaCoCo Coverage)
├── k6/                             # Kịch bản kiểm thử tải với k6
├── sequence-diagrams/              # 34 sơ đồ tuần tự UML (.mmd)
├── src/
│   ├── main/
│   │   ├── java/com/ecommerce/backend/
│   │   │   ├── common/             # Exception handling, FileStorage, MailService, TSID
│   │   │   ├── config/             # Security, Cache, OpenAPI, WebMvc, MySQL Dialect
│   │   │   ├── security/           # JwtService, GoogleTokenVerifier
│   │   │   └── modules/            # 16 module nghiệp vụ độc lập
│   │   └── resources/
│   │       ├── application.properties
│   │       ├── templates/mail/     # Template email Thymeleaf
│   │       └── seed_*.sql          # Script SQL khởi tạo dữ liệu mẫu
│   └── test/                       # 37 bộ kiểm thử đơn vị (Unit Tests)
├── Dockerfile                      # Multi-stage Docker build (Temurin JDK/JRE 21)
└── pom.xml
```

### Tổng hợp các nhóm API chính

| Module | Public / Customer Endpoint | Admin / Management Endpoint |
|---|---|---|
| **Auth & User** | `/api/auth`, `/api/users` | `/api/admin/users` |
| **Address** | `/api/addresses` | — |
| **Category** | `/api/categories` | `/api/admin/categories` |
| **Brand** | `/api/brands` | `/api/admin/brands` |
| **Product** | `/api/products` | `/api/admin/products` |
| **Inventory** | — | `/api/admin/inventory` |
| **Cart & Wishlist** | `/api/cart`, `/api/wishlists` | — |
| **Coupon** | `/api/coupon-offers`, `/api/coupons/mine`, `/api/coupons/{id}/collect` | `/api/admin/coupons` |
| **Order & Checkout** | `/api/checkout-sessions`, `/api/orders`, `/api/guest-orders` | `/api/admin/orders` |
| **Payment (VNPay)** | `/api/payments` | — |
| **Return Request** | `/api/return-requests` | `/api/admin/return-requests` |
| **Review** | `/api/products/{id}/reviews`, `/api/reviews` | `/api/admin/reviews` |
| **Policy** | `/api/policies` | — |
| **Dashboard & Report** | — | `/api/admin/dashboard`, `/api/admin/reports` |

---

## Hướng dẫn cài đặt & chạy dự án

### 1. Yêu cầu môi trường
- **JDK 21** (khuyến nghị Eclipse Temurin 21)
- **MySQL 8.0+**
- **Redis 6+** (dùng cho thu hồi JWT, khóa tài khoản và rate limiting)

### 2. Cấu hình biến môi trường

Dự án đọc cấu hình từ biến môi trường (với giá trị mặc định cho môi trường phát triển cục bộ trong `src/main/resources/application.properties`):

| Biến môi trường | Mặc định | Mô tả |
|---|---|---|
| `PORT` | `8081` | Cổng chạy ứng dụng |
| `DB_URL` | `jdbc:mysql://localhost:3306/ecommerce_db` | JDBC URL kết nối MySQL |
| `DB_USERNAME` | `root` | Tên đăng nhập MySQL |
| `DB_PASSWORD` | *(trống)* | Mật khẩu MySQL |
| `REDIS_HOST` | `localhost` | Địa chỉ máy chủ Redis |
| `REDIS_PORT` | `6379` | Cổng Redis |
| `REDIS_PASSWORD` | *(trống)* | Mật khẩu Redis (nếu có) |
| `REDIS_SSL` | `false` | Bật TLS khi dùng Redis cloud (ví dụ Upstash) |
| `JWT_SECRET` | *(khóa dev mặc định)* | Khóa bí mật ký JWT HS256 (tối thiểu 256-bit) |
| `GOOGLE_CLIENT_ID` | *(trống)* | Google OAuth2 Client ID để xác thực Google Sign-In |
| `VNPAY_TMN_CODE` | *(trống)* | Mã website tích hợp VNPay Sandbox |
| `VNPAY_HASH_SECRET` | *(trống)* | Chuỗi bí mật tạo chữ ký VNPay |
| `VNPAY_RETURN_URL` | `http://localhost:3000/payment/result` | URL Frontend nhận kết quả thanh toán |
| `BREVO_API_KEY` | *(trống)* | API Key Brevo (ưu tiên dùng nếu được cấu hình) |
| `MAIL_USERNAME` / `MAIL_PASSWORD` | *(trống)* | Tài khoản SMTP Gmail dự phòng khi không dùng Brevo |
| `MAIL_FROM` | `noreply@ecommerce.com` | Địa chỉ email người gửi |
| `APP_BASE_URL` | `http://localhost:8081` | URL gốc của Backend |
| `APP_FRONTEND_URL` | `http://localhost:3000` | URL Frontend cho các liên kết xác thực/đặt lại mật khẩu |
| `APP_CORS_ALLOWED_ORIGINS` | `http://localhost:3000,http://localhost:5173` | Danh sách origin được phép gọi API (phân tách bằng dấu phẩy) |

### 3. Chạy ứng dụng ở máy cục bộ (Local)

1. Tạo cơ sở dữ liệu MySQL:
   ```sql
   CREATE DATABASE ecommerce_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
2. Khởi chạy Redis (local hoặc Docker):
   ```bash
   docker run -d --name ecommerce-redis -p 6379:6379 redis:7-alpine
   ```
3. Chạy ứng dụng bằng Maven Wrapper:
   - **Linux / macOS:**
     ```bash
     ./mvnw spring-boot:run
     ```
   - **Windows (PowerShell / CMD):**
     ```powershell
     .\mvnw.cmd spring-boot:run
     ```
4. *(Tùy chọn)* Sau khi ứng dụng khởi động lần đầu để Hibernate tạo schema, bạn có thể nạp dữ liệu mẫu từ các tệp `src/main/resources/seed_01_categories.sql` đến `seed_17_reviews.sql` theo đúng thứ tự đánh số. Mật khẩu chung của các tài khoản demo trong bộ seed (như `admin@example.com`, `customer.main@example.com`) là `Demo@1234`.

### 4. Chạy bằng Docker

```bash
docker build -t electronics-store-backend .
docker run -p 8081:8081 \
  -e DB_URL="jdbc:mysql://<host>:3306/ecommerce_db" \
  -e DB_USERNAME="<user>" \
  -e DB_PASSWORD="<password>" \
  -e REDIS_HOST="<redis-host>" \
  -e JWT_SECRET="<your-256-bit-secret>" \
  electronics-store-backend
```

---

## Tài liệu API (Swagger / OpenAPI)

Khi ứng dụng đang chạy ở cổng mặc định `8081`:
- **Swagger UI:** `http://localhost:8081/swagger-ui.html`
- **OpenAPI JSON:** `http://localhost:8081/v3/api-docs`

Để kiểm thử các endpoint yêu cầu đăng nhập trên Swagger UI, lấy `accessToken` từ `POST /api/auth/login`, bấm **Authorize** và dán trực tiếp JWT token vào mục `bearerAuth`.

---

## Kiểm thử & CI/CD

### Unit Test & JaCoCo Coverage
```bash
./mvnw clean test
```
Báo cáo độ phủ mã nguồn được tạo tại `target/site/jacoco/index.html`.

### Kiểm thử tải với k6
Kịch bản kiểm thử tải nằm tại `k6/load-test.js` (20 VUs trong 5 phút, kiểm tra các API đọc chính với ngưỡng `http_req_failed < 1%` và `p(95) < 500ms`):
```bash
k6 run -e BASE_URL=http://localhost:8081 k6/load-test.js
```

### CI Pipeline
Workflow [`.github/workflows/ci.yml`](.github/workflows/ci.yml) tự động chạy trên mỗi lần push hoặc Pull Request vào các nhánh `main`, `master`, `develop`:
1. Thiết lập JDK 21 (Eclipse Temurin) và cache Maven dependencies.
2. Biên dịch và chạy toàn bộ bộ kiểm thử (`./mvnw clean test`).
3. Lưu trữ artifact báo cáo Surefire và JaCoCo Coverage.
