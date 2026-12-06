-- Nhóm 04. Tài khoản người dùng (MySQL 8+, schema demo do Hibernate tạo).
-- Mốc chạy cố định của bộ seed: 2026-12-03 (kỳ lịch sử 12 tháng từ 2025-12-04 đến 2026-12-03).
-- Tổng 812 tài khoản (dải ID 1850000000000008001..1850000000000008812):
--   - Nội bộ (12): 2 ADMIN, 3 MANAGER, 7 STAFF (tất cả ACTIVE).
--   - Khách hàng (800): 720 ACTIVE, 48 PENDING (chưa xác thực email), 32 INACTIVE (bị khóa).
-- Mật khẩu demo chung cho mọi tài khoản (đã băm BCrypt tương thích Spring Security BCryptPasswordEncoder): Demo@1234
--
-- Bảng tra nhanh tài khoản mẫu:
--   ID                  | Email                              | Role     | Status   | Mục đích kiểm thử
--   1850000000000008001 | admin@example.com                  | ADMIN    | ACTIVE   | Quản trị viên chính toàn hệ thống
--   1850000000000008002 | admin.backup@example.com           | ADMIN    | ACTIVE   | Quản trị viên dự phòng
--   1850000000000008003 | manager.ops@example.com            | MANAGER  | ACTIVE   | Quản lý vận hành đơn hàng và trả hàng
--   1850000000000008004 | manager.catalog@example.com        | MANAGER  | ACTIVE   | Quản lý danh mục, sản phẩm và mã giảm giá
--   1850000000000008005 | manager.warehouse@example.com      | MANAGER  | ACTIVE   | Quản lý tồn kho và đối soát báo cáo
--   1850000000000008006 | staff.01@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #01
--   1850000000000008007 | staff.02@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #02
--   1850000000000008008 | staff.03@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #03
--   1850000000000008009 | staff.04@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #04
--   1850000000000008010 | staff.05@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #05
--   1850000000000008011 | staff.06@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #06
--   1850000000000008012 | staff.07@example.com               | STAFF    | ACTIVE   | Nhân viên xử lý đơn và hỗ trợ khách hàng #07
--   1850000000000008013 | customer.main@example.com          | CUSTOMER | ACTIVE   | Khách quay lại nhiều đơn, nhiều địa chỉ, có đơn còn hạn trả & đánh giá
--   1850000000000008014 | customer.new@example.com           | CUSTOMER | ACTIVE   | Khách mới đăng ký, chưa mua hàng, chưa lưu địa chỉ, giỏ trống
--   1850000000000008015 | customer.oneorder@example.com      | CUSTOMER | ACTIVE   | Khách mua đúng một lần, có một địa chỉ mặc định
--   1850000000000008016 | customer.vip@example.com           | CUSTOMER | ACTIVE   | Khách quay lại nhiều đơn đa ngành hàng, nhiều sản phẩm yêu thích
--   1850000000000008017 | customer.cart.empty@example.com    | CUSTOMER | ACTIVE   | Khách có bản ghi giỏ hàng trống
--   1850000000000008018 | customer.cart.valid@example.com    | CUSTOMER | ACTIVE   | Giỏ hợp lệ nhiều món, có cùng mẫu nhưng khác SKU
--   1850000000000008019 | customer.cart.issue@example.com    | CUSTOMER | ACTIVE   | Giỏ cần cập nhật: chứa SKU hết hàng / ngừng bán / vượt tồn
--   1850000000000008020 | customer.coupon.below@example.com  | CUSTOMER | ACTIVE   | Giỏ thiếu đúng 1 đồng so với min_order_value của mã mẫu
--   1850000000000008021 | customer.coupon.exact@example.com  | CUSTOMER | ACTIVE   | Giỏ bằng đúng min_order_value của mã mẫu
--   1850000000000008022 | customer.coupon.above@example.com  | CUSTOMER | ACTIVE   | Giỏ cao hơn 1 đồng so với min_order_value của mã mẫu
--   1850000000000008023 | customer.coupon.race1@example.com  | CUSTOMER | ACTIVE   | Thử tranh chấp lượt cuối của mã còn 1 lượt (#1)
--   1850000000000008024 | customer.coupon.race2@example.com  | CUSTOMER | ACTIVE   | Thử tranh chấp lượt cuối của mã còn 1 lượt (#2)
--   1850000000000008025 | customer.return.eligible@example.com | CUSTOMER | ACTIVE   | Đơn vừa giao còn hạn trả 7 ngày, nhiều dòng, có dòng SL >= 3
--   1850000000000008026 | customer.return.expired@example.com | CUSTOMER | ACTIVE   | Đơn giao đã quá hạn trả 7 ngày để kiểm tra từ chối quá hạn
--   1850000000000008027 | customer.return.pending@example.com | CUSTOMER | ACTIVE   | Đơn có yêu cầu trả PENDING và dòng đã có yêu cầu để thử chặn trùng
--   1850000000000008028 | customer.review.test@example.com   | CUSTOMER | ACTIVE   | Thử đánh giá: dòng chưa đánh giá, đánh giá ẩn chặn trùng, đánh giá xóa mềm viết lại
--   1850000000000008029 | customer.cancel.test@example.com   | CUSTOMER | ACTIVE   | Thử hủy đơn PENDING/PROCESSING (COD & VNPAY) và đơn SHIPPED bị chặn hủy
--   1850000000000008030 | customer.reorder.test@example.com  | CUSTOMER | ACTIVE   | Thử mua lại đủ 3 ca: thêm hết, thêm một phần, hết hàng toàn bộ
--   1850000000000008031 | customer.laststock@example.com     | CUSTOMER | ACTIVE   | Thử mua chiếc cuối cùng của SKU tồn = 1
--   1850000000000008032 | customer.addr.history@example.com  | CUSTOMER | ACTIVE   | Người nhận khác chủ tài khoản & đơn cũ giữ địa chỉ lịch sử khác sổ hiện tại
--   1850000000000008733 | customer.pending@example.com       | CUSTOMER | PENDING  | Chưa xác thực email; thử đăng nhập bị chặn & gửi lại xác thực
--   1850000000000008734 | customer.pending.rereg@example.com | CUSTOMER | PENDING  | Thử đăng ký đè tài khoản đang PENDING
--   1850000000000008781 | customer.locked.hasorder@example.com | CUSTOMER | INACTIVE | Khách bị khóa sau khi đã có đơn hàng lịch sử
--   1850000000000008782 | customer.locked.noorder@example.com | CUSTOMER | INACTIVE | Khách bị khóa chưa phát sinh đơn, dùng thử mở khóa

SET NAMES utf8mb4;
SET @demo_password_hash = '$2a$10$lvpvThO4SkFnCqC3XZ1VJODl/NDlaVlUUTxmTUSdG.Ys/1Pb9bxzi';

START TRANSACTION;

-- Đợt 1: Tài khoản nội bộ (ADMIN, MANAGER, STAFF) (12 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008001, 'admin@example.com', 'ACTIVE', 'Nguyễn Minh Quân', '0911009137', 'ADMIN', '2025-01-01 00:00:00', '2025-01-01 00:00:00' UNION ALL
    SELECT 1850000000000008002, 'admin.backup@example.com', 'ACTIVE', 'Trần Thị Thu Hà', '0931018274', 'ADMIN', '2025-01-05 08:30:00', '2025-01-05 08:30:00' UNION ALL
    SELECT 1850000000000008003, 'manager.ops@example.com', 'ACTIVE', 'Lê Hoàng Nam', '0941027411', 'MANAGER', '2025-01-10 08:00:00', '2025-01-10 08:00:00' UNION ALL
    SELECT 1850000000000008004, 'manager.catalog@example.com', 'ACTIVE', 'Phạm Ngọc Lan', '0961036548', 'MANAGER', '2025-01-12 09:00:00', '2025-01-12 09:00:00' UNION ALL
    SELECT 1850000000000008005, 'manager.warehouse@example.com', 'ACTIVE', 'Vũ Đức Anh', '0971045685', 'MANAGER', '2025-01-15 08:45:00', '2025-01-15 08:45:00' UNION ALL
    SELECT 1850000000000008006, 'staff.01@example.com', 'ACTIVE', 'Đặng Thanh Tùng', '0981054822', 'STAFF', '2025-02-01 08:30:00', '2025-02-01 08:30:00' UNION ALL
    SELECT 1850000000000008007, 'staff.02@example.com', 'ACTIVE', 'Bùi Phương Linh', '0321063959', 'STAFF', '2025-02-05 08:30:00', '2025-02-05 08:30:00' UNION ALL
    SELECT 1850000000000008008, 'staff.03@example.com', 'ACTIVE', 'Hoàng Gia Bảo', '0331073096', 'STAFF', '2025-02-09 08:30:00', '2025-02-09 08:30:00' UNION ALL
    SELECT 1850000000000008009, 'staff.04@example.com', 'ACTIVE', 'Đỗ Khánh Vy', '0351082233', 'STAFF', '2025-02-13 08:30:00', '2025-02-13 08:30:00' UNION ALL
    SELECT 1850000000000008010, 'staff.05@example.com', 'ACTIVE', 'Phan Tuấn Kiệt', '0361091370', 'STAFF', '2025-02-17 08:30:00', '2025-02-17 08:30:00' UNION ALL
    SELECT 1850000000000008011, 'staff.06@example.com', 'ACTIVE', 'Ngô Thùy Trang', '0381100507', 'STAFF', '2025-02-21 08:30:00', '2025-02-21 08:30:00' UNION ALL
    SELECT 1850000000000008012, 'staff.07@example.com', 'ACTIVE', 'Huỳnh Quốc Đạt', '0391109644', 'STAFF', '2025-02-25 08:30:00', '2025-02-25 08:30:00'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 2: Khách hàng (1850000000000008013..1850000000000008112) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008013, 'customer.main@example.com', 'ACTIVE', 'Nguyễn Văn An', '0701118781', 'CUSTOMER', '2025-06-05 09:15:00', '2025-06-05 09:15:00' UNION ALL
    SELECT 1850000000000008014, 'customer.new@example.com', 'ACTIVE', 'Trần Bảo Ngọc', '0771127918', 'CUSTOMER', '2026-12-01 09:30:00', '2026-12-01 09:30:00' UNION ALL
    SELECT 1850000000000008015, 'customer.oneorder@example.com', 'ACTIVE', 'Lê Minh Khang', '0791137055', 'CUSTOMER', '2025-08-12 14:20:00', '2025-08-12 14:20:00' UNION ALL
    SELECT 1850000000000008016, 'customer.vip@example.com', 'ACTIVE', 'Phạm Hoàng Yến', '0811146192', 'CUSTOMER', '2025-06-18 10:00:00', '2025-06-18 10:00:00' UNION ALL
    SELECT 1850000000000008017, 'customer.cart.empty@example.com', 'ACTIVE', 'Võ Thanh Hải', '0821155329', 'CUSTOMER', '2025-07-02 11:10:00', '2025-07-02 11:10:00' UNION ALL
    SELECT 1850000000000008018, 'customer.cart.valid@example.com', 'ACTIVE', 'Đặng Quỳnh Chi', '0831164466', 'CUSTOMER', '2025-07-15 16:40:00', '2025-07-15 16:40:00' UNION ALL
    SELECT 1850000000000008019, 'customer.cart.issue@example.com', 'ACTIVE', 'Bùi Đức Thịnh', '0841173603', 'CUSTOMER', '2025-07-28 08:50:00', '2025-07-28 08:50:00' UNION ALL
    SELECT 1850000000000008020, 'customer.coupon.below@example.com', 'ACTIVE', 'Hoàng Thảo Vy', '0851182740', 'CUSTOMER', '2025-08-03 13:05:00', '2025-08-03 13:05:00' UNION ALL
    SELECT 1850000000000008021, 'customer.coupon.exact@example.com', 'ACTIVE', 'Đỗ Quang Huy', '0861191877', 'CUSTOMER', '2025-08-04 15:25:00', '2025-08-04 15:25:00' UNION ALL
    SELECT 1850000000000008022, 'customer.coupon.above@example.com', 'ACTIVE', 'Phan Mỹ Duyên', '0881201014', 'CUSTOMER', '2025-08-05 17:45:00', '2025-08-05 17:45:00' UNION ALL
    SELECT 1850000000000008023, 'customer.coupon.race1@example.com', 'ACTIVE', 'Ngô Văn Tài', '0891210151', 'CUSTOMER', '2025-09-01 09:00:00', '2025-09-01 09:00:00' UNION ALL
    SELECT 1850000000000008024, 'customer.coupon.race2@example.com', 'ACTIVE', 'Dương Minh Thư', '0901219288', 'CUSTOMER', '2025-09-01 09:05:00', '2025-09-01 09:05:00' UNION ALL
    SELECT 1850000000000008025, 'customer.return.eligible@example.com', 'ACTIVE', 'Lý Gia Hân', '0911228425', 'CUSTOMER', '2025-09-10 10:30:00', '2025-09-10 10:30:00' UNION ALL
    SELECT 1850000000000008026, 'customer.return.expired@example.com', 'ACTIVE', 'Đinh Tuấn Vũ', '0931237562', 'CUSTOMER', '2025-09-18 11:20:00', '2025-09-18 11:20:00' UNION ALL
    SELECT 1850000000000008027, 'customer.return.pending@example.com', 'ACTIVE', 'Trịnh Ngọc Ánh', '0941246699', 'CUSTOMER', '2025-09-25 14:00:00', '2025-09-25 14:00:00' UNION ALL
    SELECT 1850000000000008028, 'customer.review.test@example.com', 'ACTIVE', 'Mai Trung Kiên', '0961255836', 'CUSTOMER', '2025-10-02 18:15:00', '2025-10-02 18:15:00' UNION ALL
    SELECT 1850000000000008029, 'customer.cancel.test@example.com', 'ACTIVE', 'Tô Phương Thảo', '0971264973', 'CUSTOMER', '2025-10-12 08:40:00', '2025-10-12 08:40:00' UNION ALL
    SELECT 1850000000000008030, 'customer.reorder.test@example.com', 'ACTIVE', 'Hồ Nhật Minh', '0981274110', 'CUSTOMER', '2025-10-20 12:10:00', '2025-10-20 12:10:00' UNION ALL
    SELECT 1850000000000008031, 'customer.laststock@example.com', 'ACTIVE', 'Nguyễn Thị Kim Oanh', '0321283247', 'CUSTOMER', '2025-11-02 15:50:00', '2025-11-02 15:50:00' UNION ALL
    SELECT 1850000000000008032, 'customer.addr.history@example.com', 'ACTIVE', 'Trần Hữu Phước', '0331292384', 'CUSTOMER', '2025-11-10 19:00:00', '2025-11-10 19:00:00' UNION ALL
    SELECT 1850000000000008033, 'khach.0021@example.com', 'ACTIVE', 'Đặng Hồng My', '0351301521', 'CUSTOMER', '2025-01-10 07:00:00', '2025-01-10 07:00:00' UNION ALL
    SELECT 1850000000000008034, 'khach.0022@example.com', 'ACTIVE', 'Phạm Anh Hiếu', '0361310658', 'CUSTOMER', '2025-01-12 11:28:39', '2025-01-12 11:28:39' UNION ALL
    SELECT 1850000000000008035, 'khach.0023@example.com', 'ACTIVE', 'Bùi Thùy Nhi', '0381319795', 'CUSTOMER', '2025-01-12 09:57:03', '2025-01-12 09:57:03' UNION ALL
    SELECT 1850000000000008036, 'khach.0024@example.com', 'ACTIVE', 'Đặng Quang Đạt', '0391328932', 'CUSTOMER', '2025-01-12 11:08:47', '2025-01-12 11:08:47' UNION ALL
    SELECT 1850000000000008037, 'khach.0025@example.com', 'ACTIVE', 'Mai Bảo Anh', '0701338069', 'CUSTOMER', '2025-01-15 22:55:52', '2025-01-15 22:55:52' UNION ALL
    SELECT 1850000000000008038, 'khach.0026@example.com', 'ACTIVE', 'Đặng Quốc Thắng', '0771347206', 'CUSTOMER', '2025-01-14 07:07:34', '2025-01-14 07:07:34' UNION ALL
    SELECT 1850000000000008039, 'khach.0027@example.com', 'ACTIVE', 'Hoàng Mỹ Diệp', '0791356343', 'CUSTOMER', '2025-01-14 04:02:19', '2025-01-14 04:02:19' UNION ALL
    SELECT 1850000000000008040, 'khach.0028@example.com', 'ACTIVE', 'Lý Đức Bảo', '0811365480', 'CUSTOMER', '2025-01-18 06:18:31', '2025-01-18 06:18:31' UNION ALL
    SELECT 1850000000000008041, 'khach.0029@example.com', 'ACTIVE', 'Đỗ Gia Tâm', '0821374617', 'CUSTOMER', '2025-01-14 08:18:05', '2025-01-14 08:18:05' UNION ALL
    SELECT 1850000000000008042, 'khach.0030@example.com', 'ACTIVE', 'Đặng Gia Nam', '0831383754', 'CUSTOMER', '2025-01-19 13:19:54', '2025-01-19 13:19:54' UNION ALL
    SELECT 1850000000000008043, 'khach.0031@example.com', 'ACTIVE', 'Mai Minh Hiền', '0841392891', 'CUSTOMER', '2025-01-19 12:42:40', '2025-01-19 12:42:40' UNION ALL
    SELECT 1850000000000008044, 'khach.0032@example.com', 'ACTIVE', 'Nguyễn Tuấn Khang', '0851402028', 'CUSTOMER', '2025-01-19 06:30:49', '2025-01-19 06:30:49' UNION ALL
    SELECT 1850000000000008045, 'khach.0033@example.com', 'ACTIVE', 'Võ Minh Nhung', '0861411165', 'CUSTOMER', '2025-01-21 15:59:24', '2025-01-21 15:59:24' UNION ALL
    SELECT 1850000000000008046, 'khach.0034@example.com', 'ACTIVE', 'Bùi Quốc Hiếu', '0881420302', 'CUSTOMER', '2025-01-23 00:51:32', '2025-01-23 00:51:32' UNION ALL
    SELECT 1850000000000008047, 'khach.0035@example.com', 'ACTIVE', 'Đỗ Thị Ngân', '0891429439', 'CUSTOMER', '2025-01-20 19:57:17', '2025-01-20 19:57:17' UNION ALL
    SELECT 1850000000000008048, 'khach.0036@example.com', 'ACTIVE', 'Trần Hữu Dũng', '0901438576', 'CUSTOMER', '2025-01-19 14:20:10', '2025-01-19 14:20:10' UNION ALL
    SELECT 1850000000000008049, 'khach.0037@example.com', 'ACTIVE', 'Đặng Minh Thủy', '0911447713', 'CUSTOMER', '2025-01-23 02:19:06', '2025-01-23 02:19:06' UNION ALL
    SELECT 1850000000000008050, 'khach.0038@example.com', 'ACTIVE', 'Ngô Anh Nam', '0931456850', 'CUSTOMER', '2025-01-24 16:44:34', '2025-01-24 16:44:34' UNION ALL
    SELECT 1850000000000008051, 'khach.0039@example.com', 'ACTIVE', 'Vũ Ngọc Thu', '0941465987', 'CUSTOMER', '2025-01-22 16:51:46', '2025-01-22 16:51:46' UNION ALL
    SELECT 1850000000000008052, 'khach.0040@example.com', 'ACTIVE', 'Lý Thanh Kiên', '0961475124', 'CUSTOMER', '2025-01-27 17:11:36', '2025-01-27 17:11:36' UNION ALL
    SELECT 1850000000000008053, 'khach.0041@example.com', 'ACTIVE', 'Phạm Thùy Ngọc', '0971484261', 'CUSTOMER', '2025-01-26 11:08:16', '2025-01-26 11:08:16' UNION ALL
    SELECT 1850000000000008054, 'khach.0042@example.com', 'ACTIVE', 'Lê Hoàng Lâm', '0981493398', 'CUSTOMER', '2025-01-30 12:51:57', '2025-01-30 12:51:57' UNION ALL
    SELECT 1850000000000008055, 'khach.0043@example.com', 'ACTIVE', 'Ngô Hồng Dung', '0321502535', 'CUSTOMER', '2025-01-28 21:06:08', '2025-01-28 21:06:08' UNION ALL
    SELECT 1850000000000008056, 'khach.0044@example.com', 'ACTIVE', 'Trần Thanh Tuấn', '0331511672', 'CUSTOMER', '2025-01-30 03:16:47', '2025-01-30 03:16:47' UNION ALL
    SELECT 1850000000000008057, 'khach.0045@example.com', 'ACTIVE', 'Trịnh Thu Giang', '0351520809', 'CUSTOMER', '2025-01-31 08:14:50', '2025-01-31 08:14:50' UNION ALL
    SELECT 1850000000000008058, 'khach.0046@example.com', 'ACTIVE', 'Huỳnh Gia Khánh', '0361529946', 'CUSTOMER', '2025-02-01 18:23:36', '2025-02-01 18:23:36' UNION ALL
    SELECT 1850000000000008059, 'khach.0047@example.com', 'ACTIVE', 'Trần Mỹ Quỳnh', '0381539083', 'CUSTOMER', '2025-02-03 08:18:25', '2025-02-03 08:18:25' UNION ALL
    SELECT 1850000000000008060, 'khach.0048@example.com', 'ACTIVE', 'Trịnh Đức Lâm', '0391548220', 'CUSTOMER', '2025-01-31 07:50:29', '2025-01-31 07:50:29' UNION ALL
    SELECT 1850000000000008061, 'khach.0049@example.com', 'ACTIVE', 'Phan Thu Vân', '0701557357', 'CUSTOMER', '2025-02-01 04:04:35', '2025-02-01 04:04:35' UNION ALL
    SELECT 1850000000000008062, 'khach.0050@example.com', 'ACTIVE', 'Phạm Gia Thịnh', '0771566494', 'CUSTOMER', '2025-01-30 20:40:32', '2025-01-30 20:40:32' UNION ALL
    SELECT 1850000000000008063, 'khach.0051@example.com', 'ACTIVE', 'Đặng Thu Quỳnh', '0791575631', 'CUSTOMER', '2025-02-01 06:51:52', '2025-02-01 06:51:52' UNION ALL
    SELECT 1850000000000008064, 'khach.0052@example.com', 'ACTIVE', 'Trần Văn Anh', '0811584768', 'CUSTOMER', '2025-02-05 06:47:54', '2025-02-05 06:47:54' UNION ALL
    SELECT 1850000000000008065, 'khach.0053@example.com', 'ACTIVE', 'Trần Ngọc Hà', '0821593905', 'CUSTOMER', '2025-02-08 00:40:07', '2025-02-08 00:40:07' UNION ALL
    SELECT 1850000000000008066, 'khach.0054@example.com', 'ACTIVE', 'Phạm Bảo Khoa', '0831603042', 'CUSTOMER', '2025-02-04 06:46:25', '2025-02-04 06:46:25' UNION ALL
    SELECT 1850000000000008067, 'khach.0055@example.com', 'ACTIVE', 'Phạm Thị Vy', '0841612179', 'CUSTOMER', '2025-02-04 22:15:50', '2025-02-04 22:15:50' UNION ALL
    SELECT 1850000000000008068, 'khach.0056@example.com', 'ACTIVE', 'Đinh Hữu Bảo', '0851621316', 'CUSTOMER', '2025-02-05 14:18:50', '2025-02-05 14:18:50' UNION ALL
    SELECT 1850000000000008069, 'khach.0057@example.com', 'ACTIVE', 'Trần Gia Chi', '0861630453', 'CUSTOMER', '2025-02-08 17:26:04', '2025-02-08 17:26:04' UNION ALL
    SELECT 1850000000000008070, 'khach.0058@example.com', 'ACTIVE', 'Huỳnh Quốc Thắng', '0881639590', 'CUSTOMER', '2025-02-08 11:22:42', '2025-02-08 11:22:42' UNION ALL
    SELECT 1850000000000008071, 'khach.0059@example.com', 'ACTIVE', 'Lý Hồng Hân', '0891648727', 'CUSTOMER', '2025-02-11 04:00:36', '2025-02-11 04:00:36' UNION ALL
    SELECT 1850000000000008072, 'khach.0060@example.com', 'ACTIVE', 'Bùi Bảo Khánh', '0901657864', 'CUSTOMER', '2025-02-13 18:55:15', '2025-02-13 18:55:15' UNION ALL
    SELECT 1850000000000008073, 'khach.0061@example.com', 'ACTIVE', 'Đinh Ngọc Thủy', '0911667001', 'CUSTOMER', '2025-02-08 23:07:15', '2025-02-08 23:07:15' UNION ALL
    SELECT 1850000000000008074, 'khach.0062@example.com', 'ACTIVE', 'Bùi Hoàng Tùng', '0931676138', 'CUSTOMER', '2025-02-15 06:49:52', '2025-02-15 06:49:52' UNION ALL
    SELECT 1850000000000008075, 'khach.0063@example.com', 'ACTIVE', 'Đinh Thị Nhi', '0941685275', 'CUSTOMER', '2025-02-13 08:42:10', '2025-02-13 08:42:10' UNION ALL
    SELECT 1850000000000008076, 'khach.0064@example.com', 'ACTIVE', 'Phạm Quang Trung', '0961694412', 'CUSTOMER', '2025-02-16 21:44:44', '2025-02-16 21:44:44' UNION ALL
    SELECT 1850000000000008077, 'khach.0065@example.com', 'ACTIVE', 'Trần Phương Tâm', '0971703549', 'CUSTOMER', '2025-02-16 15:51:06', '2025-02-16 15:51:06' UNION ALL
    SELECT 1850000000000008078, 'khach.0066@example.com', 'ACTIVE', 'Ngô Bảo Việt', '0981712686', 'CUSTOMER', '2025-02-13 17:29:26', '2025-02-13 17:29:26' UNION ALL
    SELECT 1850000000000008079, 'khach.0067@example.com', 'ACTIVE', 'Bùi Khánh Quỳnh', '0321721823', 'CUSTOMER', '2025-02-17 15:06:39', '2025-02-17 15:06:39' UNION ALL
    SELECT 1850000000000008080, 'khach.0068@example.com', 'ACTIVE', 'Vũ Anh Hiếu', '0331730960', 'CUSTOMER', '2025-02-19 10:21:31', '2025-02-19 10:21:31' UNION ALL
    SELECT 1850000000000008081, 'khach.0069@example.com', 'ACTIVE', 'Trịnh Phương Quỳnh', '0351740097', 'CUSTOMER', '2025-02-20 09:49:07', '2025-02-20 09:49:07' UNION ALL
    SELECT 1850000000000008082, 'khach.0070@example.com', 'ACTIVE', 'Đỗ Quốc Bảo', '0361749234', 'CUSTOMER', '2025-02-18 03:02:24', '2025-02-18 03:02:24' UNION ALL
    SELECT 1850000000000008083, 'khach.0071@example.com', 'ACTIVE', 'Trịnh Ngọc Hà', '0381758371', 'CUSTOMER', '2025-02-19 01:08:41', '2025-02-19 01:08:41' UNION ALL
    SELECT 1850000000000008084, 'khach.0072@example.com', 'ACTIVE', 'Mai Văn Toàn', '0391767508', 'CUSTOMER', '2025-02-22 20:01:47', '2025-02-22 20:01:47' UNION ALL
    SELECT 1850000000000008085, 'khach.0073@example.com', 'ACTIVE', 'Huỳnh Bảo Trinh', '0701776645', 'CUSTOMER', '2025-02-25 00:45:29', '2025-02-25 00:45:29' UNION ALL
    SELECT 1850000000000008086, 'khach.0074@example.com', 'ACTIVE', 'Hoàng Quang Nhật', '0771785782', 'CUSTOMER', '2025-02-25 16:26:17', '2025-02-25 16:26:17' UNION ALL
    SELECT 1850000000000008087, 'khach.0075@example.com', 'ACTIVE', 'Dương Thu Ly', '0791794919', 'CUSTOMER', '2025-02-22 02:00:53', '2025-02-22 02:00:53' UNION ALL
    SELECT 1850000000000008088, 'khach.0076@example.com', 'ACTIVE', 'Huỳnh Minh Nhật', '0811804056', 'CUSTOMER', '2025-02-24 17:18:26', '2025-02-24 17:18:26' UNION ALL
    SELECT 1850000000000008089, 'khach.0077@example.com', 'ACTIVE', 'Hoàng Thanh Oanh', '0821813193', 'CUSTOMER', '2025-02-26 16:59:54', '2025-02-26 16:59:54' UNION ALL
    SELECT 1850000000000008090, 'khach.0078@example.com', 'ACTIVE', 'Trịnh Đức Hiếu', '0831822330', 'CUSTOMER', '2025-02-28 21:27:35', '2025-02-28 21:27:35' UNION ALL
    SELECT 1850000000000008091, 'khach.0079@example.com', 'ACTIVE', 'Hồ Hồng Mai', '0841831467', 'CUSTOMER', '2025-02-25 22:45:48', '2025-02-25 22:45:48' UNION ALL
    SELECT 1850000000000008092, 'khach.0080@example.com', 'ACTIVE', 'Hồ Tuấn Nghĩa', '0851840604', 'CUSTOMER', '2025-02-26 15:48:09', '2025-02-26 15:48:09' UNION ALL
    SELECT 1850000000000008093, 'khach.0081@example.com', 'ACTIVE', 'Bùi Bảo Ngân', '0861849741', 'CUSTOMER', '2025-03-02 20:51:08', '2025-03-02 20:51:08' UNION ALL
    SELECT 1850000000000008094, 'khach.0082@example.com', 'ACTIVE', 'Đỗ Hữu Bảo', '0881858878', 'CUSTOMER', '2025-03-01 12:26:11', '2025-03-01 12:26:11' UNION ALL
    SELECT 1850000000000008095, 'khach.0083@example.com', 'ACTIVE', 'Trịnh Thu Chi', '0891868015', 'CUSTOMER', '2025-03-01 21:31:28', '2025-03-01 21:31:28' UNION ALL
    SELECT 1850000000000008096, 'khach.0084@example.com', 'ACTIVE', 'Tô Tuấn Toàn', '0901877152', 'CUSTOMER', '2025-02-27 22:00:49', '2025-02-27 22:00:49' UNION ALL
    SELECT 1850000000000008097, 'khach.0085@example.com', 'ACTIVE', 'Phạm Thùy Lan', '0911886289', 'CUSTOMER', '2025-03-03 00:45:59', '2025-03-03 00:45:59' UNION ALL
    SELECT 1850000000000008098, 'khach.0086@example.com', 'ACTIVE', 'Mai Hữu Đạt', '0931895426', 'CUSTOMER', '2025-03-05 09:51:44', '2025-03-05 09:51:44' UNION ALL
    SELECT 1850000000000008099, 'khach.0087@example.com', 'ACTIVE', 'Đinh Mỹ Vân', '0941904563', 'CUSTOMER', '2025-03-02 07:38:16', '2025-03-02 07:38:16' UNION ALL
    SELECT 1850000000000008100, 'khach.0088@example.com', 'ACTIVE', 'Đặng Tuấn Toàn', '0961913700', 'CUSTOMER', '2025-03-06 09:11:15', '2025-03-06 09:11:15' UNION ALL
    SELECT 1850000000000008101, 'khach.0089@example.com', 'ACTIVE', 'Lý Thị Linh', '0971922837', 'CUSTOMER', '2025-03-05 04:01:53', '2025-03-05 04:01:53' UNION ALL
    SELECT 1850000000000008102, 'khach.0090@example.com', 'ACTIVE', 'Vũ Tuấn Anh', '0981931974', 'CUSTOMER', '2025-03-08 09:12:39', '2025-03-08 09:12:39' UNION ALL
    SELECT 1850000000000008103, 'khach.0091@example.com', 'ACTIVE', 'Đinh Thị Nhung', '0321941111', 'CUSTOMER', '2025-03-11 13:16:30', '2025-03-11 13:16:30' UNION ALL
    SELECT 1850000000000008104, 'khach.0092@example.com', 'ACTIVE', 'Ngô Hữu Quân', '0331950248', 'CUSTOMER', '2025-03-12 05:54:35', '2025-03-12 05:54:35' UNION ALL
    SELECT 1850000000000008105, 'khach.0093@example.com', 'ACTIVE', 'Đỗ Minh An', '0351959385', 'CUSTOMER', '2025-03-08 11:07:11', '2025-03-08 11:07:11' UNION ALL
    SELECT 1850000000000008106, 'khach.0094@example.com', 'ACTIVE', 'Ngô Tuấn Phúc', '0361968522', 'CUSTOMER', '2025-03-08 06:38:47', '2025-03-08 06:38:47' UNION ALL
    SELECT 1850000000000008107, 'khach.0095@example.com', 'ACTIVE', 'Nguyễn Thị Lan', '0381977659', 'CUSTOMER', '2025-03-10 04:18:45', '2025-03-10 04:18:45' UNION ALL
    SELECT 1850000000000008108, 'khach.0096@example.com', 'ACTIVE', 'Vũ Anh Nhật', '0391986796', 'CUSTOMER', '2025-03-15 23:36:05', '2025-03-15 23:36:05' UNION ALL
    SELECT 1850000000000008109, 'khach.0097@example.com', 'ACTIVE', 'Phạm Thùy Thu', '0701995933', 'CUSTOMER', '2025-03-12 11:41:31', '2025-03-12 11:41:31' UNION ALL
    SELECT 1850000000000008110, 'khach.0098@example.com', 'ACTIVE', 'Tô Hữu Anh', '0772005070', 'CUSTOMER', '2025-03-16 02:02:51', '2025-03-16 02:02:51' UNION ALL
    SELECT 1850000000000008111, 'khach.0099@example.com', 'ACTIVE', 'Hoàng Minh Bình', '0792014207', 'CUSTOMER', '2025-03-14 05:28:23', '2025-03-14 05:28:23' UNION ALL
    SELECT 1850000000000008112, 'khach.0100@example.com', 'ACTIVE', 'Võ Tuấn Vinh', '0812023344', 'CUSTOMER', '2025-03-17 09:31:35', '2025-03-17 09:31:35'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 3: Khách hàng (1850000000000008113..1850000000000008212) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008113, 'khach.0101@example.com', 'ACTIVE', 'Hồ Thùy Trinh', '0822032481', 'CUSTOMER', '2025-03-16 01:09:42', '2025-03-16 01:09:42' UNION ALL
    SELECT 1850000000000008114, 'khach.0102@example.com', 'ACTIVE', 'Bùi Đức Tuấn', '0832041618', 'CUSTOMER', '2025-03-17 01:54:48', '2025-03-17 01:54:48' UNION ALL
    SELECT 1850000000000008115, 'khach.0103@example.com', 'ACTIVE', 'Trịnh Khánh Lan', '0842050755', 'CUSTOMER', '2025-03-15 14:17:46', '2025-03-15 14:17:46' UNION ALL
    SELECT 1850000000000008116, 'khach.0104@example.com', 'ACTIVE', 'Lê Tuấn Huy', '0852059892', 'CUSTOMER', '2025-03-18 16:21:48', '2025-03-18 16:21:48' UNION ALL
    SELECT 1850000000000008117, 'khach.0105@example.com', 'ACTIVE', 'Tô Thùy An', '0862069029', 'CUSTOMER', '2025-03-19 10:21:33', '2025-03-19 10:21:33' UNION ALL
    SELECT 1850000000000008118, 'khach.0106@example.com', 'ACTIVE', 'Ngô Quang Thành', '0882078166', 'CUSTOMER', '2025-03-22 10:57:17', '2025-03-22 10:57:17' UNION ALL
    SELECT 1850000000000008119, 'khach.0107@example.com', 'ACTIVE', 'Ngô Thanh Hiền', '0892087303', 'CUSTOMER', '2025-03-19 10:34:23', '2025-03-19 10:34:23' UNION ALL
    SELECT 1850000000000008120, 'khach.0108@example.com', 'ACTIVE', 'Bùi Quốc Toàn', '0902096440', 'CUSTOMER', '2025-03-25 23:44:32', '2025-03-25 23:44:32' UNION ALL
    SELECT 1850000000000008121, 'khach.0109@example.com', 'ACTIVE', 'Phan Mỹ Nhung', '0912105577', 'CUSTOMER', '2025-03-25 13:10:52', '2025-03-25 13:10:52' UNION ALL
    SELECT 1850000000000008122, 'khach.0110@example.com', 'ACTIVE', 'Võ Đức Nhật', '0932114714', 'CUSTOMER', '2025-03-23 05:14:44', '2025-03-23 05:14:44' UNION ALL
    SELECT 1850000000000008123, 'khach.0111@example.com', 'ACTIVE', 'Phan Thùy Oanh', '0942123851', 'CUSTOMER', '2025-03-24 12:55:32', '2025-03-24 12:55:32' UNION ALL
    SELECT 1850000000000008124, 'khach.0112@example.com', 'ACTIVE', 'Phan Anh Huy', '0962132988', 'CUSTOMER', '2025-03-23 09:34:32', '2025-03-23 09:34:32' UNION ALL
    SELECT 1850000000000008125, 'khach.0113@example.com', 'ACTIVE', 'Huỳnh Phương Quỳnh', '0972142125', 'CUSTOMER', '2025-03-30 00:46:18', '2025-03-30 00:46:18' UNION ALL
    SELECT 1850000000000008126, 'khach.0114@example.com', 'ACTIVE', 'Phạm Quốc Nghĩa', '0982151262', 'CUSTOMER', '2025-03-28 17:21:08', '2025-03-28 17:21:08' UNION ALL
    SELECT 1850000000000008127, 'khach.0115@example.com', 'ACTIVE', 'Phan Thanh An', '0322160399', 'CUSTOMER', '2025-03-27 12:03:13', '2025-03-27 12:03:13' UNION ALL
    SELECT 1850000000000008128, 'khach.0116@example.com', 'ACTIVE', 'Bùi Văn Lâm', '0332169536', 'CUSTOMER', '2025-03-27 14:10:49', '2025-03-27 14:10:49' UNION ALL
    SELECT 1850000000000008129, 'khach.0117@example.com', 'ACTIVE', 'Vũ Gia Mai', '0352178673', 'CUSTOMER', '2025-03-28 17:08:13', '2025-03-28 17:08:13' UNION ALL
    SELECT 1850000000000008130, 'khach.0118@example.com', 'ACTIVE', 'Tô Hoàng Khánh', '0362187810', 'CUSTOMER', '2025-03-30 23:17:58', '2025-03-30 23:17:58' UNION ALL
    SELECT 1850000000000008131, 'khach.0119@example.com', 'ACTIVE', 'Trần Thùy Thủy', '0382196947', 'CUSTOMER', '2025-04-02 09:55:33', '2025-04-02 09:55:33' UNION ALL
    SELECT 1850000000000008132, 'khach.0120@example.com', 'ACTIVE', 'Đinh Văn Toàn', '0392206084', 'CUSTOMER', '2025-04-01 16:58:20', '2025-04-01 16:58:20' UNION ALL
    SELECT 1850000000000008133, 'khach.0121@example.com', 'ACTIVE', 'Phạm Thanh Tuyết', '0702215221', 'CUSTOMER', '2025-04-04 14:14:54', '2025-04-04 14:14:54' UNION ALL
    SELECT 1850000000000008134, 'khach.0122@example.com', 'ACTIVE', 'Ngô Hoàng Tuấn', '0772224358', 'CUSTOMER', '2025-04-03 20:43:11', '2025-04-03 20:43:11' UNION ALL
    SELECT 1850000000000008135, 'khach.0123@example.com', 'ACTIVE', 'Tô Bảo Thủy', '0792233495', 'CUSTOMER', '2025-04-05 22:47:01', '2025-04-05 22:47:01' UNION ALL
    SELECT 1850000000000008136, 'khach.0124@example.com', 'ACTIVE', 'Đặng Bảo Khoa', '0812242632', 'CUSTOMER', '2025-04-05 09:20:05', '2025-04-05 09:20:05' UNION ALL
    SELECT 1850000000000008137, 'khach.0125@example.com', 'ACTIVE', 'Phạm Bảo Hạnh', '0822251769', 'CUSTOMER', '2025-04-06 19:16:56', '2025-04-06 19:16:56' UNION ALL
    SELECT 1850000000000008138, 'khach.0126@example.com', 'ACTIVE', 'Ngô Bảo Minh', '0832260906', 'CUSTOMER', '2025-04-06 10:22:58', '2025-04-06 10:22:58' UNION ALL
    SELECT 1850000000000008139, 'khach.0127@example.com', 'ACTIVE', 'Nguyễn Khánh Oanh', '0842270043', 'CUSTOMER', '2025-04-08 03:43:29', '2025-04-08 03:43:29' UNION ALL
    SELECT 1850000000000008140, 'khach.0128@example.com', 'ACTIVE', 'Phan Gia Thành', '0852279180', 'CUSTOMER', '2025-04-05 17:19:43', '2025-04-05 17:19:43' UNION ALL
    SELECT 1850000000000008141, 'khach.0129@example.com', 'ACTIVE', 'Hồ Khánh Vy', '0862288317', 'CUSTOMER', '2025-04-09 09:38:57', '2025-04-09 09:38:57' UNION ALL
    SELECT 1850000000000008142, 'khach.0130@example.com', 'ACTIVE', 'Bùi Gia Nghĩa', '0882297454', 'CUSTOMER', '2025-04-08 19:29:15', '2025-04-08 19:29:15' UNION ALL
    SELECT 1850000000000008143, 'khach.0131@example.com', 'ACTIVE', 'Lý Thu Diệp', '0892306591', 'CUSTOMER', '2025-04-12 21:23:20', '2025-04-12 21:23:20' UNION ALL
    SELECT 1850000000000008144, 'khach.0132@example.com', 'ACTIVE', 'Nguyễn Văn Trung', '0902315728', 'CUSTOMER', '2025-04-11 06:03:41', '2025-04-11 06:03:41' UNION ALL
    SELECT 1850000000000008145, 'khach.0133@example.com', 'ACTIVE', 'Đỗ Phương Hiền', '0912324865', 'CUSTOMER', '2025-04-13 20:07:03', '2025-04-13 20:07:03' UNION ALL
    SELECT 1850000000000008146, 'khach.0134@example.com', 'ACTIVE', 'Đỗ Hoàng Quân', '0932334002', 'CUSTOMER', '2025-04-15 15:10:56', '2025-04-15 15:10:56' UNION ALL
    SELECT 1850000000000008147, 'khach.0135@example.com', 'ACTIVE', 'Bùi Khánh Trinh', '0942343139', 'CUSTOMER', '2025-04-14 02:07:00', '2025-04-14 02:07:00' UNION ALL
    SELECT 1850000000000008148, 'khach.0136@example.com', 'ACTIVE', 'Đặng Anh Tuấn', '0962352276', 'CUSTOMER', '2025-04-14 04:45:04', '2025-04-14 04:45:04' UNION ALL
    SELECT 1850000000000008149, 'khach.0137@example.com', 'ACTIVE', 'Nguyễn Gia Nhi', '0972361413', 'CUSTOMER', '2025-04-14 08:40:17', '2025-04-14 08:40:17' UNION ALL
    SELECT 1850000000000008150, 'khach.0138@example.com', 'ACTIVE', 'Ngô Minh Kiên', '0982370550', 'CUSTOMER', '2025-04-14 05:00:01', '2025-04-14 05:00:01' UNION ALL
    SELECT 1850000000000008151, 'khach.0139@example.com', 'ACTIVE', 'Phan Bảo Ngân', '0322379687', 'CUSTOMER', '2025-04-19 14:04:49', '2025-04-19 14:04:49' UNION ALL
    SELECT 1850000000000008152, 'khach.0140@example.com', 'ACTIVE', 'Dương Văn Nam', '0332388824', 'CUSTOMER', '2025-04-20 02:49:21', '2025-04-20 02:49:21' UNION ALL
    SELECT 1850000000000008153, 'khach.0141@example.com', 'ACTIVE', 'Phan Ngọc Uyên', '0352397961', 'CUSTOMER', '2025-04-21 00:23:37', '2025-04-21 00:23:37' UNION ALL
    SELECT 1850000000000008154, 'khach.0142@example.com', 'ACTIVE', 'Nguyễn Bảo Hiếu', '0362407098', 'CUSTOMER', '2025-04-22 18:01:11', '2025-04-22 18:01:11' UNION ALL
    SELECT 1850000000000008155, 'khach.0143@example.com', 'ACTIVE', 'Hoàng Thị Tâm', '0382416235', 'CUSTOMER', '2025-04-23 16:09:55', '2025-04-23 16:09:55' UNION ALL
    SELECT 1850000000000008156, 'khach.0144@example.com', 'ACTIVE', 'Trần Minh Kiên', '0392425372', 'CUSTOMER', '2025-04-21 22:15:01', '2025-04-21 22:15:01' UNION ALL
    SELECT 1850000000000008157, 'khach.0145@example.com', 'ACTIVE', 'Hồ Ngọc Nhung', '0702434509', 'CUSTOMER', '2025-04-20 22:21:07', '2025-04-20 22:21:07' UNION ALL
    SELECT 1850000000000008158, 'khach.0146@example.com', 'ACTIVE', 'Dương Thanh Khánh', '0772443646', 'CUSTOMER', '2025-04-21 19:53:06', '2025-04-21 19:53:06' UNION ALL
    SELECT 1850000000000008159, 'khach.0147@example.com', 'ACTIVE', 'Tô Thanh Ly', '0792452783', 'CUSTOMER', '2025-04-25 06:25:14', '2025-04-25 06:25:14' UNION ALL
    SELECT 1850000000000008160, 'khach.0148@example.com', 'ACTIVE', 'Dương Anh Lâm', '0812461920', 'CUSTOMER', '2025-04-22 03:42:14', '2025-04-22 03:42:14' UNION ALL
    SELECT 1850000000000008161, 'khach.0149@example.com', 'ACTIVE', 'Trần Hồng An', '0822471057', 'CUSTOMER', '2025-04-23 18:28:55', '2025-04-23 18:28:55' UNION ALL
    SELECT 1850000000000008162, 'khach.0150@example.com', 'ACTIVE', 'Trịnh Anh Hiếu', '0832480194', 'CUSTOMER', '2025-04-26 23:33:09', '2025-04-26 23:33:09' UNION ALL
    SELECT 1850000000000008163, 'khach.0151@example.com', 'ACTIVE', 'Dương Khánh Vân', '0842489331', 'CUSTOMER', '2025-04-24 03:51:05', '2025-04-24 03:51:05' UNION ALL
    SELECT 1850000000000008164, 'khach.0152@example.com', 'ACTIVE', 'Lê Gia Cường', '0852498468', 'CUSTOMER', '2025-04-27 23:07:43', '2025-04-27 23:07:43' UNION ALL
    SELECT 1850000000000008165, 'khach.0153@example.com', 'ACTIVE', 'Ngô Thị Ly', '0862507605', 'CUSTOMER', '2025-04-29 18:19:44', '2025-04-29 18:19:44' UNION ALL
    SELECT 1850000000000008166, 'khach.0154@example.com', 'ACTIVE', 'Võ Gia Quân', '0882516742', 'CUSTOMER', '2025-04-27 17:54:25', '2025-04-27 17:54:25' UNION ALL
    SELECT 1850000000000008167, 'khach.0155@example.com', 'ACTIVE', 'Ngô Phương Linh', '0892525879', 'CUSTOMER', '2025-04-27 11:17:15', '2025-04-27 11:17:15' UNION ALL
    SELECT 1850000000000008168, 'khach.0156@example.com', 'ACTIVE', 'Lê Quốc Dũng', '0902535016', 'CUSTOMER', '2025-04-28 07:37:23', '2025-04-28 07:37:23' UNION ALL
    SELECT 1850000000000008169, 'khach.0157@example.com', 'ACTIVE', 'Mai Hồng Hoa', '0912544153', 'CUSTOMER', '2025-04-29 08:11:20', '2025-04-29 08:11:20' UNION ALL
    SELECT 1850000000000008170, 'khach.0158@example.com', 'ACTIVE', 'Huỳnh Văn Tùng', '0932553290', 'CUSTOMER', '2025-05-05 20:23:27', '2025-05-05 20:23:27' UNION ALL
    SELECT 1850000000000008171, 'khach.0159@example.com', 'ACTIVE', 'Trịnh Thị Yến', '0942562427', 'CUSTOMER', '2025-05-05 02:41:04', '2025-05-05 02:41:04' UNION ALL
    SELECT 1850000000000008172, 'khach.0160@example.com', 'ACTIVE', 'Huỳnh Quang Sơn', '0962571564', 'CUSTOMER', '2025-05-06 23:44:56', '2025-05-06 23:44:56' UNION ALL
    SELECT 1850000000000008173, 'khach.0161@example.com', 'ACTIVE', 'Hồ Hồng Anh', '0972580701', 'CUSTOMER', '2025-05-02 08:49:40', '2025-05-02 08:49:40' UNION ALL
    SELECT 1850000000000008174, 'khach.0162@example.com', 'ACTIVE', 'Lê Hữu Đạt', '0982589838', 'CUSTOMER', '2025-05-07 18:56:13', '2025-05-07 18:56:13' UNION ALL
    SELECT 1850000000000008175, 'khach.0163@example.com', 'ACTIVE', 'Phan Thị Diệp', '0322598975', 'CUSTOMER', '2025-05-05 07:11:46', '2025-05-05 07:11:46' UNION ALL
    SELECT 1850000000000008176, 'khach.0164@example.com', 'ACTIVE', 'Dương Đức Tài', '0332608112', 'CUSTOMER', '2025-05-06 08:40:56', '2025-05-06 08:40:56' UNION ALL
    SELECT 1850000000000008177, 'khach.0165@example.com', 'ACTIVE', 'Trịnh Bảo Hoa', '0352617249', 'CUSTOMER', '2025-05-10 22:56:40', '2025-05-10 22:56:40' UNION ALL
    SELECT 1850000000000008178, 'khach.0166@example.com', 'ACTIVE', 'Hồ Hữu Huy', '0362626386', 'CUSTOMER', '2025-05-08 17:58:05', '2025-05-08 17:58:05' UNION ALL
    SELECT 1850000000000008179, 'khach.0167@example.com', 'ACTIVE', 'Lê Hồng Thu', '0382635523', 'CUSTOMER', '2025-05-08 10:32:42', '2025-05-08 10:32:42' UNION ALL
    SELECT 1850000000000008180, 'khach.0168@example.com', 'ACTIVE', 'Hồ Hoàng Cường', '0392644660', 'CUSTOMER', '2025-05-08 23:30:38', '2025-05-08 23:30:38' UNION ALL
    SELECT 1850000000000008181, 'khach.0169@example.com', 'ACTIVE', 'Trịnh Hồng Tâm', '0702653797', 'CUSTOMER', '2025-05-14 19:10:46', '2025-05-14 19:10:46' UNION ALL
    SELECT 1850000000000008182, 'khach.0170@example.com', 'ACTIVE', 'Ngô Văn Tài', '0772662934', 'CUSTOMER', '2025-05-10 16:53:36', '2025-05-10 16:53:36' UNION ALL
    SELECT 1850000000000008183, 'khach.0171@example.com', 'ACTIVE', 'Vũ Mỹ Diệp', '0792672071', 'CUSTOMER', '2025-05-14 19:09:29', '2025-05-14 19:09:29' UNION ALL
    SELECT 1850000000000008184, 'khach.0172@example.com', 'ACTIVE', 'Vũ Minh Tùng', '0812681208', 'CUSTOMER', '2025-05-15 10:00:38', '2025-05-15 10:00:38' UNION ALL
    SELECT 1850000000000008185, 'khach.0173@example.com', 'ACTIVE', 'Trần Hồng Ngân', '0822690345', 'CUSTOMER', '2025-05-16 05:45:14', '2025-05-16 05:45:14' UNION ALL
    SELECT 1850000000000008186, 'khach.0174@example.com', 'ACTIVE', 'Đinh Hữu Khoa', '0832699482', 'CUSTOMER', '2025-05-15 07:53:51', '2025-05-15 07:53:51' UNION ALL
    SELECT 1850000000000008187, 'khach.0175@example.com', 'ACTIVE', 'Trịnh Bảo Trang', '0842708619', 'CUSTOMER', '2025-05-15 12:13:15', '2025-05-15 12:13:15' UNION ALL
    SELECT 1850000000000008188, 'khach.0176@example.com', 'ACTIVE', 'Trịnh Quang Thắng', '0852717756', 'CUSTOMER', '2025-05-19 20:52:46', '2025-05-19 20:52:46' UNION ALL
    SELECT 1850000000000008189, 'khach.0177@example.com', 'ACTIVE', 'Trần Mỹ Châu', '0862726893', 'CUSTOMER', '2025-05-19 06:37:40', '2025-05-19 06:37:40' UNION ALL
    SELECT 1850000000000008190, 'khach.0178@example.com', 'ACTIVE', 'Đặng Bảo Vinh', '0882736030', 'CUSTOMER', '2025-05-18 15:19:23', '2025-05-18 15:19:23' UNION ALL
    SELECT 1850000000000008191, 'khach.0179@example.com', 'ACTIVE', 'Ngô Bảo Bình', '0892745167', 'CUSTOMER', '2025-05-23 06:44:07', '2025-05-23 06:44:07' UNION ALL
    SELECT 1850000000000008192, 'khach.0180@example.com', 'ACTIVE', 'Đỗ Văn Trung', '0902754304', 'CUSTOMER', '2025-05-22 18:42:31', '2025-05-22 18:42:31' UNION ALL
    SELECT 1850000000000008193, 'khach.0181@example.com', 'ACTIVE', 'Phan Thanh Bình', '0912763441', 'CUSTOMER', '2025-05-24 05:23:52', '2025-05-24 05:23:52' UNION ALL
    SELECT 1850000000000008194, 'khach.0182@example.com', 'ACTIVE', 'Trần Minh Quân', '0932772578', 'CUSTOMER', '2025-05-19 17:18:47', '2025-05-19 17:18:47' UNION ALL
    SELECT 1850000000000008195, 'khach.0183@example.com', 'ACTIVE', 'Nguyễn Thùy My', '0942781715', 'CUSTOMER', '2025-05-24 11:08:56', '2025-05-24 11:08:56' UNION ALL
    SELECT 1850000000000008196, 'khach.0184@example.com', 'ACTIVE', 'Huỳnh Quang Hiếu', '0962790852', 'CUSTOMER', '2025-05-22 15:44:43', '2025-05-22 15:44:43' UNION ALL
    SELECT 1850000000000008197, 'khach.0185@example.com', 'ACTIVE', 'Đinh Bảo Vân', '0972799989', 'CUSTOMER', '2025-05-25 10:10:35', '2025-05-25 10:10:35' UNION ALL
    SELECT 1850000000000008198, 'khach.0186@example.com', 'ACTIVE', 'Mai Quốc Tài', '0982809126', 'CUSTOMER', '2025-05-26 11:41:37', '2025-05-26 11:41:37' UNION ALL
    SELECT 1850000000000008199, 'khach.0187@example.com', 'ACTIVE', 'Bùi Thanh Anh', '0322818263', 'CUSTOMER', '2025-05-23 09:28:40', '2025-05-23 09:28:40' UNION ALL
    SELECT 1850000000000008200, 'khach.0188@example.com', 'ACTIVE', 'Phạm Tuấn Dũng', '0332827400', 'CUSTOMER', '2025-05-24 15:32:55', '2025-05-24 15:32:55' UNION ALL
    SELECT 1850000000000008201, 'khach.0189@example.com', 'ACTIVE', 'Huỳnh Khánh Trang', '0352836537', 'CUSTOMER', '2025-05-26 04:12:29', '2025-05-26 04:12:29' UNION ALL
    SELECT 1850000000000008202, 'khach.0190@example.com', 'ACTIVE', 'Trần Tuấn Long', '0362845674', 'CUSTOMER', '2025-05-29 04:20:12', '2025-05-29 04:20:12' UNION ALL
    SELECT 1850000000000008203, 'khach.0191@example.com', 'ACTIVE', 'Võ Thị Tuyết', '0382854811', 'CUSTOMER', '2025-06-01 08:20:26', '2025-06-01 08:20:26' UNION ALL
    SELECT 1850000000000008204, 'khach.0192@example.com', 'ACTIVE', 'Lý Anh Bảo', '0392863948', 'CUSTOMER', '2025-06-02 01:12:50', '2025-06-02 01:12:50' UNION ALL
    SELECT 1850000000000008205, 'khach.0193@example.com', 'ACTIVE', 'Võ Thùy Ly', '0702873085', 'CUSTOMER', '2025-06-02 14:27:07', '2025-06-02 14:27:07' UNION ALL
    SELECT 1850000000000008206, 'khach.0194@example.com', 'ACTIVE', 'Phạm Văn Tùng', '0772882222', 'CUSTOMER', '2025-06-01 01:09:58', '2025-06-01 01:09:58' UNION ALL
    SELECT 1850000000000008207, 'khach.0195@example.com', 'ACTIVE', 'Vũ Thị Trinh', '0792891359', 'CUSTOMER', '2025-06-02 02:37:47', '2025-06-02 02:37:47' UNION ALL
    SELECT 1850000000000008208, 'khach.0196@example.com', 'ACTIVE', 'Huỳnh Thanh Cường', '0812900496', 'CUSTOMER', '2025-06-03 21:18:32', '2025-06-03 21:18:32' UNION ALL
    SELECT 1850000000000008209, 'khach.0197@example.com', 'ACTIVE', 'Dương Minh Lan', '0822909633', 'CUSTOMER', '2025-06-02 09:38:12', '2025-06-02 09:38:12' UNION ALL
    SELECT 1850000000000008210, 'khach.0198@example.com', 'ACTIVE', 'Trịnh Thanh Hiếu', '0832918770', 'CUSTOMER', '2025-06-05 22:06:47', '2025-06-05 22:06:47' UNION ALL
    SELECT 1850000000000008211, 'khach.0199@example.com', 'ACTIVE', 'Ngô Khánh Hiền', '0842927907', 'CUSTOMER', '2025-06-06 19:20:10', '2025-06-06 19:20:10' UNION ALL
    SELECT 1850000000000008212, 'khach.0200@example.com', 'ACTIVE', 'Hoàng Quốc Hải', '0852937044', 'CUSTOMER', '2025-06-06 21:11:09', '2025-06-06 21:11:09'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 4: Khách hàng (1850000000000008213..1850000000000008312) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008213, 'khach.0201@example.com', 'ACTIVE', 'Phan Phương Quỳnh', '0862946181', 'CUSTOMER', '2025-06-06 06:15:28', '2025-06-06 06:15:28' UNION ALL
    SELECT 1850000000000008214, 'khach.0202@example.com', 'ACTIVE', 'Dương Đức Anh', '0882955318', 'CUSTOMER', '2025-06-07 19:30:04', '2025-06-07 19:30:04' UNION ALL
    SELECT 1850000000000008215, 'khach.0203@example.com', 'ACTIVE', 'Phạm Hồng Bình', '0892964455', 'CUSTOMER', '2025-06-10 05:00:47', '2025-06-10 05:00:47' UNION ALL
    SELECT 1850000000000008216, 'khach.0204@example.com', 'ACTIVE', 'Phan Anh Huy', '0902973592', 'CUSTOMER', '2025-06-12 01:31:04', '2025-06-12 01:31:04' UNION ALL
    SELECT 1850000000000008217, 'khach.0205@example.com', 'ACTIVE', 'Ngô Thu Oanh', '0912982729', 'CUSTOMER', '2025-06-08 08:45:25', '2025-06-08 08:45:25' UNION ALL
    SELECT 1850000000000008218, 'khach.0206@example.com', 'ACTIVE', 'Lê Quang Minh', '0932991866', 'CUSTOMER', '2025-06-14 00:09:10', '2025-06-14 00:09:10' UNION ALL
    SELECT 1850000000000008219, 'khach.0207@example.com', 'ACTIVE', 'Đặng Khánh Hương', '0943001003', 'CUSTOMER', '2025-06-14 01:27:29', '2025-06-14 01:27:29' UNION ALL
    SELECT 1850000000000008220, 'khach.0208@example.com', 'ACTIVE', 'Ngô Bảo Huy', '0963010140', 'CUSTOMER', '2025-06-11 15:14:06', '2025-06-11 15:14:06' UNION ALL
    SELECT 1850000000000008221, 'khach.0209@example.com', 'ACTIVE', 'Võ Mỹ Nhung', '0973019277', 'CUSTOMER', '2025-06-11 08:47:34', '2025-06-11 08:47:34' UNION ALL
    SELECT 1850000000000008222, 'khach.0210@example.com', 'ACTIVE', 'Tô Minh Nhật', '0983028414', 'CUSTOMER', '2025-06-16 03:31:42', '2025-06-16 03:31:42' UNION ALL
    SELECT 1850000000000008223, 'khach.0211@example.com', 'ACTIVE', 'Mai Gia Diệp', '0323037551', 'CUSTOMER', '2025-06-13 10:24:21', '2025-06-13 10:24:21' UNION ALL
    SELECT 1850000000000008224, 'khach.0212@example.com', 'ACTIVE', 'Vũ Minh Khang', '0333046688', 'CUSTOMER', '2025-06-13 08:06:59', '2025-06-13 08:06:59' UNION ALL
    SELECT 1850000000000008225, 'khach.0213@example.com', 'ACTIVE', 'Bùi Bảo Bình', '0353055825', 'CUSTOMER', '2025-06-19 01:26:10', '2025-06-19 01:26:10' UNION ALL
    SELECT 1850000000000008226, 'khach.0214@example.com', 'ACTIVE', 'Dương Thanh Anh', '0363064962', 'CUSTOMER', '2025-06-18 14:46:21', '2025-06-18 14:46:21' UNION ALL
    SELECT 1850000000000008227, 'khach.0215@example.com', 'ACTIVE', 'Đinh Thị Mai', '0383074099', 'CUSTOMER', '2025-06-20 02:15:13', '2025-06-20 02:15:13' UNION ALL
    SELECT 1850000000000008228, 'khach.0216@example.com', 'ACTIVE', 'Nguyễn Hữu Nghĩa', '0393083236', 'CUSTOMER', '2025-06-17 19:13:08', '2025-06-17 19:13:08' UNION ALL
    SELECT 1850000000000008229, 'khach.0217@example.com', 'ACTIVE', 'Đặng Bảo Trang', '0703092373', 'CUSTOMER', '2025-06-23 06:09:59', '2025-06-23 06:09:59' UNION ALL
    SELECT 1850000000000008230, 'khach.0218@example.com', 'ACTIVE', 'Đinh Anh Huy', '0773101510', 'CUSTOMER', '2025-06-20 18:15:14', '2025-06-20 18:15:14' UNION ALL
    SELECT 1850000000000008231, 'khach.0219@example.com', 'ACTIVE', 'Lý Ngọc Lan', '0793110647', 'CUSTOMER', '2025-06-25 00:33:07', '2025-06-25 00:33:07' UNION ALL
    SELECT 1850000000000008232, 'khach.0220@example.com', 'ACTIVE', 'Đỗ Gia Vinh', '0813119784', 'CUSTOMER', '2025-06-20 20:24:35', '2025-06-20 20:24:35' UNION ALL
    SELECT 1850000000000008233, 'khach.0221@example.com', 'ACTIVE', 'Vũ Thanh Oanh', '0823128921', 'CUSTOMER', '2025-06-20 06:24:27', '2025-06-20 06:24:27' UNION ALL
    SELECT 1850000000000008234, 'khach.0222@example.com', 'ACTIVE', 'Đặng Hữu Nam', '0833138058', 'CUSTOMER', '2025-06-25 08:08:21', '2025-06-25 08:08:21' UNION ALL
    SELECT 1850000000000008235, 'khach.0223@example.com', 'ACTIVE', 'Nguyễn Khánh Quỳnh', '0843147195', 'CUSTOMER', '2025-06-22 00:07:50', '2025-06-22 00:07:50' UNION ALL
    SELECT 1850000000000008236, 'khach.0224@example.com', 'ACTIVE', 'Huỳnh Anh Tài', '0853156332', 'CUSTOMER', '2025-06-28 15:56:26', '2025-06-28 15:56:26' UNION ALL
    SELECT 1850000000000008237, 'khach.0225@example.com', 'ACTIVE', 'Phạm Ngọc Hà', '0863165469', 'CUSTOMER', '2025-06-28 21:58:47', '2025-06-28 21:58:47' UNION ALL
    SELECT 1850000000000008238, 'khach.0226@example.com', 'ACTIVE', 'Đỗ Đức Kiên', '0883174606', 'CUSTOMER', '2025-06-30 07:14:10', '2025-06-30 07:14:10' UNION ALL
    SELECT 1850000000000008239, 'khach.0227@example.com', 'ACTIVE', 'Vũ Thu Thảo', '0893183743', 'CUSTOMER', '2025-06-30 11:52:31', '2025-06-30 11:52:31' UNION ALL
    SELECT 1850000000000008240, 'khach.0228@example.com', 'ACTIVE', 'Bùi Văn Lâm', '0903192880', 'CUSTOMER', '2025-07-01 20:45:56', '2025-07-01 20:45:56' UNION ALL
    SELECT 1850000000000008241, 'khach.0229@example.com', 'ACTIVE', 'Tô Thu Quỳnh', '0913202017', 'CUSTOMER', '2025-06-29 06:22:43', '2025-06-29 06:22:43' UNION ALL
    SELECT 1850000000000008242, 'khach.0230@example.com', 'ACTIVE', 'Lê Minh Cường', '0933211154', 'CUSTOMER', '2025-06-27 23:22:28', '2025-06-27 23:22:28' UNION ALL
    SELECT 1850000000000008243, 'khach.0231@example.com', 'ACTIVE', 'Đặng Thanh Hoa', '0943220291', 'CUSTOMER', '2025-07-01 04:37:43', '2025-07-01 04:37:43' UNION ALL
    SELECT 1850000000000008244, 'khach.0232@example.com', 'ACTIVE', 'Phạm Anh Sơn', '0963229428', 'CUSTOMER', '2025-07-03 15:46:30', '2025-07-03 15:46:30' UNION ALL
    SELECT 1850000000000008245, 'khach.0233@example.com', 'ACTIVE', 'Tô Thùy Châu', '0973238565', 'CUSTOMER', '2025-07-02 05:19:12', '2025-07-02 05:19:12' UNION ALL
    SELECT 1850000000000008246, 'khach.0234@example.com', 'ACTIVE', 'Vũ Bảo Trung', '0983247702', 'CUSTOMER', '2025-07-02 00:40:00', '2025-07-02 00:40:00' UNION ALL
    SELECT 1850000000000008247, 'khach.0235@example.com', 'ACTIVE', 'Võ Thị Vân', '0323256839', 'CUSTOMER', '2025-07-06 05:30:45', '2025-07-06 05:30:45' UNION ALL
    SELECT 1850000000000008248, 'khach.0236@example.com', 'ACTIVE', 'Võ Anh Phúc', '0333265976', 'CUSTOMER', '2025-07-06 06:33:06', '2025-07-06 06:33:06' UNION ALL
    SELECT 1850000000000008249, 'khach.0237@example.com', 'ACTIVE', 'Nguyễn Thanh Hoa', '0353275113', 'CUSTOMER', '2025-07-06 06:42:38', '2025-07-06 06:42:38' UNION ALL
    SELECT 1850000000000008250, 'khach.0238@example.com', 'ACTIVE', 'Bùi Gia Anh', '0363284250', 'CUSTOMER', '2025-07-08 16:55:07', '2025-07-08 16:55:07' UNION ALL
    SELECT 1850000000000008251, 'khach.0239@example.com', 'ACTIVE', 'Võ Thanh Diệp', '0383293387', 'CUSTOMER', '2025-07-06 00:21:26', '2025-07-06 00:21:26' UNION ALL
    SELECT 1850000000000008252, 'khach.0240@example.com', 'ACTIVE', 'Lê Tuấn Hiếu', '0393302524', 'CUSTOMER', '2025-07-09 06:43:18', '2025-07-09 06:43:18' UNION ALL
    SELECT 1850000000000008253, 'khach.0241@example.com', 'ACTIVE', 'Lý Gia Tuyết', '0703311661', 'CUSTOMER', '2025-07-10 10:06:56', '2025-07-10 10:06:56' UNION ALL
    SELECT 1850000000000008254, 'khach.0242@example.com', 'ACTIVE', 'Bùi Thanh Đạt', '0773320798', 'CUSTOMER', '2025-07-11 03:46:02', '2025-07-11 03:46:02' UNION ALL
    SELECT 1850000000000008255, 'khach.0243@example.com', 'ACTIVE', 'Lý Hồng Trinh', '0793329935', 'CUSTOMER', '2025-07-12 04:09:08', '2025-07-12 04:09:08' UNION ALL
    SELECT 1850000000000008256, 'khach.0244@example.com', 'ACTIVE', 'Nguyễn Anh Dũng', '0813339072', 'CUSTOMER', '2025-07-10 09:04:12', '2025-07-10 09:04:12' UNION ALL
    SELECT 1850000000000008257, 'khach.0245@example.com', 'ACTIVE', 'Phạm Thu Thu', '0823348209', 'CUSTOMER', '2025-07-12 11:58:50', '2025-07-12 11:58:50' UNION ALL
    SELECT 1850000000000008258, 'khach.0246@example.com', 'ACTIVE', 'Võ Thanh Minh', '0833357346', 'CUSTOMER', '2025-07-16 07:55:38', '2025-07-16 07:55:38' UNION ALL
    SELECT 1850000000000008259, 'khach.0247@example.com', 'ACTIVE', 'Phạm Thùy Thủy', '0843366483', 'CUSTOMER', '2025-07-17 18:36:09', '2025-07-17 18:36:09' UNION ALL
    SELECT 1850000000000008260, 'khach.0248@example.com', 'ACTIVE', 'Đinh Anh Tuấn', '0853375620', 'CUSTOMER', '2025-07-15 12:55:55', '2025-07-15 12:55:55' UNION ALL
    SELECT 1850000000000008261, 'khach.0249@example.com', 'ACTIVE', 'Bùi Mỹ Thu', '0863384757', 'CUSTOMER', '2025-07-13 12:07:55', '2025-07-13 12:07:55' UNION ALL
    SELECT 1850000000000008262, 'khach.0250@example.com', 'ACTIVE', 'Võ Tuấn Tùng', '0883393894', 'CUSTOMER', '2025-07-19 12:48:21', '2025-07-19 12:48:21' UNION ALL
    SELECT 1850000000000008263, 'khach.0251@example.com', 'ACTIVE', 'Ngô Thị Hà', '0893403031', 'CUSTOMER', '2025-07-18 20:47:05', '2025-07-18 20:47:05' UNION ALL
    SELECT 1850000000000008264, 'khach.0252@example.com', 'ACTIVE', 'Phan Hoàng Sơn', '0903412168', 'CUSTOMER', '2025-07-18 04:26:30', '2025-07-18 04:26:30' UNION ALL
    SELECT 1850000000000008265, 'khach.0253@example.com', 'ACTIVE', 'Trịnh Minh Linh', '0913421305', 'CUSTOMER', '2025-07-22 11:07:30', '2025-07-22 11:07:30' UNION ALL
    SELECT 1850000000000008266, 'khach.0254@example.com', 'ACTIVE', 'Trịnh Anh Lâm', '0933430442', 'CUSTOMER', '2025-07-21 23:36:01', '2025-07-21 23:36:01' UNION ALL
    SELECT 1850000000000008267, 'khach.0255@example.com', 'ACTIVE', 'Vũ Gia Uyên', '0943439579', 'CUSTOMER', '2025-07-23 18:16:41', '2025-07-23 18:16:41' UNION ALL
    SELECT 1850000000000008268, 'khach.0256@example.com', 'ACTIVE', 'Hồ Hữu Khang', '0963448716', 'CUSTOMER', '2025-07-21 14:18:35', '2025-07-21 14:18:35' UNION ALL
    SELECT 1850000000000008269, 'khach.0257@example.com', 'ACTIVE', 'Ngô Ngọc Diệp', '0973457853', 'CUSTOMER', '2025-07-22 19:46:51', '2025-07-22 19:46:51' UNION ALL
    SELECT 1850000000000008270, 'khach.0258@example.com', 'ACTIVE', 'Hoàng Bảo Thắng', '0983466990', 'CUSTOMER', '2025-07-23 06:24:00', '2025-07-23 06:24:00' UNION ALL
    SELECT 1850000000000008271, 'khach.0259@example.com', 'ACTIVE', 'Hồ Ngọc Linh', '0323476127', 'CUSTOMER', '2025-07-24 12:40:50', '2025-07-24 12:40:50' UNION ALL
    SELECT 1850000000000008272, 'khach.0260@example.com', 'ACTIVE', 'Đỗ Bảo Dũng', '0333485264', 'CUSTOMER', '2025-07-27 03:19:44', '2025-07-27 03:19:44' UNION ALL
    SELECT 1850000000000008273, 'khach.0261@example.com', 'ACTIVE', 'Mai Thu Trang', '0353494401', 'CUSTOMER', '2025-07-23 22:54:50', '2025-07-23 22:54:50' UNION ALL
    SELECT 1850000000000008274, 'khach.0262@example.com', 'ACTIVE', 'Đinh Thanh Đạt', '0363503538', 'CUSTOMER', '2025-07-27 07:08:17', '2025-07-27 07:08:17' UNION ALL
    SELECT 1850000000000008275, 'khach.0263@example.com', 'ACTIVE', 'Đinh Thanh Thủy', '0383512675', 'CUSTOMER', '2025-07-25 11:47:15', '2025-07-25 11:47:15' UNION ALL
    SELECT 1850000000000008276, 'khach.0264@example.com', 'ACTIVE', 'Bùi Bảo Thắng', '0393521812', 'CUSTOMER', '2025-07-31 06:33:50', '2025-07-31 06:33:50' UNION ALL
    SELECT 1850000000000008277, 'khach.0265@example.com', 'ACTIVE', 'Ngô Hồng Hân', '0703530949', 'CUSTOMER', '2025-07-27 05:44:55', '2025-07-27 05:44:55' UNION ALL
    SELECT 1850000000000008278, 'khach.0266@example.com', 'ACTIVE', 'Hồ Quang Thắng', '0773540086', 'CUSTOMER', '2025-08-02 14:02:24', '2025-08-02 14:02:24' UNION ALL
    SELECT 1850000000000008279, 'khach.0267@example.com', 'ACTIVE', 'Trịnh Thu My', '0793549223', 'CUSTOMER', '2025-07-29 01:29:46', '2025-07-29 01:29:46' UNION ALL
    SELECT 1850000000000008280, 'khach.0268@example.com', 'ACTIVE', 'Đỗ Quốc Tài', '0813558360', 'CUSTOMER', '2025-07-30 18:10:50', '2025-07-30 18:10:50' UNION ALL
    SELECT 1850000000000008281, 'khach.0269@example.com', 'ACTIVE', 'Trần Thị Quỳnh', '0823567497', 'CUSTOMER', '2025-07-31 08:22:58', '2025-07-31 08:22:58' UNION ALL
    SELECT 1850000000000008282, 'khach.0270@example.com', 'ACTIVE', 'Tô Bảo Vinh', '0833576634', 'CUSTOMER', '2025-08-03 14:34:10', '2025-08-03 14:34:10' UNION ALL
    SELECT 1850000000000008283, 'khach.0271@example.com', 'ACTIVE', 'Dương Hồng Thủy', '0843585771', 'CUSTOMER', '2025-08-05 15:02:37', '2025-08-05 15:02:37' UNION ALL
    SELECT 1850000000000008284, 'khach.0272@example.com', 'ACTIVE', 'Trần Quang Nhật', '0853594908', 'CUSTOMER', '2025-08-07 04:19:26', '2025-08-07 04:19:26' UNION ALL
    SELECT 1850000000000008285, 'khach.0273@example.com', 'ACTIVE', 'Lý Thùy Vy', '0863604045', 'CUSTOMER', '2025-08-05 11:16:41', '2025-08-05 11:16:41' UNION ALL
    SELECT 1850000000000008286, 'khach.0274@example.com', 'ACTIVE', 'Tô Bảo Bảo', '0883613182', 'CUSTOMER', '2025-08-08 14:35:15', '2025-08-08 14:35:15' UNION ALL
    SELECT 1850000000000008287, 'khach.0275@example.com', 'ACTIVE', 'Tô Mỹ Quỳnh', '0893622319', 'CUSTOMER', '2025-08-09 06:41:56', '2025-08-09 06:41:56' UNION ALL
    SELECT 1850000000000008288, 'khach.0276@example.com', 'ACTIVE', 'Đinh Quốc Quân', '0903631456', 'CUSTOMER', '2025-08-05 23:33:38', '2025-08-05 23:33:38' UNION ALL
    SELECT 1850000000000008289, 'khach.0277@example.com', 'ACTIVE', 'Tô Minh Châu', '0913640593', 'CUSTOMER', '2025-08-07 01:04:44', '2025-08-07 01:04:44' UNION ALL
    SELECT 1850000000000008290, 'khach.0278@example.com', 'ACTIVE', 'Huỳnh Hoàng Tài', '0933649730', 'CUSTOMER', '2025-08-08 16:36:43', '2025-08-08 16:36:43' UNION ALL
    SELECT 1850000000000008291, 'khach.0279@example.com', 'ACTIVE', 'Đinh Minh Phương', '0943658867', 'CUSTOMER', '2025-08-11 15:34:36', '2025-08-11 15:34:36' UNION ALL
    SELECT 1850000000000008292, 'khach.0280@example.com', 'ACTIVE', 'Dương Đức Sơn', '0963668004', 'CUSTOMER', '2025-08-12 22:16:16', '2025-08-12 22:16:16' UNION ALL
    SELECT 1850000000000008293, 'khach.0281@example.com', 'ACTIVE', 'Trịnh Thùy Oanh', '0973677141', 'CUSTOMER', '2025-08-10 06:05:15', '2025-08-10 06:05:15' UNION ALL
    SELECT 1850000000000008294, 'khach.0282@example.com', 'ACTIVE', 'Trần Anh Tùng', '0983686278', 'CUSTOMER', '2025-08-12 13:15:26', '2025-08-12 13:15:26' UNION ALL
    SELECT 1850000000000008295, 'khach.0283@example.com', 'ACTIVE', 'Võ Thùy Tuyết', '0323695415', 'CUSTOMER', '2025-08-11 11:45:14', '2025-08-11 11:45:14' UNION ALL
    SELECT 1850000000000008296, 'khach.0284@example.com', 'ACTIVE', 'Đặng Hoàng Toàn', '0333704552', 'CUSTOMER', '2025-08-15 09:20:37', '2025-08-15 09:20:37' UNION ALL
    SELECT 1850000000000008297, 'khach.0285@example.com', 'ACTIVE', 'Huỳnh Bảo Oanh', '0353713689', 'CUSTOMER', '2025-08-13 02:13:00', '2025-08-13 02:13:00' UNION ALL
    SELECT 1850000000000008298, 'khach.0286@example.com', 'ACTIVE', 'Dương Hoàng Phúc', '0363722826', 'CUSTOMER', '2025-08-14 08:55:12', '2025-08-14 08:55:12' UNION ALL
    SELECT 1850000000000008299, 'khach.0287@example.com', 'ACTIVE', 'Nguyễn Bảo Hương', '0383731963', 'CUSTOMER', '2025-08-15 03:55:14', '2025-08-15 03:55:14' UNION ALL
    SELECT 1850000000000008300, 'khach.0288@example.com', 'ACTIVE', 'Đặng Anh Toàn', '0393741100', 'CUSTOMER', '2025-08-16 14:42:16', '2025-08-16 14:42:16' UNION ALL
    SELECT 1850000000000008301, 'khach.0289@example.com', 'ACTIVE', 'Vũ Thu Ngân', '0703750237', 'CUSTOMER', '2025-08-19 05:56:24', '2025-08-19 05:56:24' UNION ALL
    SELECT 1850000000000008302, 'khach.0290@example.com', 'ACTIVE', 'Hồ Quang Khang', '0773759374', 'CUSTOMER', '2025-08-19 23:53:22', '2025-08-19 23:53:22' UNION ALL
    SELECT 1850000000000008303, 'khach.0291@example.com', 'ACTIVE', 'Đặng Phương Yến', '0793768511', 'CUSTOMER', '2025-08-21 12:44:19', '2025-08-21 12:44:19' UNION ALL
    SELECT 1850000000000008304, 'khach.0292@example.com', 'ACTIVE', 'Trần Bảo Bảo', '0813777648', 'CUSTOMER', '2025-08-22 19:04:04', '2025-08-22 19:04:04' UNION ALL
    SELECT 1850000000000008305, 'khach.0293@example.com', 'ACTIVE', 'Mai Gia Lan', '0823786785', 'CUSTOMER', '2025-08-20 08:39:48', '2025-08-20 08:39:48' UNION ALL
    SELECT 1850000000000008306, 'khach.0294@example.com', 'ACTIVE', 'Hồ Đức Hiếu', '0833795922', 'CUSTOMER', '2025-08-25 06:31:38', '2025-08-25 06:31:38' UNION ALL
    SELECT 1850000000000008307, 'khach.0295@example.com', 'ACTIVE', 'Lý Bảo Quỳnh', '0843805059', 'CUSTOMER', '2025-08-26 10:25:42', '2025-08-26 10:25:42' UNION ALL
    SELECT 1850000000000008308, 'khach.0296@example.com', 'ACTIVE', 'Võ Hữu Tùng', '0853814196', 'CUSTOMER', '2025-08-23 14:00:45', '2025-08-23 14:00:45' UNION ALL
    SELECT 1850000000000008309, 'khach.0297@example.com', 'ACTIVE', 'Huỳnh Thị Linh', '0863823333', 'CUSTOMER', '2025-08-27 18:23:58', '2025-08-27 18:23:58' UNION ALL
    SELECT 1850000000000008310, 'khach.0298@example.com', 'ACTIVE', 'Tô Hữu Anh', '0883832470', 'CUSTOMER', '2025-08-25 19:58:22', '2025-08-25 19:58:22' UNION ALL
    SELECT 1850000000000008311, 'khach.0299@example.com', 'ACTIVE', 'Lê Hồng Mai', '0893841607', 'CUSTOMER', '2025-08-27 20:53:07', '2025-08-27 20:53:07' UNION ALL
    SELECT 1850000000000008312, 'khach.0300@example.com', 'ACTIVE', 'Lý Bảo Khánh', '0903850744', 'CUSTOMER', '2025-08-24 05:51:33', '2025-08-24 05:51:33'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 5: Khách hàng (1850000000000008313..1850000000000008412) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008313, 'khach.0301@example.com', 'ACTIVE', 'Nguyễn Bảo Hoa', '0913859881', 'CUSTOMER', '2025-08-26 08:19:40', '2025-08-26 08:19:40' UNION ALL
    SELECT 1850000000000008314, 'khach.0302@example.com', 'ACTIVE', 'Đinh Quốc Huy', '0933869018', 'CUSTOMER', '2025-08-27 11:30:38', '2025-08-27 11:30:38' UNION ALL
    SELECT 1850000000000008315, 'khach.0303@example.com', 'ACTIVE', 'Vũ Ngọc Phương', '0943878155', 'CUSTOMER', '2025-08-28 11:25:24', '2025-08-28 11:25:24' UNION ALL
    SELECT 1850000000000008316, 'khach.0304@example.com', 'ACTIVE', 'Mai Bảo Vinh', '0963887292', 'CUSTOMER', '2025-08-28 21:55:05', '2025-08-28 21:55:05' UNION ALL
    SELECT 1850000000000008317, 'khach.0305@example.com', 'ACTIVE', 'Ngô Thùy Linh', '0973896429', 'CUSTOMER', '2025-08-29 04:42:34', '2025-08-29 04:42:34' UNION ALL
    SELECT 1850000000000008318, 'khach.0306@example.com', 'ACTIVE', 'Bùi Bảo Long', '0983905566', 'CUSTOMER', '2025-09-04 09:29:25', '2025-09-04 09:29:25' UNION ALL
    SELECT 1850000000000008319, 'khach.0307@example.com', 'ACTIVE', 'Trần Ngọc My', '0323914703', 'CUSTOMER', '2025-08-31 08:41:40', '2025-08-31 08:41:40' UNION ALL
    SELECT 1850000000000008320, 'khach.0308@example.com', 'ACTIVE', 'Ngô Tuấn Toàn', '0333923840', 'CUSTOMER', '2025-09-03 15:01:37', '2025-09-03 15:01:37' UNION ALL
    SELECT 1850000000000008321, 'khach.0309@example.com', 'ACTIVE', 'Huỳnh Phương Bình', '0353932977', 'CUSTOMER', '2025-09-01 07:15:17', '2025-09-01 07:15:17' UNION ALL
    SELECT 1850000000000008322, 'khach.0310@example.com', 'ACTIVE', 'Đặng Hoàng Nghĩa', '0363942114', 'CUSTOMER', '2025-09-03 13:49:58', '2025-09-03 13:49:58' UNION ALL
    SELECT 1850000000000008323, 'khach.0311@example.com', 'ACTIVE', 'Huỳnh Minh Hân', '0383951251', 'CUSTOMER', '2025-09-04 19:22:30', '2025-09-04 19:22:30' UNION ALL
    SELECT 1850000000000008324, 'khach.0312@example.com', 'ACTIVE', 'Bùi Hoàng Thành', '0393960388', 'CUSTOMER', '2025-09-06 07:33:59', '2025-09-06 07:33:59' UNION ALL
    SELECT 1850000000000008325, 'khach.0313@example.com', 'ACTIVE', 'Nguyễn Gia Thủy', '0703969525', 'CUSTOMER', '2025-09-05 00:57:47', '2025-09-05 00:57:47' UNION ALL
    SELECT 1850000000000008326, 'khach.0314@example.com', 'ACTIVE', 'Lê Hoàng Kiên', '0773978662', 'CUSTOMER', '2025-09-05 05:43:21', '2025-09-05 05:43:21' UNION ALL
    SELECT 1850000000000008327, 'khach.0315@example.com', 'ACTIVE', 'Lê Thu Ly', '0793987799', 'CUSTOMER', '2025-09-08 13:03:31', '2025-09-08 13:03:31' UNION ALL
    SELECT 1850000000000008328, 'khach.0316@example.com', 'ACTIVE', 'Đỗ Văn Anh', '0813996936', 'CUSTOMER', '2025-09-07 17:21:36', '2025-09-07 17:21:36' UNION ALL
    SELECT 1850000000000008329, 'khach.0317@example.com', 'ACTIVE', 'Đặng Thu Diệp', '0824006073', 'CUSTOMER', '2025-09-13 05:40:46', '2025-09-13 05:40:46' UNION ALL
    SELECT 1850000000000008330, 'khach.0318@example.com', 'ACTIVE', 'Vũ Gia Bảo', '0834015210', 'CUSTOMER', '2025-09-10 23:32:01', '2025-09-10 23:32:01' UNION ALL
    SELECT 1850000000000008331, 'khach.0319@example.com', 'ACTIVE', 'Phạm Gia Thu', '0844024347', 'CUSTOMER', '2025-09-14 23:30:07', '2025-09-14 23:30:07' UNION ALL
    SELECT 1850000000000008332, 'khach.0320@example.com', 'ACTIVE', 'Trịnh Văn Toàn', '0854033484', 'CUSTOMER', '2025-09-11 22:15:29', '2025-09-11 22:15:29' UNION ALL
    SELECT 1850000000000008333, 'khach.0321@example.com', 'ACTIVE', 'Trần Bảo Tâm', '0864042621', 'CUSTOMER', '2025-09-14 05:51:48', '2025-09-14 05:51:48' UNION ALL
    SELECT 1850000000000008334, 'khach.0322@example.com', 'ACTIVE', 'Huỳnh Hữu Khánh', '0884051758', 'CUSTOMER', '2025-09-11 16:46:22', '2025-09-11 16:46:22' UNION ALL
    SELECT 1850000000000008335, 'khach.0323@example.com', 'ACTIVE', 'Phan Thanh Thủy', '0894060895', 'CUSTOMER', '2025-09-15 12:47:47', '2025-09-15 12:47:47' UNION ALL
    SELECT 1850000000000008336, 'khach.0324@example.com', 'ACTIVE', 'Dương Hữu Huy', '0904070032', 'CUSTOMER', '2025-09-19 05:59:22', '2025-09-19 05:59:22' UNION ALL
    SELECT 1850000000000008337, 'khach.0325@example.com', 'ACTIVE', 'Huỳnh Minh Uyên', '0914079169', 'CUSTOMER', '2025-09-19 22:10:36', '2025-09-19 22:10:36' UNION ALL
    SELECT 1850000000000008338, 'khach.0326@example.com', 'ACTIVE', 'Trần Đức Sơn', '0934088306', 'CUSTOMER', '2025-09-19 15:00:05', '2025-09-19 15:00:05' UNION ALL
    SELECT 1850000000000008339, 'khach.0327@example.com', 'ACTIVE', 'Ngô Thị Uyên', '0944097443', 'CUSTOMER', '2025-09-21 19:10:54', '2025-09-21 19:10:54' UNION ALL
    SELECT 1850000000000008340, 'khach.0328@example.com', 'ACTIVE', 'Lê Gia Quân', '0964106580', 'CUSTOMER', '2025-09-16 23:06:26', '2025-09-16 23:06:26' UNION ALL
    SELECT 1850000000000008341, 'khach.0329@example.com', 'ACTIVE', 'Trần Gia Vy', '0974115717', 'CUSTOMER', '2025-09-21 07:20:40', '2025-09-21 07:20:40' UNION ALL
    SELECT 1850000000000008342, 'khach.0330@example.com', 'ACTIVE', 'Nguyễn Anh Việt', '0984124854', 'CUSTOMER', '2025-09-18 04:30:50', '2025-09-18 04:30:50' UNION ALL
    SELECT 1850000000000008343, 'khach.0331@example.com', 'ACTIVE', 'Đinh Thu Thủy', '0324133991', 'CUSTOMER', '2025-09-20 04:20:43', '2025-09-20 04:20:43' UNION ALL
    SELECT 1850000000000008344, 'khach.0332@example.com', 'ACTIVE', 'Bùi Quang Huy', '0334143128', 'CUSTOMER', '2025-09-25 14:48:57', '2025-09-25 14:48:57' UNION ALL
    SELECT 1850000000000008345, 'khach.0333@example.com', 'ACTIVE', 'Võ Thanh An', '0354152265', 'CUSTOMER', '2025-09-25 09:27:17', '2025-09-25 09:27:17' UNION ALL
    SELECT 1850000000000008346, 'khach.0334@example.com', 'ACTIVE', 'Tô Hữu Phong', '0364161402', 'CUSTOMER', '2025-09-22 02:40:36', '2025-09-22 02:40:36' UNION ALL
    SELECT 1850000000000008347, 'khach.0335@example.com', 'ACTIVE', 'Dương Gia Tâm', '0384170539', 'CUSTOMER', '2025-09-27 10:41:04', '2025-09-27 10:41:04' UNION ALL
    SELECT 1850000000000008348, 'khach.0336@example.com', 'ACTIVE', 'Trịnh Quang Tùng', '0394179676', 'CUSTOMER', '2025-09-24 07:40:00', '2025-09-24 07:40:00' UNION ALL
    SELECT 1850000000000008349, 'khach.0337@example.com', 'ACTIVE', 'Phạm Mỹ Ngân', '0704188813', 'CUSTOMER', '2025-09-23 19:58:48', '2025-09-23 19:58:48' UNION ALL
    SELECT 1850000000000008350, 'khach.0338@example.com', 'ACTIVE', 'Lý Quang Lâm', '0774197950', 'CUSTOMER', '2025-09-26 03:13:42', '2025-09-26 03:13:42' UNION ALL
    SELECT 1850000000000008351, 'khach.0339@example.com', 'ACTIVE', 'Nguyễn Hồng Thu', '0794207087', 'CUSTOMER', '2025-09-30 18:36:22', '2025-09-30 18:36:22' UNION ALL
    SELECT 1850000000000008352, 'khach.0340@example.com', 'ACTIVE', 'Phan Thanh Tuấn', '0814216224', 'CUSTOMER', '2025-09-29 19:03:38', '2025-09-29 19:03:38' UNION ALL
    SELECT 1850000000000008353, 'khach.0341@example.com', 'ACTIVE', 'Đinh Thanh Lan', '0824225361', 'CUSTOMER', '2025-09-28 23:54:39', '2025-09-28 23:54:39' UNION ALL
    SELECT 1850000000000008354, 'khach.0342@example.com', 'ACTIVE', 'Lý Quốc Nghĩa', '0834234498', 'CUSTOMER', '2025-10-03 04:07:09', '2025-10-03 04:07:09' UNION ALL
    SELECT 1850000000000008355, 'khach.0343@example.com', 'ACTIVE', 'Huỳnh Khánh An', '0844243635', 'CUSTOMER', '2025-09-28 16:48:39', '2025-09-28 16:48:39' UNION ALL
    SELECT 1850000000000008356, 'khach.0344@example.com', 'ACTIVE', 'Đinh Quang Nghĩa', '0854252772', 'CUSTOMER', '2025-10-02 15:38:27', '2025-10-02 15:38:27' UNION ALL
    SELECT 1850000000000008357, 'khach.0345@example.com', 'ACTIVE', 'Bùi Thanh Trang', '0864261909', 'CUSTOMER', '2025-10-01 20:00:51', '2025-10-01 20:00:51' UNION ALL
    SELECT 1850000000000008358, 'khach.0346@example.com', 'ACTIVE', 'Đinh Tuấn Huy', '0884271046', 'CUSTOMER', '2025-10-06 12:07:14', '2025-10-06 12:07:14' UNION ALL
    SELECT 1850000000000008359, 'khach.0347@example.com', 'ACTIVE', 'Lê Thị Hiền', '0894280183', 'CUSTOMER', '2025-10-06 07:45:43', '2025-10-06 07:45:43' UNION ALL
    SELECT 1850000000000008360, 'khach.0348@example.com', 'ACTIVE', 'Đinh Hữu Minh', '0904289320', 'CUSTOMER', '2025-10-05 15:25:04', '2025-10-05 15:25:04' UNION ALL
    SELECT 1850000000000008361, 'khach.0349@example.com', 'ACTIVE', 'Nguyễn Bảo Quỳnh', '0914298457', 'CUSTOMER', '2025-10-05 00:27:28', '2025-10-05 00:27:28' UNION ALL
    SELECT 1850000000000008362, 'khach.0350@example.com', 'ACTIVE', 'Phạm Anh Khang', '0934307594', 'CUSTOMER', '2025-10-07 07:21:37', '2025-10-07 07:21:37' UNION ALL
    SELECT 1850000000000008363, 'khach.0351@example.com', 'ACTIVE', 'Lê Thanh Linh', '0944316731', 'CUSTOMER', '2025-10-08 14:50:01', '2025-10-08 14:50:01' UNION ALL
    SELECT 1850000000000008364, 'khach.0352@example.com', 'ACTIVE', 'Hồ Hoàng Hiếu', '0964325868', 'CUSTOMER', '2025-10-06 01:15:30', '2025-10-06 01:15:30' UNION ALL
    SELECT 1850000000000008365, 'khach.0353@example.com', 'ACTIVE', 'Huỳnh Ngọc Anh', '0974335005', 'CUSTOMER', '2025-10-11 16:59:52', '2025-10-11 16:59:52' UNION ALL
    SELECT 1850000000000008366, 'khach.0354@example.com', 'ACTIVE', 'Phan Đức Nghĩa', '0984344142', 'CUSTOMER', '2025-10-08 07:42:50', '2025-10-08 07:42:50' UNION ALL
    SELECT 1850000000000008367, 'khach.0355@example.com', 'ACTIVE', 'Lý Hồng Ly', '0324353279', 'CUSTOMER', '2025-10-12 02:18:03', '2025-10-12 02:18:03' UNION ALL
    SELECT 1850000000000008368, 'khach.0356@example.com', 'ACTIVE', 'Võ Quốc Kiên', '0334362416', 'CUSTOMER', '2025-10-09 20:28:49', '2025-10-09 20:28:49' UNION ALL
    SELECT 1850000000000008369, 'khach.0357@example.com', 'ACTIVE', 'Vũ Phương Hương', '0354371553', 'CUSTOMER', '2025-10-11 20:19:54', '2025-10-11 20:19:54' UNION ALL
    SELECT 1850000000000008370, 'khach.0358@example.com', 'ACTIVE', 'Dương Quốc Thắng', '0364380690', 'CUSTOMER', '2025-10-12 23:53:26', '2025-10-12 23:53:26' UNION ALL
    SELECT 1850000000000008371, 'khach.0359@example.com', 'ACTIVE', 'Dương Bảo Anh', '0384389827', 'CUSTOMER', '2025-10-12 21:39:08', '2025-10-12 21:39:08' UNION ALL
    SELECT 1850000000000008372, 'khach.0360@example.com', 'ACTIVE', 'Trịnh Gia Cường', '0394398964', 'CUSTOMER', '2025-10-13 22:14:51', '2025-10-13 22:14:51' UNION ALL
    SELECT 1850000000000008373, 'khach.0361@example.com', 'ACTIVE', 'Lê Minh Bình', '0704408101', 'CUSTOMER', '2025-10-15 06:48:30', '2025-10-15 06:48:30' UNION ALL
    SELECT 1850000000000008374, 'khach.0362@example.com', 'ACTIVE', 'Trịnh Quốc Huy', '0774417238', 'CUSTOMER', '2025-10-16 05:50:54', '2025-10-16 05:50:54' UNION ALL
    SELECT 1850000000000008375, 'khach.0363@example.com', 'ACTIVE', 'Đinh Gia Thảo', '0794426375', 'CUSTOMER', '2025-10-20 22:09:31', '2025-10-20 22:09:31' UNION ALL
    SELECT 1850000000000008376, 'khach.0364@example.com', 'ACTIVE', 'Bùi Minh Nhật', '0814435512', 'CUSTOMER', '2025-10-20 21:09:59', '2025-10-20 21:09:59' UNION ALL
    SELECT 1850000000000008377, 'khach.0365@example.com', 'ACTIVE', 'Tô Khánh Ly', '0824444649', 'CUSTOMER', '2025-10-17 15:10:23', '2025-10-17 15:10:23' UNION ALL
    SELECT 1850000000000008378, 'khach.0366@example.com', 'ACTIVE', 'Phạm Văn Vinh', '0834453786', 'CUSTOMER', '2025-10-23 12:25:53', '2025-10-23 12:25:53' UNION ALL
    SELECT 1850000000000008379, 'khach.0367@example.com', 'ACTIVE', 'Trần Khánh Dung', '0844462923', 'CUSTOMER', '2025-10-20 04:14:34', '2025-10-20 04:14:34' UNION ALL
    SELECT 1850000000000008380, 'khach.0368@example.com', 'ACTIVE', 'Hoàng Đức Khánh', '0854472060', 'CUSTOMER', '2025-10-20 06:24:42', '2025-10-20 06:24:42' UNION ALL
    SELECT 1850000000000008381, 'khach.0369@example.com', 'ACTIVE', 'Phan Bảo Hiền', '0864481197', 'CUSTOMER', '2025-10-24 17:10:55', '2025-10-24 17:10:55' UNION ALL
    SELECT 1850000000000008382, 'khach.0370@example.com', 'ACTIVE', 'Lý Hữu Hải', '0884490334', 'CUSTOMER', '2025-10-26 23:16:25', '2025-10-26 23:16:25' UNION ALL
    SELECT 1850000000000008383, 'khach.0371@example.com', 'ACTIVE', 'Lý Thị Thủy', '0894499471', 'CUSTOMER', '2025-10-26 08:22:28', '2025-10-26 08:22:28' UNION ALL
    SELECT 1850000000000008384, 'khach.0372@example.com', 'ACTIVE', 'Nguyễn Tuấn Phong', '0904508608', 'CUSTOMER', '2025-10-27 19:54:11', '2025-10-27 19:54:11' UNION ALL
    SELECT 1850000000000008385, 'khach.0373@example.com', 'ACTIVE', 'Trịnh Thùy Diệp', '0914517745', 'CUSTOMER', '2025-10-23 07:01:43', '2025-10-23 07:01:43' UNION ALL
    SELECT 1850000000000008386, 'khach.0374@example.com', 'ACTIVE', 'Vũ Anh Phúc', '0934526882', 'CUSTOMER', '2025-10-28 14:51:16', '2025-10-28 14:51:16' UNION ALL
    SELECT 1850000000000008387, 'khach.0375@example.com', 'ACTIVE', 'Mai Gia Thu', '0944536019', 'CUSTOMER', '2025-10-29 15:54:21', '2025-10-29 15:54:21' UNION ALL
    SELECT 1850000000000008388, 'khach.0376@example.com', 'ACTIVE', 'Võ Thanh Thành', '0964545156', 'CUSTOMER', '2025-10-26 04:17:01', '2025-10-26 04:17:01' UNION ALL
    SELECT 1850000000000008389, 'khach.0377@example.com', 'ACTIVE', 'Dương Khánh Ngân', '0974554293', 'CUSTOMER', '2025-10-30 01:50:24', '2025-10-30 01:50:24' UNION ALL
    SELECT 1850000000000008390, 'khach.0378@example.com', 'ACTIVE', 'Phan Minh Khang', '0984563430', 'CUSTOMER', '2025-10-31 20:25:22', '2025-10-31 20:25:22' UNION ALL
    SELECT 1850000000000008391, 'khach.0379@example.com', 'ACTIVE', 'Trần Thùy Thủy', '0324572567', 'CUSTOMER', '2025-10-31 03:28:09', '2025-10-31 03:28:09' UNION ALL
    SELECT 1850000000000008392, 'khach.0380@example.com', 'ACTIVE', 'Dương Đức Nhật', '0334581704', 'CUSTOMER', '2025-10-29 05:45:44', '2025-10-29 05:45:44' UNION ALL
    SELECT 1850000000000008393, 'khach.0381@example.com', 'ACTIVE', 'Đỗ Bảo Nhung', '0354590841', 'CUSTOMER', '2025-11-03 16:53:43', '2025-11-03 16:53:43' UNION ALL
    SELECT 1850000000000008394, 'khach.0382@example.com', 'ACTIVE', 'Bùi Tuấn Khang', '0364599978', 'CUSTOMER', '2025-11-03 08:49:57', '2025-11-03 08:49:57' UNION ALL
    SELECT 1850000000000008395, 'khach.0383@example.com', 'ACTIVE', 'Dương Hồng Hà', '0384609115', 'CUSTOMER', '2025-11-03 07:58:30', '2025-11-03 07:58:30' UNION ALL
    SELECT 1850000000000008396, 'khach.0384@example.com', 'ACTIVE', 'Dương Hoàng Minh', '0394618252', 'CUSTOMER', '2025-11-03 06:44:02', '2025-11-03 06:44:02' UNION ALL
    SELECT 1850000000000008397, 'khach.0385@example.com', 'ACTIVE', 'Trần Thu Trang', '0704627389', 'CUSTOMER', '2025-11-06 19:35:07', '2025-11-06 19:35:07' UNION ALL
    SELECT 1850000000000008398, 'khach.0386@example.com', 'ACTIVE', 'Phan Tuấn Việt', '0774636526', 'CUSTOMER', '2025-11-08 02:08:15', '2025-11-08 02:08:15' UNION ALL
    SELECT 1850000000000008399, 'khach.0387@example.com', 'ACTIVE', 'Hồ Minh Dung', '0794645663', 'CUSTOMER', '2025-11-05 15:27:58', '2025-11-05 15:27:58' UNION ALL
    SELECT 1850000000000008400, 'khach.0388@example.com', 'ACTIVE', 'Lý Đức Khánh', '0814654800', 'CUSTOMER', '2025-11-04 20:50:02', '2025-11-04 20:50:02' UNION ALL
    SELECT 1850000000000008401, 'khach.0389@example.com', 'ACTIVE', 'Đặng Gia Nhung', '0824663937', 'CUSTOMER', '2025-11-11 04:46:03', '2025-11-11 04:46:03' UNION ALL
    SELECT 1850000000000008402, 'khach.0390@example.com', 'ACTIVE', 'Vũ Quốc Sơn', '0834673074', 'CUSTOMER', '2025-11-10 09:26:33', '2025-11-10 09:26:33' UNION ALL
    SELECT 1850000000000008403, 'khach.0391@example.com', 'ACTIVE', 'Hoàng Bảo Nhi', '0844682211', 'CUSTOMER', '2025-11-06 20:14:52', '2025-11-06 20:14:52' UNION ALL
    SELECT 1850000000000008404, 'khach.0392@example.com', 'ACTIVE', 'Bùi Anh Minh', '0854691348', 'CUSTOMER', '2025-11-10 07:49:30', '2025-11-10 07:49:30' UNION ALL
    SELECT 1850000000000008405, 'khach.0393@example.com', 'ACTIVE', 'Tô Thu Nhi', '0864700485', 'CUSTOMER', '2025-11-08 11:24:27', '2025-11-08 11:24:27' UNION ALL
    SELECT 1850000000000008406, 'khach.0394@example.com', 'ACTIVE', 'Trịnh Anh Đạt', '0884709622', 'CUSTOMER', '2025-11-14 18:27:58', '2025-11-14 18:27:58' UNION ALL
    SELECT 1850000000000008407, 'khach.0395@example.com', 'ACTIVE', 'Phan Phương Quỳnh', '0894718759', 'CUSTOMER', '2025-11-10 09:53:12', '2025-11-10 09:53:12' UNION ALL
    SELECT 1850000000000008408, 'khach.0396@example.com', 'ACTIVE', 'Phan Bảo Minh', '0904727896', 'CUSTOMER', '2025-11-15 05:42:19', '2025-11-15 05:42:19' UNION ALL
    SELECT 1850000000000008409, 'khach.0397@example.com', 'ACTIVE', 'Dương Thanh My', '0914737033', 'CUSTOMER', '2025-11-15 09:53:00', '2025-11-15 09:53:00' UNION ALL
    SELECT 1850000000000008410, 'khach.0398@example.com', 'ACTIVE', 'Dương Quốc Toàn', '0934746170', 'CUSTOMER', '2025-11-16 06:09:50', '2025-11-16 06:09:50' UNION ALL
    SELECT 1850000000000008411, 'khach.0399@example.com', 'ACTIVE', 'Đặng Gia Thủy', '0944755307', 'CUSTOMER', '2025-11-14 15:01:38', '2025-11-14 15:01:38' UNION ALL
    SELECT 1850000000000008412, 'khach.0400@example.com', 'ACTIVE', 'Võ Đức Bảo', '0964764444', 'CUSTOMER', '2025-11-19 11:42:17', '2025-11-19 11:42:17'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 6: Khách hàng (1850000000000008413..1850000000000008512) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008413, 'khach.0401@example.com', 'ACTIVE', 'Vũ Thu Mai', '0974773581', 'CUSTOMER', '2025-11-15 17:58:32', '2025-11-15 17:58:32' UNION ALL
    SELECT 1850000000000008414, 'khach.0402@example.com', 'ACTIVE', 'Vũ Bảo Hải', '0984782718', 'CUSTOMER', '2025-11-18 01:35:40', '2025-11-18 01:35:40' UNION ALL
    SELECT 1850000000000008415, 'khach.0403@example.com', 'ACTIVE', 'Nguyễn Thu Hoa', '0324791855', 'CUSTOMER', '2025-11-20 09:08:01', '2025-11-20 09:08:01' UNION ALL
    SELECT 1850000000000008416, 'khach.0404@example.com', 'ACTIVE', 'Nguyễn Hữu Huy', '0334800992', 'CUSTOMER', '2025-11-19 13:08:53', '2025-11-19 13:08:53' UNION ALL
    SELECT 1850000000000008417, 'khach.0405@example.com', 'ACTIVE', 'Trần Mỹ Hương', '0354810129', 'CUSTOMER', '2025-11-18 15:07:26', '2025-11-18 15:07:26' UNION ALL
    SELECT 1850000000000008418, 'khach.0406@example.com', 'ACTIVE', 'Phạm Hữu Anh', '0364819266', 'CUSTOMER', '2025-11-20 02:02:28', '2025-11-20 02:02:28' UNION ALL
    SELECT 1850000000000008419, 'khach.0407@example.com', 'ACTIVE', 'Tô Mỹ Ngân', '0384828403', 'CUSTOMER', '2025-11-20 02:39:36', '2025-11-20 02:39:36' UNION ALL
    SELECT 1850000000000008420, 'khach.0408@example.com', 'ACTIVE', 'Lê Tuấn Thịnh', '0394837540', 'CUSTOMER', '2025-11-21 22:32:48', '2025-11-21 22:32:48' UNION ALL
    SELECT 1850000000000008421, 'khach.0409@example.com', 'ACTIVE', 'Đinh Thị Giang', '0704846677', 'CUSTOMER', '2025-11-22 19:01:41', '2025-11-22 19:01:41' UNION ALL
    SELECT 1850000000000008422, 'khach.0410@example.com', 'ACTIVE', 'Hoàng Gia Tài', '0774855814', 'CUSTOMER', '2025-11-22 15:40:14', '2025-11-22 15:40:14' UNION ALL
    SELECT 1850000000000008423, 'khach.0411@example.com', 'ACTIVE', 'Nguyễn Thanh Oanh', '0794864951', 'CUSTOMER', '2025-11-24 01:27:20', '2025-11-24 01:27:20' UNION ALL
    SELECT 1850000000000008424, 'khach.0412@example.com', 'ACTIVE', 'Dương Văn Thắng', '0814874088', 'CUSTOMER', '2025-11-30 13:50:14', '2025-11-30 13:50:14' UNION ALL
    SELECT 1850000000000008425, 'khach.0413@example.com', 'ACTIVE', 'Trịnh Hồng Oanh', '0824883225', 'CUSTOMER', '2025-11-27 03:39:23', '2025-11-27 03:39:23' UNION ALL
    SELECT 1850000000000008426, 'khach.0414@example.com', 'ACTIVE', 'Huỳnh Hoàng Long', '0834892362', 'CUSTOMER', '2025-12-02 03:38:52', '2025-12-02 03:38:52' UNION ALL
    SELECT 1850000000000008427, 'khach.0415@example.com', 'ACTIVE', 'Tô Minh Hạnh', '0844901499', 'CUSTOMER', '2025-11-28 14:55:39', '2025-11-28 14:55:39' UNION ALL
    SELECT 1850000000000008428, 'khach.0416@example.com', 'ACTIVE', 'Trịnh Hoàng Hiếu', '0854910636', 'CUSTOMER', '2025-12-02 15:25:04', '2025-12-02 15:25:04' UNION ALL
    SELECT 1850000000000008429, 'khach.0417@example.com', 'ACTIVE', 'Đỗ Khánh Nhi', '0864919773', 'CUSTOMER', '2025-11-30 04:50:15', '2025-11-30 04:50:15' UNION ALL
    SELECT 1850000000000008430, 'khach.0418@example.com', 'ACTIVE', 'Đinh Thanh Phúc', '0884928910', 'CUSTOMER', '2025-12-03 00:13:06', '2025-12-03 00:13:06' UNION ALL
    SELECT 1850000000000008431, 'khach.0419@example.com', 'ACTIVE', 'Huỳnh Khánh Lan', '0894938047', 'CUSTOMER', '2025-12-03 22:00:00', '2025-12-03 22:00:00' UNION ALL
    SELECT 1850000000000008432, 'khach.0420@example.com', 'ACTIVE', 'Hồ Tuấn Sơn', '0904947184', 'CUSTOMER', '2025-12-03 22:00:00', '2025-12-03 22:00:00' UNION ALL
    SELECT 1850000000000008433, 'khach.0421@example.com', 'ACTIVE', 'Tô Mỹ Thảo', '0914956321', 'CUSTOMER', '2025-12-06 03:59:48', '2025-12-06 03:59:48' UNION ALL
    SELECT 1850000000000008434, 'khach.0422@example.com', 'ACTIVE', 'Vũ Hữu Huy', '0934965458', 'CUSTOMER', '2025-12-07 10:25:00', '2025-12-07 10:25:00' UNION ALL
    SELECT 1850000000000008435, 'khach.0423@example.com', 'ACTIVE', 'Phạm Thu Anh', '0944974595', 'CUSTOMER', '2025-12-04 07:00:00', '2025-12-04 07:00:00' UNION ALL
    SELECT 1850000000000008436, 'khach.0424@example.com', 'ACTIVE', 'Hoàng Đức Anh', '0964983732', 'CUSTOMER', '2025-12-08 09:08:06', '2025-12-08 09:08:06' UNION ALL
    SELECT 1850000000000008437, 'khach.0425@example.com', 'ACTIVE', 'Nguyễn Phương Quỳnh', '0974992869', 'CUSTOMER', '2025-12-12 06:28:31', '2025-12-12 06:28:31' UNION ALL
    SELECT 1850000000000008438, 'khach.0426@example.com', 'ACTIVE', 'Bùi Anh Toàn', '0985002006', 'CUSTOMER', '2025-12-11 07:50:54', '2025-12-11 07:50:54' UNION ALL
    SELECT 1850000000000008439, 'khach.0427@example.com', 'ACTIVE', 'Lê Gia An', '0325011143', 'CUSTOMER', '2025-12-10 09:00:36', '2025-12-10 09:00:36' UNION ALL
    SELECT 1850000000000008440, 'khach.0428@example.com', 'ACTIVE', 'Hồ Thanh Khánh', '0335020280', 'CUSTOMER', '2025-12-15 20:59:43', '2025-12-15 20:59:43' UNION ALL
    SELECT 1850000000000008441, 'khach.0429@example.com', 'ACTIVE', 'Trịnh Khánh Mai', '0355029417', 'CUSTOMER', '2025-12-12 05:46:15', '2025-12-12 05:46:15' UNION ALL
    SELECT 1850000000000008442, 'khach.0430@example.com', 'ACTIVE', 'Huỳnh Bảo Tùng', '0365038554', 'CUSTOMER', '2025-12-13 13:18:05', '2025-12-13 13:18:05' UNION ALL
    SELECT 1850000000000008443, 'khach.0431@example.com', 'ACTIVE', 'Hoàng Khánh Ngọc', '0385047691', 'CUSTOMER', '2025-12-18 04:02:30', '2025-12-18 04:02:30' UNION ALL
    SELECT 1850000000000008444, 'khach.0432@example.com', 'ACTIVE', 'Đỗ Hữu Huy', '0395056828', 'CUSTOMER', '2025-12-20 02:20:37', '2025-12-20 02:20:37' UNION ALL
    SELECT 1850000000000008445, 'khach.0433@example.com', 'ACTIVE', 'Hoàng Hồng Vy', '0705065965', 'CUSTOMER', '2025-12-19 16:49:57', '2025-12-19 16:49:57' UNION ALL
    SELECT 1850000000000008446, 'khach.0434@example.com', 'ACTIVE', 'Đỗ Quang Khang', '0775075102', 'CUSTOMER', '2025-12-17 17:43:05', '2025-12-17 17:43:05' UNION ALL
    SELECT 1850000000000008447, 'khach.0435@example.com', 'ACTIVE', 'Đinh Phương Tuyết', '0795084239', 'CUSTOMER', '2025-12-21 15:13:23', '2025-12-21 15:13:23' UNION ALL
    SELECT 1850000000000008448, 'khach.0436@example.com', 'ACTIVE', 'Đinh Thanh Vinh', '0815093376', 'CUSTOMER', '2025-12-25 22:31:10', '2025-12-25 22:31:10' UNION ALL
    SELECT 1850000000000008449, 'khach.0437@example.com', 'ACTIVE', 'Huỳnh Khánh Uyên', '0825102513', 'CUSTOMER', '2025-12-23 18:55:10', '2025-12-23 18:55:10' UNION ALL
    SELECT 1850000000000008450, 'khach.0438@example.com', 'ACTIVE', 'Vũ Thanh Nam', '0835111650', 'CUSTOMER', '2025-12-25 07:49:35', '2025-12-25 07:49:35' UNION ALL
    SELECT 1850000000000008451, 'khach.0439@example.com', 'ACTIVE', 'Trịnh Ngọc Nhung', '0845120787', 'CUSTOMER', '2025-12-28 09:35:30', '2025-12-28 09:35:30' UNION ALL
    SELECT 1850000000000008452, 'khach.0440@example.com', 'ACTIVE', 'Vũ Văn Hải', '0855129924', 'CUSTOMER', '2025-12-28 01:38:01', '2025-12-28 01:38:01' UNION ALL
    SELECT 1850000000000008453, 'khach.0441@example.com', 'ACTIVE', 'Nguyễn Minh Hiền', '0865139061', 'CUSTOMER', '2025-12-26 15:05:54', '2025-12-26 15:05:54' UNION ALL
    SELECT 1850000000000008454, 'khach.0442@example.com', 'ACTIVE', 'Hoàng Minh Nghĩa', '0885148198', 'CUSTOMER', '2026-01-03 06:36:27', '2026-01-03 06:36:27' UNION ALL
    SELECT 1850000000000008455, 'khach.0443@example.com', 'ACTIVE', 'Bùi Minh Hương', '0895157335', 'CUSTOMER', '2025-12-30 14:35:20', '2025-12-30 14:35:20' UNION ALL
    SELECT 1850000000000008456, 'khach.0444@example.com', 'ACTIVE', 'Lê Tuấn Dũng', '0905166472', 'CUSTOMER', '2025-12-31 14:32:19', '2025-12-31 14:32:19' UNION ALL
    SELECT 1850000000000008457, 'khach.0445@example.com', 'ACTIVE', 'Ngô Minh Tuyết', '0915175609', 'CUSTOMER', '2026-01-01 13:14:46', '2026-01-01 13:14:46' UNION ALL
    SELECT 1850000000000008458, 'khach.0446@example.com', 'ACTIVE', 'Vũ Đức Nam', '0935184746', 'CUSTOMER', '2026-01-03 12:26:15', '2026-01-03 12:26:15' UNION ALL
    SELECT 1850000000000008459, 'khach.0447@example.com', 'ACTIVE', 'Đỗ Khánh Hoa', '0945193883', 'CUSTOMER', '2026-01-07 23:51:40', '2026-01-07 23:51:40' UNION ALL
    SELECT 1850000000000008460, 'khach.0448@example.com', 'ACTIVE', 'Mai Hữu Nhật', '0965203020', 'CUSTOMER', '2026-01-08 02:26:11', '2026-01-08 02:26:11' UNION ALL
    SELECT 1850000000000008461, 'khach.0449@example.com', 'ACTIVE', 'Vũ Phương Vy', '0975212157', 'CUSTOMER', '2026-01-10 10:40:22', '2026-01-10 10:40:22' UNION ALL
    SELECT 1850000000000008462, 'khach.0450@example.com', 'ACTIVE', 'Dương Tuấn Huy', '0985221294', 'CUSTOMER', '2026-01-10 03:05:36', '2026-01-10 03:05:36' UNION ALL
    SELECT 1850000000000008463, 'khach.0451@example.com', 'ACTIVE', 'Trịnh Minh Hiền', '0325230431', 'CUSTOMER', '2026-01-12 07:09:38', '2026-01-12 07:09:38' UNION ALL
    SELECT 1850000000000008464, 'khach.0452@example.com', 'ACTIVE', 'Đặng Bảo Khoa', '0335239568', 'CUSTOMER', '2026-01-13 00:28:48', '2026-01-13 00:28:48' UNION ALL
    SELECT 1850000000000008465, 'khach.0453@example.com', 'ACTIVE', 'Phạm Khánh Lan', '0355248705', 'CUSTOMER', '2026-01-12 10:52:01', '2026-01-12 10:52:01' UNION ALL
    SELECT 1850000000000008466, 'khach.0454@example.com', 'ACTIVE', 'Đinh Hoàng Trung', '0365257842', 'CUSTOMER', '2026-01-14 19:50:15', '2026-01-14 19:50:15' UNION ALL
    SELECT 1850000000000008467, 'khach.0455@example.com', 'ACTIVE', 'Phan Phương Hà', '0385266979', 'CUSTOMER', '2026-01-19 10:53:13', '2026-01-19 10:53:13' UNION ALL
    SELECT 1850000000000008468, 'khach.0456@example.com', 'ACTIVE', 'Ngô Hữu Nam', '0395276116', 'CUSTOMER', '2026-01-15 22:02:17', '2026-01-15 22:02:17' UNION ALL
    SELECT 1850000000000008469, 'khach.0457@example.com', 'ACTIVE', 'Phan Minh Thủy', '0705285253', 'CUSTOMER', '2026-01-16 20:32:28', '2026-01-16 20:32:28' UNION ALL
    SELECT 1850000000000008470, 'khach.0458@example.com', 'ACTIVE', 'Lý Hữu Toàn', '0775294390', 'CUSTOMER', '2026-01-21 14:49:39', '2026-01-21 14:49:39' UNION ALL
    SELECT 1850000000000008471, 'khach.0459@example.com', 'ACTIVE', 'Nguyễn Ngọc Ly', '0795303527', 'CUSTOMER', '2026-01-19 19:10:43', '2026-01-19 19:10:43' UNION ALL
    SELECT 1850000000000008472, 'khach.0460@example.com', 'ACTIVE', 'Ngô Hoàng Hải', '0815312664', 'CUSTOMER', '2026-01-23 08:02:20', '2026-01-23 08:02:20' UNION ALL
    SELECT 1850000000000008473, 'khach.0461@example.com', 'ACTIVE', 'Tô Thanh An', '0825321801', 'CUSTOMER', '2026-01-25 19:01:24', '2026-01-25 19:01:24' UNION ALL
    SELECT 1850000000000008474, 'khach.0462@example.com', 'ACTIVE', 'Trịnh Hữu Minh', '0835330938', 'CUSTOMER', '2026-01-24 21:05:18', '2026-01-24 21:05:18' UNION ALL
    SELECT 1850000000000008475, 'khach.0463@example.com', 'ACTIVE', 'Mai Thanh Ly', '0845340075', 'CUSTOMER', '2026-01-27 01:11:58', '2026-01-27 01:11:58' UNION ALL
    SELECT 1850000000000008476, 'khach.0464@example.com', 'ACTIVE', 'Dương Minh Thành', '0855349212', 'CUSTOMER', '2026-01-27 16:20:59', '2026-01-27 16:20:59' UNION ALL
    SELECT 1850000000000008477, 'khach.0465@example.com', 'ACTIVE', 'Bùi Khánh Dung', '0865358349', 'CUSTOMER', '2026-02-01 18:47:20', '2026-02-01 18:47:20' UNION ALL
    SELECT 1850000000000008478, 'khach.0466@example.com', 'ACTIVE', 'Đặng Bảo Nghĩa', '0885367486', 'CUSTOMER', '2026-02-03 04:54:17', '2026-02-03 04:54:17' UNION ALL
    SELECT 1850000000000008479, 'khach.0467@example.com', 'ACTIVE', 'Bùi Minh Lan', '0895376623', 'CUSTOMER', '2026-01-31 15:10:39', '2026-01-31 15:10:39' UNION ALL
    SELECT 1850000000000008480, 'khach.0468@example.com', 'ACTIVE', 'Phạm Minh Nam', '0905385760', 'CUSTOMER', '2026-02-01 11:17:50', '2026-02-01 11:17:50' UNION ALL
    SELECT 1850000000000008481, 'khach.0469@example.com', 'ACTIVE', 'Trần Hồng Hoa', '0915394897', 'CUSTOMER', '2026-02-01 21:35:58', '2026-02-01 21:35:58' UNION ALL
    SELECT 1850000000000008482, 'khach.0470@example.com', 'ACTIVE', 'Đặng Gia Dũng', '0935404034', 'CUSTOMER', '2026-02-02 10:27:08', '2026-02-02 10:27:08' UNION ALL
    SELECT 1850000000000008483, 'khach.0471@example.com', 'ACTIVE', 'Hoàng Thu Thủy', '0945413171', 'CUSTOMER', '2026-02-06 17:43:45', '2026-02-06 17:43:45' UNION ALL
    SELECT 1850000000000008484, 'khach.0472@example.com', 'ACTIVE', 'Phan Hoàng Anh', '0965422308', 'CUSTOMER', '2026-02-07 01:51:11', '2026-02-07 01:51:11' UNION ALL
    SELECT 1850000000000008485, 'khach.0473@example.com', 'ACTIVE', 'Trần Thu Hương', '0975431445', 'CUSTOMER', '2026-02-10 16:38:18', '2026-02-10 16:38:18' UNION ALL
    SELECT 1850000000000008486, 'khach.0474@example.com', 'ACTIVE', 'Trần Minh Quân', '0985440582', 'CUSTOMER', '2026-02-13 01:47:01', '2026-02-13 01:47:01' UNION ALL
    SELECT 1850000000000008487, 'khach.0475@example.com', 'ACTIVE', 'Nguyễn Bảo Oanh', '0325449719', 'CUSTOMER', '2026-02-10 13:24:16', '2026-02-10 13:24:16' UNION ALL
    SELECT 1850000000000008488, 'khach.0476@example.com', 'ACTIVE', 'Ngô Đức Khoa', '0335458856', 'CUSTOMER', '2026-02-10 07:31:10', '2026-02-10 07:31:10' UNION ALL
    SELECT 1850000000000008489, 'khach.0477@example.com', 'ACTIVE', 'Trịnh Thanh My', '0355467993', 'CUSTOMER', '2026-02-15 11:02:16', '2026-02-15 11:02:16' UNION ALL
    SELECT 1850000000000008490, 'khach.0478@example.com', 'ACTIVE', 'Nguyễn Quang Tuấn', '0365477130', 'CUSTOMER', '2026-02-18 09:16:43', '2026-02-18 09:16:43' UNION ALL
    SELECT 1850000000000008491, 'khach.0479@example.com', 'ACTIVE', 'Dương Ngọc Hân', '0385486267', 'CUSTOMER', '2026-02-15 05:35:41', '2026-02-15 05:35:41' UNION ALL
    SELECT 1850000000000008492, 'khach.0480@example.com', 'ACTIVE', 'Ngô Quang Hiếu', '0395495404', 'CUSTOMER', '2026-02-20 21:05:00', '2026-02-20 21:05:00' UNION ALL
    SELECT 1850000000000008493, 'khach.0481@example.com', 'ACTIVE', 'Trần Khánh Nhung', '0705504541', 'CUSTOMER', '2026-02-17 12:53:27', '2026-02-17 12:53:27' UNION ALL
    SELECT 1850000000000008494, 'khach.0482@example.com', 'ACTIVE', 'Tô Bảo Thịnh', '0775513678', 'CUSTOMER', '2026-02-21 22:39:09', '2026-02-21 22:39:09' UNION ALL
    SELECT 1850000000000008495, 'khach.0483@example.com', 'ACTIVE', 'Phạm Mỹ Bình', '0795522815', 'CUSTOMER', '2026-02-23 20:32:57', '2026-02-23 20:32:57' UNION ALL
    SELECT 1850000000000008496, 'khach.0484@example.com', 'ACTIVE', 'Đinh Bảo Sơn', '0815531952', 'CUSTOMER', '2026-02-25 06:17:24', '2026-02-25 06:17:24' UNION ALL
    SELECT 1850000000000008497, 'khach.0485@example.com', 'ACTIVE', 'Vũ Phương An', '0825541089', 'CUSTOMER', '2026-02-23 02:52:17', '2026-02-23 02:52:17' UNION ALL
    SELECT 1850000000000008498, 'khach.0486@example.com', 'ACTIVE', 'Bùi Bảo Nghĩa', '0835550226', 'CUSTOMER', '2026-02-24 11:42:42', '2026-02-24 11:42:42' UNION ALL
    SELECT 1850000000000008499, 'khach.0487@example.com', 'ACTIVE', 'Võ Phương Tuyết', '0845559363', 'CUSTOMER', '2026-02-27 15:16:11', '2026-02-27 15:16:11' UNION ALL
    SELECT 1850000000000008500, 'khach.0488@example.com', 'ACTIVE', 'Mai Gia Minh', '0855568500', 'CUSTOMER', '2026-03-01 01:25:40', '2026-03-01 01:25:40' UNION ALL
    SELECT 1850000000000008501, 'khach.0489@example.com', 'ACTIVE', 'Bùi Bảo Linh', '0865577637', 'CUSTOMER', '2026-02-28 22:41:13', '2026-02-28 22:41:13' UNION ALL
    SELECT 1850000000000008502, 'khach.0490@example.com', 'ACTIVE', 'Phạm Tuấn Hiếu', '0885586774', 'CUSTOMER', '2026-03-04 17:41:20', '2026-03-04 17:41:20' UNION ALL
    SELECT 1850000000000008503, 'khach.0491@example.com', 'ACTIVE', 'Phan Khánh Tuyết', '0895595911', 'CUSTOMER', '2026-03-03 22:39:44', '2026-03-03 22:39:44' UNION ALL
    SELECT 1850000000000008504, 'khach.0492@example.com', 'ACTIVE', 'Đỗ Anh Huy', '0905605048', 'CUSTOMER', '2026-03-06 10:01:49', '2026-03-06 10:01:49' UNION ALL
    SELECT 1850000000000008505, 'khach.0493@example.com', 'ACTIVE', 'Trần Thu Bình', '0915614185', 'CUSTOMER', '2026-03-07 14:17:57', '2026-03-07 14:17:57' UNION ALL
    SELECT 1850000000000008506, 'khach.0494@example.com', 'ACTIVE', 'Lý Thanh Bảo', '0935623322', 'CUSTOMER', '2026-03-10 03:43:40', '2026-03-10 03:43:40' UNION ALL
    SELECT 1850000000000008507, 'khach.0495@example.com', 'ACTIVE', 'Đinh Thu Thủy', '0945632459', 'CUSTOMER', '2026-03-09 11:46:35', '2026-03-09 11:46:35' UNION ALL
    SELECT 1850000000000008508, 'khach.0496@example.com', 'ACTIVE', 'Hoàng Đức Nghĩa', '0965641596', 'CUSTOMER', '2026-03-08 15:45:42', '2026-03-08 15:45:42' UNION ALL
    SELECT 1850000000000008509, 'khach.0497@example.com', 'ACTIVE', 'Trịnh Thị Linh', '0975650733', 'CUSTOMER', '2026-03-10 21:08:37', '2026-03-10 21:08:37' UNION ALL
    SELECT 1850000000000008510, 'khach.0498@example.com', 'ACTIVE', 'Phan Hoàng Huy', '0985659870', 'CUSTOMER', '2026-03-12 08:32:32', '2026-03-12 08:32:32' UNION ALL
    SELECT 1850000000000008511, 'khach.0499@example.com', 'ACTIVE', 'Vũ Bảo Dung', '0325669007', 'CUSTOMER', '2026-03-11 10:01:31', '2026-03-11 10:01:31' UNION ALL
    SELECT 1850000000000008512, 'khach.0500@example.com', 'ACTIVE', 'Mai Quốc Bảo', '0335678144', 'CUSTOMER', '2026-03-16 10:33:47', '2026-03-16 10:33:47'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 7: Khách hàng (1850000000000008513..1850000000000008612) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008513, 'khach.0501@example.com', 'ACTIVE', 'Ngô Minh Yến', '0355687281', 'CUSTOMER', '2026-03-16 08:35:18', '2026-03-16 08:35:18' UNION ALL
    SELECT 1850000000000008514, 'khach.0502@example.com', 'ACTIVE', 'Tô Tuấn Dũng', '0365696418', 'CUSTOMER', '2026-03-16 19:44:13', '2026-03-16 19:44:13' UNION ALL
    SELECT 1850000000000008515, 'khach.0503@example.com', 'ACTIVE', 'Dương Thanh Oanh', '0385705555', 'CUSTOMER', '2026-03-19 00:27:13', '2026-03-19 00:27:13' UNION ALL
    SELECT 1850000000000008516, 'khach.0504@example.com', 'ACTIVE', 'Dương Bảo Thịnh', '0395714692', 'CUSTOMER', '2026-03-23 16:31:23', '2026-03-23 16:31:23' UNION ALL
    SELECT 1850000000000008517, 'khach.0505@example.com', 'ACTIVE', 'Ngô Gia My', '0705723829', 'CUSTOMER', '2026-03-22 14:04:51', '2026-03-22 14:04:51' UNION ALL
    SELECT 1850000000000008518, 'khach.0506@example.com', 'ACTIVE', 'Hoàng Tuấn Hải', '0775732966', 'CUSTOMER', '2026-03-24 00:51:34', '2026-03-24 00:51:34' UNION ALL
    SELECT 1850000000000008519, 'khach.0507@example.com', 'ACTIVE', 'Phạm Bảo Ngọc', '0795742103', 'CUSTOMER', '2026-03-21 11:37:20', '2026-03-21 11:37:20' UNION ALL
    SELECT 1850000000000008520, 'khach.0508@example.com', 'ACTIVE', 'Đặng Anh Thắng', '0815751240', 'CUSTOMER', '2026-03-22 19:46:11', '2026-03-22 19:46:11' UNION ALL
    SELECT 1850000000000008521, 'khach.0509@example.com', 'ACTIVE', 'Mai Thu Lan', '0825760377', 'CUSTOMER', '2026-03-24 09:21:01', '2026-03-24 09:21:01' UNION ALL
    SELECT 1850000000000008522, 'khach.0510@example.com', 'ACTIVE', 'Trịnh Văn Khang', '0835769514', 'CUSTOMER', '2026-03-27 01:51:11', '2026-03-27 01:51:11' UNION ALL
    SELECT 1850000000000008523, 'khach.0511@example.com', 'ACTIVE', 'Lê Ngọc My', '0845778651', 'CUSTOMER', '2026-03-31 01:18:27', '2026-03-31 01:18:27' UNION ALL
    SELECT 1850000000000008524, 'khach.0512@example.com', 'ACTIVE', 'Huỳnh Quang Nghĩa', '0855787788', 'CUSTOMER', '2026-03-29 08:42:06', '2026-03-29 08:42:06' UNION ALL
    SELECT 1850000000000008525, 'khach.0513@example.com', 'ACTIVE', 'Bùi Thu Tâm', '0865796925', 'CUSTOMER', '2026-03-29 23:36:20', '2026-03-29 23:36:20' UNION ALL
    SELECT 1850000000000008526, 'khach.0514@example.com', 'ACTIVE', 'Tô Bảo Anh', '0885806062', 'CUSTOMER', '2026-04-03 21:49:21', '2026-04-03 21:49:21' UNION ALL
    SELECT 1850000000000008527, 'khach.0515@example.com', 'ACTIVE', 'Hoàng Minh Oanh', '0895815199', 'CUSTOMER', '2026-04-03 16:29:04', '2026-04-03 16:29:04' UNION ALL
    SELECT 1850000000000008528, 'khach.0516@example.com', 'ACTIVE', 'Huỳnh Anh Phúc', '0905824336', 'CUSTOMER', '2026-04-03 07:52:19', '2026-04-03 07:52:19' UNION ALL
    SELECT 1850000000000008529, 'khach.0517@example.com', 'ACTIVE', 'Lê Khánh Vy', '0915833473', 'CUSTOMER', '2026-04-08 08:56:15', '2026-04-08 08:56:15' UNION ALL
    SELECT 1850000000000008530, 'khach.0518@example.com', 'ACTIVE', 'Nguyễn Hoàng Tuấn', '0935842610', 'CUSTOMER', '2026-04-08 08:23:05', '2026-04-08 08:23:05' UNION ALL
    SELECT 1850000000000008531, 'khach.0519@example.com', 'ACTIVE', 'Võ Khánh Bình', '0945851747', 'CUSTOMER', '2026-04-08 14:06:32', '2026-04-08 14:06:32' UNION ALL
    SELECT 1850000000000008532, 'khach.0520@example.com', 'ACTIVE', 'Dương Đức Kiên', '0965860884', 'CUSTOMER', '2026-04-07 04:08:22', '2026-04-07 04:08:22' UNION ALL
    SELECT 1850000000000008533, 'khach.0521@example.com', 'ACTIVE', 'Phan Mỹ Ngân', '0975870021', 'CUSTOMER', '2026-04-11 07:19:41', '2026-04-11 07:19:41' UNION ALL
    SELECT 1850000000000008534, 'khach.0522@example.com', 'ACTIVE', 'Lê Gia Kiên', '0985879158', 'CUSTOMER', '2026-04-13 05:05:45', '2026-04-13 05:05:45' UNION ALL
    SELECT 1850000000000008535, 'khach.0523@example.com', 'ACTIVE', 'Huỳnh Mỹ Ngân', '0325888295', 'CUSTOMER', '2026-04-11 07:45:19', '2026-04-11 07:45:19' UNION ALL
    SELECT 1850000000000008536, 'khach.0524@example.com', 'ACTIVE', 'Dương Quốc Tùng', '0335897432', 'CUSTOMER', '2026-04-12 01:26:55', '2026-04-12 01:26:55' UNION ALL
    SELECT 1850000000000008537, 'khach.0525@example.com', 'ACTIVE', 'Ngô Thu Nhi', '0355906569', 'CUSTOMER', '2026-04-14 08:13:55', '2026-04-14 08:13:55' UNION ALL
    SELECT 1850000000000008538, 'khach.0526@example.com', 'ACTIVE', 'Hoàng Tuấn Lâm', '0365915706', 'CUSTOMER', '2026-04-20 07:53:57', '2026-04-20 07:53:57' UNION ALL
    SELECT 1850000000000008539, 'khach.0527@example.com', 'ACTIVE', 'Trịnh Mỹ Linh', '0385924843', 'CUSTOMER', '2026-04-17 07:31:12', '2026-04-17 07:31:12' UNION ALL
    SELECT 1850000000000008540, 'khach.0528@example.com', 'ACTIVE', 'Trịnh Đức Toàn', '0395933980', 'CUSTOMER', '2026-04-18 22:17:31', '2026-04-18 22:17:31' UNION ALL
    SELECT 1850000000000008541, 'khach.0529@example.com', 'ACTIVE', 'Huỳnh Ngọc Thảo', '0705943117', 'CUSTOMER', '2026-04-19 04:34:26', '2026-04-19 04:34:26' UNION ALL
    SELECT 1850000000000008542, 'khach.0530@example.com', 'ACTIVE', 'Ngô Bảo Sơn', '0775952254', 'CUSTOMER', '2026-04-20 09:14:07', '2026-04-20 09:14:07' UNION ALL
    SELECT 1850000000000008543, 'khach.0531@example.com', 'ACTIVE', 'Huỳnh Gia Lan', '0795961391', 'CUSTOMER', '2026-04-26 14:16:35', '2026-04-26 14:16:35' UNION ALL
    SELECT 1850000000000008544, 'khach.0532@example.com', 'ACTIVE', 'Phan Văn Tùng', '0815970528', 'CUSTOMER', '2026-04-23 02:46:05', '2026-04-23 02:46:05' UNION ALL
    SELECT 1850000000000008545, 'khach.0533@example.com', 'ACTIVE', 'Phạm Khánh Yến', '0825979665', 'CUSTOMER', '2026-04-29 22:58:03', '2026-04-29 22:58:03' UNION ALL
    SELECT 1850000000000008546, 'khach.0534@example.com', 'ACTIVE', 'Võ Hoàng Vinh', '0835988802', 'CUSTOMER', '2026-04-27 04:40:01', '2026-04-27 04:40:01' UNION ALL
    SELECT 1850000000000008547, 'khach.0535@example.com', 'ACTIVE', 'Phan Khánh Ngọc', '0845997939', 'CUSTOMER', '2026-05-01 09:58:12', '2026-05-01 09:58:12' UNION ALL
    SELECT 1850000000000008548, 'khach.0536@example.com', 'ACTIVE', 'Dương Minh Cường', '0856007076', 'CUSTOMER', '2026-05-03 16:17:11', '2026-05-03 16:17:11' UNION ALL
    SELECT 1850000000000008549, 'khach.0537@example.com', 'ACTIVE', 'Tô Thùy Hân', '0866016213', 'CUSTOMER', '2026-05-02 21:59:55', '2026-05-02 21:59:55' UNION ALL
    SELECT 1850000000000008550, 'khach.0538@example.com', 'ACTIVE', 'Võ Hoàng Khánh', '0886025350', 'CUSTOMER', '2026-05-06 03:05:00', '2026-05-06 03:05:00' UNION ALL
    SELECT 1850000000000008551, 'khach.0539@example.com', 'ACTIVE', 'Hồ Ngọc Hương', '0896034487', 'CUSTOMER', '2026-05-02 07:01:10', '2026-05-02 07:01:10' UNION ALL
    SELECT 1850000000000008552, 'khach.0540@example.com', 'ACTIVE', 'Lê Anh Khánh', '0906043624', 'CUSTOMER', '2026-05-08 03:03:10', '2026-05-08 03:03:10' UNION ALL
    SELECT 1850000000000008553, 'khach.0541@example.com', 'ACTIVE', 'Phan Bảo Hiền', '0916052761', 'CUSTOMER', '2026-05-09 07:14:09', '2026-05-09 07:14:09' UNION ALL
    SELECT 1850000000000008554, 'khach.0542@example.com', 'ACTIVE', 'Võ Gia Dũng', '0936061898', 'CUSTOMER', '2026-05-08 12:53:18', '2026-05-08 12:53:18' UNION ALL
    SELECT 1850000000000008555, 'khach.0543@example.com', 'ACTIVE', 'Phạm Bảo Dung', '0946071035', 'CUSTOMER', '2026-05-10 10:34:21', '2026-05-10 10:34:21' UNION ALL
    SELECT 1850000000000008556, 'khach.0544@example.com', 'ACTIVE', 'Nguyễn Gia Trung', '0966080172', 'CUSTOMER', '2026-05-11 03:38:14', '2026-05-11 03:38:14' UNION ALL
    SELECT 1850000000000008557, 'khach.0545@example.com', 'ACTIVE', 'Hồ Thu Thủy', '0976089309', 'CUSTOMER', '2026-05-08 20:20:47', '2026-05-08 20:20:47' UNION ALL
    SELECT 1850000000000008558, 'khach.0546@example.com', 'ACTIVE', 'Đinh Tuấn Bảo', '0986098446', 'CUSTOMER', '2026-05-15 08:58:16', '2026-05-15 08:58:16' UNION ALL
    SELECT 1850000000000008559, 'khach.0547@example.com', 'ACTIVE', 'Đinh Minh Ly', '0326107583', 'CUSTOMER', '2026-05-12 22:43:58', '2026-05-12 22:43:58' UNION ALL
    SELECT 1850000000000008560, 'khach.0548@example.com', 'ACTIVE', 'Trần Tuấn Nhật', '0336116720', 'CUSTOMER', '2026-05-18 16:48:08', '2026-05-18 16:48:08' UNION ALL
    SELECT 1850000000000008561, 'khach.0549@example.com', 'ACTIVE', 'Vũ Khánh Phương', '0356125857', 'CUSTOMER', '2026-05-17 07:26:32', '2026-05-17 07:26:32' UNION ALL
    SELECT 1850000000000008562, 'khach.0550@example.com', 'ACTIVE', 'Trần Thanh Đạt', '0366134994', 'CUSTOMER', '2026-05-17 10:53:29', '2026-05-17 10:53:29' UNION ALL
    SELECT 1850000000000008563, 'khach.0551@example.com', 'ACTIVE', 'Bùi Bảo Bình', '0386144131', 'CUSTOMER', '2026-05-23 01:05:10', '2026-05-23 01:05:10' UNION ALL
    SELECT 1850000000000008564, 'khach.0552@example.com', 'ACTIVE', 'Lê Đức Toàn', '0396153268', 'CUSTOMER', '2026-05-17 17:24:01', '2026-05-17 17:24:01' UNION ALL
    SELECT 1850000000000008565, 'khach.0553@example.com', 'ACTIVE', 'Phan Phương Hoa', '0706162405', 'CUSTOMER', '2026-05-20 23:34:56', '2026-05-20 23:34:56' UNION ALL
    SELECT 1850000000000008566, 'khach.0554@example.com', 'ACTIVE', 'Ngô Minh Huy', '0776171542', 'CUSTOMER', '2026-05-21 01:34:22', '2026-05-21 01:34:22' UNION ALL
    SELECT 1850000000000008567, 'khach.0555@example.com', 'ACTIVE', 'Vũ Hồng Thu', '0796180679', 'CUSTOMER', '2026-05-25 08:38:41', '2026-05-25 08:38:41' UNION ALL
    SELECT 1850000000000008568, 'khach.0556@example.com', 'ACTIVE', 'Lý Gia Nam', '0816189816', 'CUSTOMER', '2026-05-27 04:36:47', '2026-05-27 04:36:47' UNION ALL
    SELECT 1850000000000008569, 'khach.0557@example.com', 'ACTIVE', 'Bùi Ngọc Uyên', '0826198953', 'CUSTOMER', '2026-05-24 13:38:47', '2026-05-24 13:38:47' UNION ALL
    SELECT 1850000000000008570, 'khach.0558@example.com', 'ACTIVE', 'Phan Thanh Quân', '0836208090', 'CUSTOMER', '2026-05-30 12:11:24', '2026-05-30 12:11:24' UNION ALL
    SELECT 1850000000000008571, 'khach.0559@example.com', 'ACTIVE', 'Dương Thanh My', '0846217227', 'CUSTOMER', '2026-05-31 16:54:10', '2026-05-31 16:54:10' UNION ALL
    SELECT 1850000000000008572, 'khach.0560@example.com', 'ACTIVE', 'Tô Gia Huy', '0856226364', 'CUSTOMER', '2026-05-30 04:26:48', '2026-05-30 04:26:48' UNION ALL
    SELECT 1850000000000008573, 'khach.0561@example.com', 'ACTIVE', 'Phan Thùy Vân', '0866235501', 'CUSTOMER', '2026-06-04 10:41:15', '2026-06-04 10:41:15' UNION ALL
    SELECT 1850000000000008574, 'khach.0562@example.com', 'ACTIVE', 'Dương Thanh Việt', '0886244638', 'CUSTOMER', '2026-06-04 03:34:33', '2026-06-04 03:34:33' UNION ALL
    SELECT 1850000000000008575, 'khach.0563@example.com', 'ACTIVE', 'Trịnh Gia Hương', '0896253775', 'CUSTOMER', '2026-06-02 17:43:47', '2026-06-02 17:43:47' UNION ALL
    SELECT 1850000000000008576, 'khach.0564@example.com', 'ACTIVE', 'Phan Minh Khang', '0906262912', 'CUSTOMER', '2026-06-08 14:24:35', '2026-06-08 14:24:35' UNION ALL
    SELECT 1850000000000008577, 'khach.0565@example.com', 'ACTIVE', 'Phạm Thanh Ngọc', '0916272049', 'CUSTOMER', '2026-06-04 16:23:20', '2026-06-04 16:23:20' UNION ALL
    SELECT 1850000000000008578, 'khach.0566@example.com', 'ACTIVE', 'Trần Tuấn Phong', '0936281186', 'CUSTOMER', '2026-06-08 01:29:25', '2026-06-08 01:29:25' UNION ALL
    SELECT 1850000000000008579, 'khach.0567@example.com', 'ACTIVE', 'Nguyễn Minh Vân', '0946290323', 'CUSTOMER', '2026-06-07 16:34:03', '2026-06-07 16:34:03' UNION ALL
    SELECT 1850000000000008580, 'khach.0568@example.com', 'ACTIVE', 'Trần Bảo Lâm', '0966299460', 'CUSTOMER', '2026-06-13 09:27:12', '2026-06-13 09:27:12' UNION ALL
    SELECT 1850000000000008581, 'khach.0569@example.com', 'ACTIVE', 'Lý Gia Oanh', '0976308597', 'CUSTOMER', '2026-06-10 07:04:31', '2026-06-10 07:04:31' UNION ALL
    SELECT 1850000000000008582, 'khach.0570@example.com', 'ACTIVE', 'Ngô Thanh Minh', '0986317734', 'CUSTOMER', '2026-06-14 15:33:55', '2026-06-14 15:33:55' UNION ALL
    SELECT 1850000000000008583, 'khach.0571@example.com', 'ACTIVE', 'Trịnh Bảo Lan', '0326326871', 'CUSTOMER', '2026-06-17 11:17:03', '2026-06-17 11:17:03' UNION ALL
    SELECT 1850000000000008584, 'khach.0572@example.com', 'ACTIVE', 'Đinh Đức Việt', '0336336008', 'CUSTOMER', '2026-06-16 05:44:24', '2026-06-16 05:44:24' UNION ALL
    SELECT 1850000000000008585, 'khach.0573@example.com', 'ACTIVE', 'Ngô Mỹ Mai', '0356345145', 'CUSTOMER', '2026-06-14 02:18:16', '2026-06-14 02:18:16' UNION ALL
    SELECT 1850000000000008586, 'khach.0574@example.com', 'ACTIVE', 'Hồ Bảo Bảo', '0366354282', 'CUSTOMER', '2026-06-17 10:56:06', '2026-06-17 10:56:06' UNION ALL
    SELECT 1850000000000008587, 'khach.0575@example.com', 'ACTIVE', 'Phan Thị Thảo', '0386363419', 'CUSTOMER', '2026-06-19 03:12:36', '2026-06-19 03:12:36' UNION ALL
    SELECT 1850000000000008588, 'khach.0576@example.com', 'ACTIVE', 'Đặng Tuấn Nam', '0396372556', 'CUSTOMER', '2026-06-24 01:31:58', '2026-06-24 01:31:58' UNION ALL
    SELECT 1850000000000008589, 'khach.0577@example.com', 'ACTIVE', 'Tô Thanh Vy', '0706381693', 'CUSTOMER', '2026-06-24 14:01:31', '2026-06-24 14:01:31' UNION ALL
    SELECT 1850000000000008590, 'khach.0578@example.com', 'ACTIVE', 'Huỳnh Thanh Dũng', '0776390830', 'CUSTOMER', '2026-06-21 15:35:06', '2026-06-21 15:35:06' UNION ALL
    SELECT 1850000000000008591, 'khach.0579@example.com', 'ACTIVE', 'Đặng Thanh Giang', '0796399967', 'CUSTOMER', '2026-06-22 05:27:59', '2026-06-22 05:27:59' UNION ALL
    SELECT 1850000000000008592, 'khach.0580@example.com', 'ACTIVE', 'Phạm Thanh Vinh', '0816409104', 'CUSTOMER', '2026-06-26 16:24:02', '2026-06-26 16:24:02' UNION ALL
    SELECT 1850000000000008593, 'khach.0581@example.com', 'ACTIVE', 'Nguyễn Ngọc Phương', '0826418241', 'CUSTOMER', '2026-06-29 20:23:22', '2026-06-29 20:23:22' UNION ALL
    SELECT 1850000000000008594, 'khach.0582@example.com', 'ACTIVE', 'Hoàng Minh Dũng', '0836427378', 'CUSTOMER', '2026-06-30 23:56:38', '2026-06-30 23:56:38' UNION ALL
    SELECT 1850000000000008595, 'khach.0583@example.com', 'ACTIVE', 'Phan Thị Hân', '0846436515', 'CUSTOMER', '2026-06-27 13:01:16', '2026-06-27 13:01:16' UNION ALL
    SELECT 1850000000000008596, 'khach.0584@example.com', 'ACTIVE', 'Lê Anh Long', '0856445652', 'CUSTOMER', '2026-07-03 02:02:39', '2026-07-03 02:02:39' UNION ALL
    SELECT 1850000000000008597, 'khach.0585@example.com', 'ACTIVE', 'Đỗ Thùy Trang', '0866454789', 'CUSTOMER', '2026-06-30 04:14:17', '2026-06-30 04:14:17' UNION ALL
    SELECT 1850000000000008598, 'khach.0586@example.com', 'ACTIVE', 'Trịnh Quang Thành', '0886463926', 'CUSTOMER', '2026-07-02 04:23:32', '2026-07-02 04:23:32' UNION ALL
    SELECT 1850000000000008599, 'khach.0587@example.com', 'ACTIVE', 'Hồ Thu Diệp', '0896473063', 'CUSTOMER', '2026-07-06 06:35:29', '2026-07-06 06:35:29' UNION ALL
    SELECT 1850000000000008600, 'khach.0588@example.com', 'ACTIVE', 'Bùi Gia Thịnh', '0906482200', 'CUSTOMER', '2026-07-06 05:41:07', '2026-07-06 05:41:07' UNION ALL
    SELECT 1850000000000008601, 'khach.0589@example.com', 'ACTIVE', 'Trịnh Bảo Thảo', '0916491337', 'CUSTOMER', '2026-07-09 09:35:23', '2026-07-09 09:35:23' UNION ALL
    SELECT 1850000000000008602, 'khach.0590@example.com', 'ACTIVE', 'Đỗ Tuấn Khang', '0936500474', 'CUSTOMER', '2026-07-08 09:39:17', '2026-07-08 09:39:17' UNION ALL
    SELECT 1850000000000008603, 'khach.0591@example.com', 'ACTIVE', 'Đỗ Khánh Ngân', '0946509611', 'CUSTOMER', '2026-07-12 16:27:01', '2026-07-12 16:27:01' UNION ALL
    SELECT 1850000000000008604, 'khach.0592@example.com', 'ACTIVE', 'Vũ Hoàng Thắng', '0966518748', 'CUSTOMER', '2026-07-08 18:13:38', '2026-07-08 18:13:38' UNION ALL
    SELECT 1850000000000008605, 'khach.0593@example.com', 'ACTIVE', 'Ngô Khánh Vân', '0976527885', 'CUSTOMER', '2026-07-12 17:34:39', '2026-07-12 17:34:39' UNION ALL
    SELECT 1850000000000008606, 'khach.0594@example.com', 'ACTIVE', 'Dương Bảo Việt', '0986537022', 'CUSTOMER', '2026-07-13 23:06:21', '2026-07-13 23:06:21' UNION ALL
    SELECT 1850000000000008607, 'khach.0595@example.com', 'ACTIVE', 'Hồ Bảo Bình', '0326546159', 'CUSTOMER', '2026-07-13 08:10:09', '2026-07-13 08:10:09' UNION ALL
    SELECT 1850000000000008608, 'khach.0596@example.com', 'ACTIVE', 'Ngô Văn Việt', '0336555296', 'CUSTOMER', '2026-07-17 11:00:54', '2026-07-17 11:00:54' UNION ALL
    SELECT 1850000000000008609, 'khach.0597@example.com', 'ACTIVE', 'Hồ Khánh Nhi', '0356564433', 'CUSTOMER', '2026-07-16 12:55:01', '2026-07-16 12:55:01' UNION ALL
    SELECT 1850000000000008610, 'khach.0598@example.com', 'ACTIVE', 'Trần Hữu Tuấn', '0366573570', 'CUSTOMER', '2026-07-15 23:51:26', '2026-07-15 23:51:26' UNION ALL
    SELECT 1850000000000008611, 'khach.0599@example.com', 'ACTIVE', 'Mai Bảo Hân', '0386582707', 'CUSTOMER', '2026-07-20 04:49:58', '2026-07-20 04:49:58' UNION ALL
    SELECT 1850000000000008612, 'khach.0600@example.com', 'ACTIVE', 'Vũ Minh Thịnh', '0396591844', 'CUSTOMER', '2026-07-20 17:07:55', '2026-07-20 17:07:55'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 8: Khách hàng (1850000000000008613..1850000000000008712) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008613, 'khach.0601@example.com', 'ACTIVE', 'Hồ Gia Nhung', '0706600981', 'CUSTOMER', '2026-07-21 02:52:40', '2026-07-21 02:52:40' UNION ALL
    SELECT 1850000000000008614, 'khach.0602@example.com', 'ACTIVE', 'Đinh Anh Hiếu', '0776610118', 'CUSTOMER', '2026-07-21 00:55:10', '2026-07-21 00:55:10' UNION ALL
    SELECT 1850000000000008615, 'khach.0603@example.com', 'ACTIVE', 'Hồ Thu Tuyết', '0796619255', 'CUSTOMER', '2026-07-24 03:10:01', '2026-07-24 03:10:01' UNION ALL
    SELECT 1850000000000008616, 'khach.0604@example.com', 'ACTIVE', 'Mai Quốc Tài', '0816628392', 'CUSTOMER', '2026-07-24 07:36:24', '2026-07-24 07:36:24' UNION ALL
    SELECT 1850000000000008617, 'khach.0605@example.com', 'ACTIVE', 'Võ Thu Tuyết', '0826637529', 'CUSTOMER', '2026-07-24 15:07:19', '2026-07-24 15:07:19' UNION ALL
    SELECT 1850000000000008618, 'khach.0606@example.com', 'ACTIVE', 'Tô Quang Nam', '0836646666', 'CUSTOMER', '2026-07-25 22:43:28', '2026-07-25 22:43:28' UNION ALL
    SELECT 1850000000000008619, 'khach.0607@example.com', 'ACTIVE', 'Mai Thị Vân', '0846655803', 'CUSTOMER', '2026-08-01 00:33:39', '2026-08-01 00:33:39' UNION ALL
    SELECT 1850000000000008620, 'khach.0608@example.com', 'ACTIVE', 'Võ Thanh Đạt', '0856664940', 'CUSTOMER', '2026-08-01 02:11:13', '2026-08-01 02:11:13' UNION ALL
    SELECT 1850000000000008621, 'khach.0609@example.com', 'ACTIVE', 'Đinh Thị Hạnh', '0866674077', 'CUSTOMER', '2026-07-31 18:29:48', '2026-07-31 18:29:48' UNION ALL
    SELECT 1850000000000008622, 'khach.0610@example.com', 'ACTIVE', 'Hồ Quốc Nam', '0886683214', 'CUSTOMER', '2026-07-31 10:06:56', '2026-07-31 10:06:56' UNION ALL
    SELECT 1850000000000008623, 'khach.0611@example.com', 'ACTIVE', 'Mai Thùy Hà', '0896692351', 'CUSTOMER', '2026-08-03 06:01:58', '2026-08-03 06:01:58' UNION ALL
    SELECT 1850000000000008624, 'khach.0612@example.com', 'ACTIVE', 'Bùi Quốc Quân', '0906701488', 'CUSTOMER', '2026-08-04 06:23:30', '2026-08-04 06:23:30' UNION ALL
    SELECT 1850000000000008625, 'khach.0613@example.com', 'ACTIVE', 'Trần Thị Trinh', '0916710625', 'CUSTOMER', '2026-08-09 20:57:21', '2026-08-09 20:57:21' UNION ALL
    SELECT 1850000000000008626, 'khach.0614@example.com', 'ACTIVE', 'Phạm Quang Anh', '0936719762', 'CUSTOMER', '2026-08-06 04:00:16', '2026-08-06 04:00:16' UNION ALL
    SELECT 1850000000000008627, 'khach.0615@example.com', 'ACTIVE', 'Trần Ngọc Linh', '0946728899', 'CUSTOMER', '2026-08-09 14:18:07', '2026-08-09 14:18:07' UNION ALL
    SELECT 1850000000000008628, 'khach.0616@example.com', 'ACTIVE', 'Trần Thanh Hiếu', '0966738036', 'CUSTOMER', '2026-08-13 10:05:24', '2026-08-13 10:05:24' UNION ALL
    SELECT 1850000000000008629, 'khach.0617@example.com', 'ACTIVE', 'Tô Khánh Vy', '0976747173', 'CUSTOMER', '2026-08-10 09:24:28', '2026-08-10 09:24:28' UNION ALL
    SELECT 1850000000000008630, 'khach.0618@example.com', 'ACTIVE', 'Tô Tuấn Lâm', '0986756310', 'CUSTOMER', '2026-08-15 16:13:08', '2026-08-15 16:13:08' UNION ALL
    SELECT 1850000000000008631, 'khach.0619@example.com', 'ACTIVE', 'Hoàng Mỹ Tuyết', '0326765447', 'CUSTOMER', '2026-08-17 04:07:25', '2026-08-17 04:07:25' UNION ALL
    SELECT 1850000000000008632, 'khach.0620@example.com', 'ACTIVE', 'Dương Gia Thịnh', '0336774584', 'CUSTOMER', '2026-08-13 08:53:05', '2026-08-13 08:53:05' UNION ALL
    SELECT 1850000000000008633, 'khach.0621@example.com', 'ACTIVE', 'Phan Gia Tâm', '0356783721', 'CUSTOMER', '2026-08-18 22:21:27', '2026-08-18 22:21:27' UNION ALL
    SELECT 1850000000000008634, 'khach.0622@example.com', 'ACTIVE', 'Phan Thanh Hiếu', '0366792858', 'CUSTOMER', '2026-08-18 22:43:05', '2026-08-18 22:43:05' UNION ALL
    SELECT 1850000000000008635, 'khach.0623@example.com', 'ACTIVE', 'Đặng Gia Hiền', '0386801995', 'CUSTOMER', '2026-08-20 01:23:13', '2026-08-20 01:23:13' UNION ALL
    SELECT 1850000000000008636, 'khach.0624@example.com', 'ACTIVE', 'Lý Thanh Sơn', '0396811132', 'CUSTOMER', '2026-08-19 09:36:28', '2026-08-19 09:36:28' UNION ALL
    SELECT 1850000000000008637, 'khach.0625@example.com', 'ACTIVE', 'Đỗ Thị Bình', '0706820269', 'CUSTOMER', '2026-08-25 13:15:18', '2026-08-25 13:15:18' UNION ALL
    SELECT 1850000000000008638, 'khach.0626@example.com', 'ACTIVE', 'Trịnh Thanh Bảo', '0776829406', 'CUSTOMER', '2026-08-24 22:07:57', '2026-08-24 22:07:57' UNION ALL
    SELECT 1850000000000008639, 'khach.0627@example.com', 'ACTIVE', 'Huỳnh Khánh Châu', '0796838543', 'CUSTOMER', '2026-08-23 18:52:07', '2026-08-23 18:52:07' UNION ALL
    SELECT 1850000000000008640, 'khach.0628@example.com', 'ACTIVE', 'Trần Quốc Vinh', '0816847680', 'CUSTOMER', '2026-08-28 13:59:38', '2026-08-28 13:59:38' UNION ALL
    SELECT 1850000000000008641, 'khach.0629@example.com', 'ACTIVE', 'Tô Bảo Lan', '0826856817', 'CUSTOMER', '2026-08-25 03:52:18', '2026-08-25 03:52:18' UNION ALL
    SELECT 1850000000000008642, 'khach.0630@example.com', 'ACTIVE', 'Trần Bảo Sơn', '0836865954', 'CUSTOMER', '2026-08-29 16:33:21', '2026-08-29 16:33:21' UNION ALL
    SELECT 1850000000000008643, 'khach.0631@example.com', 'ACTIVE', 'Lê Thùy Trang', '0846875091', 'CUSTOMER', '2026-08-29 21:10:24', '2026-08-29 21:10:24' UNION ALL
    SELECT 1850000000000008644, 'khach.0632@example.com', 'ACTIVE', 'Ngô Gia Dũng', '0856884228', 'CUSTOMER', '2026-08-31 20:44:22', '2026-08-31 20:44:22' UNION ALL
    SELECT 1850000000000008645, 'khach.0633@example.com', 'ACTIVE', 'Mai Hồng Linh', '0866893365', 'CUSTOMER', '2026-09-04 20:30:32', '2026-09-04 20:30:32' UNION ALL
    SELECT 1850000000000008646, 'khach.0634@example.com', 'ACTIVE', 'Đinh Thanh Bảo', '0886902502', 'CUSTOMER', '2026-09-01 14:35:12', '2026-09-01 14:35:12' UNION ALL
    SELECT 1850000000000008647, 'khach.0635@example.com', 'ACTIVE', 'Nguyễn Bảo Hiền', '0896911639', 'CUSTOMER', '2026-09-02 04:45:34', '2026-09-02 04:45:34' UNION ALL
    SELECT 1850000000000008648, 'khach.0636@example.com', 'ACTIVE', 'Huỳnh Tuấn Thắng', '0906920776', 'CUSTOMER', '2026-09-06 13:30:48', '2026-09-06 13:30:48' UNION ALL
    SELECT 1850000000000008649, 'khach.0637@example.com', 'ACTIVE', 'Hồ Thị Hà', '0916929913', 'CUSTOMER', '2026-09-04 14:29:07', '2026-09-04 14:29:07' UNION ALL
    SELECT 1850000000000008650, 'khach.0638@example.com', 'ACTIVE', 'Lê Quang Khánh', '0936939050', 'CUSTOMER', '2026-09-06 06:57:31', '2026-09-06 06:57:31' UNION ALL
    SELECT 1850000000000008651, 'khach.0639@example.com', 'ACTIVE', 'Trịnh Ngọc Yến', '0946948187', 'CUSTOMER', '2026-09-10 08:19:56', '2026-09-10 08:19:56' UNION ALL
    SELECT 1850000000000008652, 'khach.0640@example.com', 'ACTIVE', 'Phạm Gia Sơn', '0966957324', 'CUSTOMER', '2026-09-13 21:19:32', '2026-09-13 21:19:32' UNION ALL
    SELECT 1850000000000008653, 'khach.0641@example.com', 'ACTIVE', 'Trần Mỹ Trinh', '0976966461', 'CUSTOMER', '2026-09-12 06:48:02', '2026-09-12 06:48:02' UNION ALL
    SELECT 1850000000000008654, 'khach.0642@example.com', 'ACTIVE', 'Phạm Quang Long', '0986975598', 'CUSTOMER', '2026-09-10 15:08:54', '2026-09-10 15:08:54' UNION ALL
    SELECT 1850000000000008655, 'khach.0643@example.com', 'ACTIVE', 'Trần Hồng Hân', '0326984735', 'CUSTOMER', '2026-09-13 06:35:18', '2026-09-13 06:35:18' UNION ALL
    SELECT 1850000000000008656, 'khach.0644@example.com', 'ACTIVE', 'Phạm Văn Dũng', '0336993872', 'CUSTOMER', '2026-09-15 13:24:19', '2026-09-15 13:24:19' UNION ALL
    SELECT 1850000000000008657, 'khach.0645@example.com', 'ACTIVE', 'Trịnh Hồng Ngọc', '0357003009', 'CUSTOMER', '2026-09-20 01:13:56', '2026-09-20 01:13:56' UNION ALL
    SELECT 1850000000000008658, 'khach.0646@example.com', 'ACTIVE', 'Lê Hoàng Long', '0367012146', 'CUSTOMER', '2026-09-19 10:25:41', '2026-09-19 10:25:41' UNION ALL
    SELECT 1850000000000008659, 'khach.0647@example.com', 'ACTIVE', 'Phạm Ngọc Ngân', '0387021283', 'CUSTOMER', '2026-09-19 06:51:50', '2026-09-19 06:51:50' UNION ALL
    SELECT 1850000000000008660, 'khach.0648@example.com', 'ACTIVE', 'Vũ Thanh Cường', '0397030420', 'CUSTOMER', '2026-09-22 00:15:45', '2026-09-22 00:15:45' UNION ALL
    SELECT 1850000000000008661, 'khach.0649@example.com', 'ACTIVE', 'Phạm Hồng Hương', '0707039557', 'CUSTOMER', '2026-09-24 21:03:31', '2026-09-24 21:03:31' UNION ALL
    SELECT 1850000000000008662, 'khach.0650@example.com', 'ACTIVE', 'Đinh Anh Khang', '0777048694', 'CUSTOMER', '2026-09-20 17:05:08', '2026-09-20 17:05:08' UNION ALL
    SELECT 1850000000000008663, 'khach.0651@example.com', 'ACTIVE', 'Hồ Thanh Hân', '0797057831', 'CUSTOMER', '2026-09-24 23:48:19', '2026-09-24 23:48:19' UNION ALL
    SELECT 1850000000000008664, 'khach.0652@example.com', 'ACTIVE', 'Ngô Anh Khoa', '0817066968', 'CUSTOMER', '2026-09-23 07:47:22', '2026-09-23 07:47:22' UNION ALL
    SELECT 1850000000000008665, 'khach.0653@example.com', 'ACTIVE', 'Đỗ Mỹ Thảo', '0827076105', 'CUSTOMER', '2026-09-26 11:33:33', '2026-09-26 11:33:33' UNION ALL
    SELECT 1850000000000008666, 'khach.0654@example.com', 'ACTIVE', 'Đặng Bảo Tùng', '0837085242', 'CUSTOMER', '2026-09-27 16:47:51', '2026-09-27 16:47:51' UNION ALL
    SELECT 1850000000000008667, 'khach.0655@example.com', 'ACTIVE', 'Hồ Thùy Mai', '0847094379', 'CUSTOMER', '2026-10-02 23:03:02', '2026-10-02 23:03:02' UNION ALL
    SELECT 1850000000000008668, 'khach.0656@example.com', 'ACTIVE', 'Mai Quốc Khoa', '0857103516', 'CUSTOMER', '2026-10-02 01:16:27', '2026-10-02 01:16:27' UNION ALL
    SELECT 1850000000000008669, 'khach.0657@example.com', 'ACTIVE', 'Trần Thu Hiền', '0867112653', 'CUSTOMER', '2026-09-29 07:47:49', '2026-09-29 07:47:49' UNION ALL
    SELECT 1850000000000008670, 'khach.0658@example.com', 'ACTIVE', 'Lê Quang Vinh', '0887121790', 'CUSTOMER', '2026-10-06 08:53:09', '2026-10-06 08:53:09' UNION ALL
    SELECT 1850000000000008671, 'khach.0659@example.com', 'ACTIVE', 'Ngô Hồng Linh', '0897130927', 'CUSTOMER', '2026-10-06 14:02:12', '2026-10-06 14:02:12' UNION ALL
    SELECT 1850000000000008672, 'khach.0660@example.com', 'ACTIVE', 'Phan Gia Việt', '0907140064', 'CUSTOMER', '2026-10-04 21:10:09', '2026-10-04 21:10:09' UNION ALL
    SELECT 1850000000000008673, 'khach.0661@example.com', 'ACTIVE', 'Hoàng Thu Trinh', '0917149201', 'CUSTOMER', '2026-10-10 02:49:58', '2026-10-10 02:49:58' UNION ALL
    SELECT 1850000000000008674, 'khach.0662@example.com', 'ACTIVE', 'Bùi Anh Thành', '0937158338', 'CUSTOMER', '2026-10-10 21:20:33', '2026-10-10 21:20:33' UNION ALL
    SELECT 1850000000000008675, 'khach.0663@example.com', 'ACTIVE', 'Phạm Bảo Phương', '0947167475', 'CUSTOMER', '2026-10-07 21:44:12', '2026-10-07 21:44:12' UNION ALL
    SELECT 1850000000000008676, 'khach.0664@example.com', 'ACTIVE', 'Mai Thanh Khánh', '0967176612', 'CUSTOMER', '2026-10-12 06:44:35', '2026-10-12 06:44:35' UNION ALL
    SELECT 1850000000000008677, 'khach.0665@example.com', 'ACTIVE', 'Đặng Khánh Mai', '0977185749', 'CUSTOMER', '2026-10-13 23:22:36', '2026-10-13 23:22:36' UNION ALL
    SELECT 1850000000000008678, 'khach.0666@example.com', 'ACTIVE', 'Dương Bảo Anh', '0987194886', 'CUSTOMER', '2026-10-12 22:44:29', '2026-10-12 22:44:29' UNION ALL
    SELECT 1850000000000008679, 'khach.0667@example.com', 'ACTIVE', 'Trần Khánh Nhung', '0327204023', 'CUSTOMER', '2026-10-14 00:09:58', '2026-10-14 00:09:58' UNION ALL
    SELECT 1850000000000008680, 'khach.0668@example.com', 'ACTIVE', 'Trần Thanh Tùng', '0337213160', 'CUSTOMER', '2026-10-16 05:46:46', '2026-10-16 05:46:46' UNION ALL
    SELECT 1850000000000008681, 'khach.0669@example.com', 'ACTIVE', 'Trịnh Mỹ Hiền', '0357222297', 'CUSTOMER', '2026-10-19 10:54:00', '2026-10-19 10:54:00' UNION ALL
    SELECT 1850000000000008682, 'khach.0670@example.com', 'ACTIVE', 'Hoàng Hoàng Nam', '0367231434', 'CUSTOMER', '2026-10-20 11:22:49', '2026-10-20 11:22:49' UNION ALL
    SELECT 1850000000000008683, 'khach.0671@example.com', 'ACTIVE', 'Trần Minh Bình', '0387240571', 'CUSTOMER', '2026-10-22 22:28:11', '2026-10-22 22:28:11' UNION ALL
    SELECT 1850000000000008684, 'khach.0672@example.com', 'ACTIVE', 'Đỗ Gia Khoa', '0397249708', 'CUSTOMER', '2026-10-19 10:37:07', '2026-10-19 10:37:07' UNION ALL
    SELECT 1850000000000008685, 'khach.0673@example.com', 'ACTIVE', 'Trần Mỹ Mai', '0707258845', 'CUSTOMER', '2026-10-26 00:56:36', '2026-10-26 00:56:36' UNION ALL
    SELECT 1850000000000008686, 'khach.0674@example.com', 'ACTIVE', 'Huỳnh Thanh Toàn', '0777267982', 'CUSTOMER', '2026-10-23 14:06:22', '2026-10-23 14:06:22' UNION ALL
    SELECT 1850000000000008687, 'khach.0675@example.com', 'ACTIVE', 'Võ Thùy Linh', '0797277119', 'CUSTOMER', '2026-10-27 19:10:49', '2026-10-27 19:10:49' UNION ALL
    SELECT 1850000000000008688, 'khach.0676@example.com', 'ACTIVE', 'Võ Gia Cường', '0817286256', 'CUSTOMER', '2026-10-29 14:39:45', '2026-10-29 14:39:45' UNION ALL
    SELECT 1850000000000008689, 'khach.0677@example.com', 'ACTIVE', 'Nguyễn Hồng Oanh', '0827295393', 'CUSTOMER', '2026-10-24 22:51:05', '2026-10-24 22:51:05' UNION ALL
    SELECT 1850000000000008690, 'khach.0678@example.com', 'ACTIVE', 'Phạm Đức Thịnh', '0837304530', 'CUSTOMER', '2026-10-28 08:45:52', '2026-10-28 08:45:52' UNION ALL
    SELECT 1850000000000008691, 'khach.0679@example.com', 'ACTIVE', 'Mai Hồng Thủy', '0847313667', 'CUSTOMER', '2026-10-31 22:30:00', '2026-10-31 22:30:00' UNION ALL
    SELECT 1850000000000008692, 'khach.0680@example.com', 'ACTIVE', 'Bùi Anh Hải', '0857322804', 'CUSTOMER', '2026-10-31 22:30:00', '2026-10-31 22:30:00' UNION ALL
    SELECT 1850000000000008693, 'khach.0681@example.com', 'ACTIVE', 'Võ Hồng Mai', '0867331941', 'CUSTOMER', '2026-11-01 08:09:08', '2026-11-01 08:09:08' UNION ALL
    SELECT 1850000000000008694, 'khach.0682@example.com', 'ACTIVE', 'Phạm Tuấn Nam', '0887341078', 'CUSTOMER', '2026-11-02 08:11:01', '2026-11-02 08:11:01' UNION ALL
    SELECT 1850000000000008695, 'khach.0683@example.com', 'ACTIVE', 'Phạm Bảo My', '0897350215', 'CUSTOMER', '2026-11-02 22:41:11', '2026-11-02 22:41:11' UNION ALL
    SELECT 1850000000000008696, 'khach.0684@example.com', 'ACTIVE', 'Hoàng Gia Long', '0907359352', 'CUSTOMER', '2026-11-03 10:00:57', '2026-11-03 10:00:57' UNION ALL
    SELECT 1850000000000008697, 'khach.0685@example.com', 'ACTIVE', 'Tô Bảo Anh', '0917368489', 'CUSTOMER', '2026-11-04 20:00:36', '2026-11-04 20:00:36' UNION ALL
    SELECT 1850000000000008698, 'khach.0686@example.com', 'ACTIVE', 'Võ Đức Đạt', '0937377626', 'CUSTOMER', '2026-11-05 02:56:16', '2026-11-05 02:56:16' UNION ALL
    SELECT 1850000000000008699, 'khach.0687@example.com', 'ACTIVE', 'Huỳnh Phương Lan', '0947386763', 'CUSTOMER', '2026-11-06 06:42:12', '2026-11-06 06:42:12' UNION ALL
    SELECT 1850000000000008700, 'khach.0688@example.com', 'ACTIVE', 'Hồ Đức Kiên', '0967395900', 'CUSTOMER', '2026-11-07 06:04:24', '2026-11-07 06:04:24' UNION ALL
    SELECT 1850000000000008701, 'khach.0689@example.com', 'ACTIVE', 'Võ Hồng An', '0977405037', 'CUSTOMER', '2026-11-07 23:23:37', '2026-11-07 23:23:37' UNION ALL
    SELECT 1850000000000008702, 'khach.0690@example.com', 'ACTIVE', 'Hoàng Quốc Đạt', '0987414174', 'CUSTOMER', '2026-11-08 14:39:59', '2026-11-08 14:39:59' UNION ALL
    SELECT 1850000000000008703, 'khach.0691@example.com', 'ACTIVE', 'Hoàng Bảo Hương', '0327423311', 'CUSTOMER', '2026-11-09 04:54:47', '2026-11-09 04:54:47' UNION ALL
    SELECT 1850000000000008704, 'khach.0692@example.com', 'ACTIVE', 'Bùi Đức Quân', '0337432448', 'CUSTOMER', '2026-11-10 04:11:32', '2026-11-10 04:11:32' UNION ALL
    SELECT 1850000000000008705, 'khach.0693@example.com', 'ACTIVE', 'Hoàng Hồng Lan', '0357441585', 'CUSTOMER', '2026-11-10 22:35:06', '2026-11-10 22:35:06' UNION ALL
    SELECT 1850000000000008706, 'khach.0694@example.com', 'ACTIVE', 'Vũ Quang Thắng', '0367450722', 'CUSTOMER', '2026-11-11 14:25:54', '2026-11-11 14:25:54' UNION ALL
    SELECT 1850000000000008707, 'khach.0695@example.com', 'ACTIVE', 'Bùi Mỹ Dung', '0387459859', 'CUSTOMER', '2026-11-12 10:11:39', '2026-11-12 10:11:39' UNION ALL
    SELECT 1850000000000008708, 'khach.0696@example.com', 'ACTIVE', 'Lý Hữu Trung', '0397468996', 'CUSTOMER', '2026-11-13 14:20:44', '2026-11-13 14:20:44' UNION ALL
    SELECT 1850000000000008709, 'khach.0697@example.com', 'ACTIVE', 'Phan Gia Oanh', '0707478133', 'CUSTOMER', '2026-11-14 00:15:18', '2026-11-14 00:15:18' UNION ALL
    SELECT 1850000000000008710, 'khach.0698@example.com', 'ACTIVE', 'Trịnh Hữu Việt', '0777487270', 'CUSTOMER', '2026-11-15 05:08:51', '2026-11-15 05:08:51' UNION ALL
    SELECT 1850000000000008711, 'khach.0699@example.com', 'ACTIVE', 'Phạm Khánh Anh', '0797496407', 'CUSTOMER', '2026-11-15 23:24:25', '2026-11-15 23:24:25' UNION ALL
    SELECT 1850000000000008712, 'khach.0700@example.com', 'ACTIVE', 'Ngô Anh Dũng', '0817505544', 'CUSTOMER', '2026-11-16 12:27:05', '2026-11-16 12:27:05'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

-- Đợt 9: Khách hàng (1850000000000008713..1850000000000008812) (100 bản ghi)
INSERT INTO users (id, email, password, status, full_name, phone, role, created_at, updated_at)
WITH planned (id, email, status, full_name, phone, role, created_at, updated_at) AS (
    SELECT 1850000000000008713, 'khach.0701@example.com', 'ACTIVE', 'Dương Thanh Chi', '0827514681', 'CUSTOMER', '2026-11-17 08:36:07', '2026-11-17 08:36:07' UNION ALL
    SELECT 1850000000000008714, 'khach.0702@example.com', 'ACTIVE', 'Vũ Minh Dũng', '0837523818', 'CUSTOMER', '2026-11-18 00:42:11', '2026-11-18 00:42:11' UNION ALL
    SELECT 1850000000000008715, 'khach.0703@example.com', 'ACTIVE', 'Trần Thị Lan', '0847532955', 'CUSTOMER', '2026-11-18 19:50:03', '2026-11-18 19:50:03' UNION ALL
    SELECT 1850000000000008716, 'khach.0704@example.com', 'ACTIVE', 'Dương Anh Thắng', '0857542092', 'CUSTOMER', '2026-11-19 21:27:59', '2026-11-19 21:27:59' UNION ALL
    SELECT 1850000000000008717, 'khach.0705@example.com', 'ACTIVE', 'Bùi Thùy Ngọc', '0867551229', 'CUSTOMER', '2026-11-20 19:54:29', '2026-11-20 19:54:29' UNION ALL
    SELECT 1850000000000008718, 'khach.0706@example.com', 'ACTIVE', 'Hoàng Quang Phúc', '0887560366', 'CUSTOMER', '2026-11-21 12:13:39', '2026-11-21 12:13:39' UNION ALL
    SELECT 1850000000000008719, 'khach.0707@example.com', 'ACTIVE', 'Hồ Thị Vy', '0897569503', 'CUSTOMER', '2026-11-22 06:07:02', '2026-11-22 06:07:02' UNION ALL
    SELECT 1850000000000008720, 'khach.0708@example.com', 'ACTIVE', 'Nguyễn Đức Tài', '0907578640', 'CUSTOMER', '2026-11-23 01:27:47', '2026-11-23 01:27:47' UNION ALL
    SELECT 1850000000000008721, 'khach.0709@example.com', 'ACTIVE', 'Lý Thị Nhung', '0917587777', 'CUSTOMER', '2026-11-23 20:40:40', '2026-11-23 20:40:40' UNION ALL
    SELECT 1850000000000008722, 'khach.0710@example.com', 'ACTIVE', 'Lê Thanh Hải', '0937596914', 'CUSTOMER', '2026-11-25 01:42:47', '2026-11-25 01:42:47' UNION ALL
    SELECT 1850000000000008723, 'khach.0711@example.com', 'ACTIVE', 'Trịnh Thùy Chi', '0947606051', 'CUSTOMER', '2026-11-25 14:37:07', '2026-11-25 14:37:07' UNION ALL
    SELECT 1850000000000008724, 'khach.0712@example.com', 'ACTIVE', 'Đinh Quốc Quân', '0967615188', 'CUSTOMER', '2026-11-26 03:30:27', '2026-11-26 03:30:27' UNION ALL
    SELECT 1850000000000008725, 'khach.0713@example.com', 'ACTIVE', 'Hoàng Thanh Bình', '0977624325', 'CUSTOMER', '2026-11-27 09:11:16', '2026-11-27 09:11:16' UNION ALL
    SELECT 1850000000000008726, 'khach.0714@example.com', 'ACTIVE', 'Đặng Hữu Tùng', '0987633462', 'CUSTOMER', '2026-11-27 17:32:42', '2026-11-27 17:32:42' UNION ALL
    SELECT 1850000000000008727, 'khach.0715@example.com', 'ACTIVE', 'Tô Bảo Tâm', '0327642599', 'CUSTOMER', '2026-11-28 22:07:52', '2026-11-28 22:07:52' UNION ALL
    SELECT 1850000000000008728, 'khach.0716@example.com', 'ACTIVE', 'Tô Anh Dũng', '0337651736', 'CUSTOMER', '2026-11-29 11:14:04', '2026-11-29 11:14:04' UNION ALL
    SELECT 1850000000000008729, 'khach.0717@example.com', 'ACTIVE', 'Đặng Bảo Lan', '0357660873', 'CUSTOMER', '2026-11-30 15:04:44', '2026-11-30 15:04:44' UNION ALL
    SELECT 1850000000000008730, 'khach.0718@example.com', 'ACTIVE', 'Lê Thanh Hải', '0367670010', 'CUSTOMER', '2026-12-01 04:41:00', '2026-12-01 04:41:00' UNION ALL
    SELECT 1850000000000008731, 'khach.0719@example.com', 'ACTIVE', 'Huỳnh Phương Giang', '0387679147', 'CUSTOMER', '2026-12-01 22:03:55', '2026-12-01 22:03:55' UNION ALL
    SELECT 1850000000000008732, 'khach.0720@example.com', 'ACTIVE', 'Đặng Bảo Nam', '0397688284', 'CUSTOMER', '2026-12-02 15:53:52', '2026-12-02 15:53:52' UNION ALL
    SELECT 1850000000000008733, 'customer.pending@example.com', 'PENDING', 'Lê Thanh Tâm', '0707697421', 'CUSTOMER', '2026-12-02 16:00:00', '2026-12-02 16:00:00' UNION ALL
    SELECT 1850000000000008734, 'customer.pending.rereg@example.com', 'PENDING', 'Phạm Minh Tuấn', '0777706558', 'CUSTOMER', '2026-12-03 08:30:00', '2026-12-03 08:30:00' UNION ALL
    SELECT 1850000000000008735, 'khach.pending.003@example.com', 'PENDING', 'Trịnh Khánh Châu', '0797715695', 'CUSTOMER', '2026-11-15 08:00:00', '2026-11-15 08:00:00' UNION ALL
    SELECT 1850000000000008736, 'khach.pending.004@example.com', 'PENDING', 'Phan Hữu Quân', '0817724832', 'CUSTOMER', '2026-11-15 13:52:07', '2026-11-15 13:52:07' UNION ALL
    SELECT 1850000000000008737, 'khach.pending.005@example.com', 'PENDING', 'Trần Hồng Hạnh', '0827733969', 'CUSTOMER', '2026-11-16 05:56:08', '2026-11-16 05:56:08' UNION ALL
    SELECT 1850000000000008738, 'khach.pending.006@example.com', 'PENDING', 'Đỗ Quang Phúc', '0837743106', 'CUSTOMER', '2026-11-16 11:41:25', '2026-11-16 11:41:25' UNION ALL
    SELECT 1850000000000008739, 'khach.pending.007@example.com', 'PENDING', 'Vũ Thùy Giang', '0847752243', 'CUSTOMER', '2026-11-16 19:42:46', '2026-11-16 19:42:46' UNION ALL
    SELECT 1850000000000008740, 'khach.pending.008@example.com', 'PENDING', 'Phan Gia Dũng', '0857761380', 'CUSTOMER', '2026-11-17 06:50:47', '2026-11-17 06:50:47' UNION ALL
    SELECT 1850000000000008741, 'khach.pending.009@example.com', 'PENDING', 'Lý Thu Mai', '0867770517', 'CUSTOMER', '2026-11-17 14:36:39', '2026-11-17 14:36:39' UNION ALL
    SELECT 1850000000000008742, 'khach.pending.010@example.com', 'PENDING', 'Huỳnh Minh Bảo', '0887779654', 'CUSTOMER', '2026-11-18 03:09:43', '2026-11-18 03:09:43' UNION ALL
    SELECT 1850000000000008743, 'khach.pending.011@example.com', 'PENDING', 'Mai Mỹ Quỳnh', '0897788791', 'CUSTOMER', '2026-11-18 17:15:12', '2026-11-18 17:15:12' UNION ALL
    SELECT 1850000000000008744, 'khach.pending.012@example.com', 'PENDING', 'Mai Quang Toàn', '0907797928', 'CUSTOMER', '2026-11-19 00:33:44', '2026-11-19 00:33:44' UNION ALL
    SELECT 1850000000000008745, 'khach.pending.013@example.com', 'PENDING', 'Lê Gia Hoa', '0917807065', 'CUSTOMER', '2026-11-19 12:56:25', '2026-11-19 12:56:25' UNION ALL
    SELECT 1850000000000008746, 'khach.pending.014@example.com', 'PENDING', 'Đỗ Gia Toàn', '0937816202', 'CUSTOMER', '2026-11-19 16:20:35', '2026-11-19 16:20:35' UNION ALL
    SELECT 1850000000000008747, 'khach.pending.015@example.com', 'PENDING', 'Đặng Phương Vân', '0947825339', 'CUSTOMER', '2026-11-20 01:32:15', '2026-11-20 01:32:15' UNION ALL
    SELECT 1850000000000008748, 'khach.pending.016@example.com', 'PENDING', 'Mai Hoàng Khang', '0967834476', 'CUSTOMER', '2026-11-20 15:57:11', '2026-11-20 15:57:11' UNION ALL
    SELECT 1850000000000008749, 'khach.pending.017@example.com', 'PENDING', 'Vũ Hồng Thu', '0977843613', 'CUSTOMER', '2026-11-20 22:28:38', '2026-11-20 22:28:38' UNION ALL
    SELECT 1850000000000008750, 'khach.pending.018@example.com', 'PENDING', 'Tô Đức Sơn', '0987852750', 'CUSTOMER', '2026-11-21 10:59:25', '2026-11-21 10:59:25' UNION ALL
    SELECT 1850000000000008751, 'khach.pending.019@example.com', 'PENDING', 'Ngô Thị Thu', '0327861887', 'CUSTOMER', '2026-11-21 18:22:34', '2026-11-21 18:22:34' UNION ALL
    SELECT 1850000000000008752, 'khach.pending.020@example.com', 'PENDING', 'Đinh Thanh Đạt', '0337871024', 'CUSTOMER', '2026-11-22 04:37:54', '2026-11-22 04:37:54' UNION ALL
    SELECT 1850000000000008753, 'khach.pending.021@example.com', 'PENDING', 'Võ Thị Yến', '0357880161', 'CUSTOMER', '2026-11-22 14:17:16', '2026-11-22 14:17:16' UNION ALL
    SELECT 1850000000000008754, 'khach.pending.022@example.com', 'PENDING', 'Trần Hoàng Cường', '0367889298', 'CUSTOMER', '2026-11-23 00:47:08', '2026-11-23 00:47:08' UNION ALL
    SELECT 1850000000000008755, 'khach.pending.023@example.com', 'PENDING', 'Mai Mỹ Dung', '0387898435', 'CUSTOMER', '2026-11-23 10:32:48', '2026-11-23 10:32:48' UNION ALL
    SELECT 1850000000000008756, 'khach.pending.024@example.com', 'PENDING', 'Bùi Minh Lâm', '0397907572', 'CUSTOMER', '2026-11-23 22:42:46', '2026-11-23 22:42:46' UNION ALL
    SELECT 1850000000000008757, 'khach.pending.025@example.com', 'PENDING', 'Trịnh Minh Chi', '0707916709', 'CUSTOMER', '2026-11-24 04:43:41', '2026-11-24 04:43:41' UNION ALL
    SELECT 1850000000000008758, 'khach.pending.026@example.com', 'PENDING', 'Đinh Quốc Huy', '0777925846', 'CUSTOMER', '2026-11-24 16:23:50', '2026-11-24 16:23:50' UNION ALL
    SELECT 1850000000000008759, 'khach.pending.027@example.com', 'PENDING', 'Lý Minh Chi', '0797934983', 'CUSTOMER', '2026-11-25 00:07:03', '2026-11-25 00:07:03' UNION ALL
    SELECT 1850000000000008760, 'khach.pending.028@example.com', 'PENDING', 'Trịnh Hoàng Nghĩa', '0817944120', 'CUSTOMER', '2026-11-25 13:44:57', '2026-11-25 13:44:57' UNION ALL
    SELECT 1850000000000008761, 'khach.pending.029@example.com', 'PENDING', 'Nguyễn Thanh Bình', '0827953257', 'CUSTOMER', '2026-11-25 22:12:01', '2026-11-25 22:12:01' UNION ALL
    SELECT 1850000000000008762, 'khach.pending.030@example.com', 'PENDING', 'Phan Tuấn Việt', '0837962394', 'CUSTOMER', '2026-11-26 11:23:48', '2026-11-26 11:23:48' UNION ALL
    SELECT 1850000000000008763, 'khach.pending.031@example.com', 'PENDING', 'Phạm Hồng Hương', '0847971531', 'CUSTOMER', '2026-11-26 20:12:37', '2026-11-26 20:12:37' UNION ALL
    SELECT 1850000000000008764, 'khach.pending.032@example.com', 'PENDING', 'Đỗ Văn Nghĩa', '0857980668', 'CUSTOMER', '2026-11-27 03:05:45', '2026-11-27 03:05:45' UNION ALL
    SELECT 1850000000000008765, 'khach.pending.033@example.com', 'PENDING', 'Phạm Thùy Thủy', '0867989805', 'CUSTOMER', '2026-11-27 18:52:25', '2026-11-27 18:52:25' UNION ALL
    SELECT 1850000000000008766, 'khach.pending.034@example.com', 'PENDING', 'Tô Văn Tuấn', '0887998942', 'CUSTOMER', '2026-11-28 02:33:21', '2026-11-28 02:33:21' UNION ALL
    SELECT 1850000000000008767, 'khach.pending.035@example.com', 'PENDING', 'Đinh Phương Uyên', '0898008079', 'CUSTOMER', '2026-11-28 07:32:12', '2026-11-28 07:32:12' UNION ALL
    SELECT 1850000000000008768, 'khach.pending.036@example.com', 'PENDING', 'Hoàng Anh Dũng', '0908017216', 'CUSTOMER', '2026-11-28 23:40:36', '2026-11-28 23:40:36' UNION ALL
    SELECT 1850000000000008769, 'khach.pending.037@example.com', 'PENDING', 'Lê Mỹ Nhung', '0918026353', 'CUSTOMER', '2026-11-29 03:49:04', '2026-11-29 03:49:04' UNION ALL
    SELECT 1850000000000008770, 'khach.pending.038@example.com', 'PENDING', 'Lê Văn Tùng', '0938035490', 'CUSTOMER', '2026-11-29 12:28:17', '2026-11-29 12:28:17' UNION ALL
    SELECT 1850000000000008771, 'khach.pending.039@example.com', 'PENDING', 'Dương Minh Nhi', '0948044627', 'CUSTOMER', '2026-11-30 04:33:54', '2026-11-30 04:33:54' UNION ALL
    SELECT 1850000000000008772, 'khach.pending.040@example.com', 'PENDING', 'Vũ Bảo Anh', '0968053764', 'CUSTOMER', '2026-11-30 10:43:27', '2026-11-30 10:43:27' UNION ALL
    SELECT 1850000000000008773, 'khach.pending.041@example.com', 'PENDING', 'Trịnh Hồng Châu', '0978062901', 'CUSTOMER', '2026-11-30 17:29:18', '2026-11-30 17:29:18' UNION ALL
    SELECT 1850000000000008774, 'khach.pending.042@example.com', 'PENDING', 'Lê Quốc Phúc', '0988072038', 'CUSTOMER', '2026-12-01 09:49:01', '2026-12-01 09:49:01' UNION ALL
    SELECT 1850000000000008775, 'khach.pending.043@example.com', 'PENDING', 'Lê Khánh Lan', '0328081175', 'CUSTOMER', '2026-12-01 12:52:32', '2026-12-01 12:52:32' UNION ALL
    SELECT 1850000000000008776, 'khach.pending.044@example.com', 'PENDING', 'Đinh Quang Bảo', '0338090312', 'CUSTOMER', '2026-12-02 04:24:53', '2026-12-02 04:24:53' UNION ALL
    SELECT 1850000000000008777, 'khach.pending.045@example.com', 'PENDING', 'Đinh Gia Thảo', '0358099449', 'CUSTOMER', '2026-12-02 15:55:46', '2026-12-02 15:55:46' UNION ALL
    SELECT 1850000000000008778, 'khach.pending.046@example.com', 'PENDING', 'Bùi Quốc Trung', '0368108586', 'CUSTOMER', '2026-12-02 19:01:16', '2026-12-02 19:01:16' UNION ALL
    SELECT 1850000000000008779, 'khach.pending.047@example.com', 'PENDING', 'Võ Thùy Anh', '0388117723', 'CUSTOMER', '2026-12-03 05:38:48', '2026-12-03 05:38:48' UNION ALL
    SELECT 1850000000000008780, 'khach.pending.048@example.com', 'PENDING', 'Vũ Anh Bảo', '0398126860', 'CUSTOMER', '2026-12-03 16:09:30', '2026-12-03 16:09:30' UNION ALL
    SELECT 1850000000000008781, 'customer.locked.hasorder@example.com', 'INACTIVE', 'Vũ Quốc Cường', '0708135997', 'CUSTOMER', '2025-07-10 10:15:00', '2026-10-15 11:00:00' UNION ALL
    SELECT 1850000000000008782, 'customer.locked.noorder@example.com', 'INACTIVE', 'Đặng Thị Hồng Nhung', '0778145134', 'CUSTOMER', '2026-03-05 14:20:00', '2026-11-12 09:45:00' UNION ALL
    SELECT 1850000000000008783, 'khach.locked.003@example.com', 'INACTIVE', 'Trịnh Khánh Giang', '0798154271', 'CUSTOMER', '2025-02-06 08:11:31', '2026-01-20 14:58:00' UNION ALL
    SELECT 1850000000000008784, 'khach.locked.004@example.com', 'INACTIVE', 'Phạm Minh Phúc', '0818163408', 'CUSTOMER', '2025-02-19 20:14:43', '2026-01-31 04:54:00' UNION ALL
    SELECT 1850000000000008785, 'khach.locked.005@example.com', 'INACTIVE', 'Huỳnh Minh Linh', '0828172545', 'CUSTOMER', '2025-03-18 20:27:19', '2026-02-10 18:50:00' UNION ALL
    SELECT 1850000000000008786, 'khach.locked.006@example.com', 'INACTIVE', 'Nguyễn Bảo Kiên', '0838181682', 'CUSTOMER', '2025-04-04 03:49:45', '2026-02-21 08:46:00' UNION ALL
    SELECT 1850000000000008787, 'khach.locked.007@example.com', 'INACTIVE', 'Mai Phương Mai', '0848190819', 'CUSTOMER', '2025-04-19 20:15:02', '2026-03-03 22:42:00' UNION ALL
    SELECT 1850000000000008788, 'khach.locked.008@example.com', 'INACTIVE', 'Mai Tuấn Minh', '0858199956', 'CUSTOMER', '2025-05-09 06:06:42', '2026-03-14 12:38:00' UNION ALL
    SELECT 1850000000000008789, 'khach.locked.009@example.com', 'INACTIVE', 'Võ Thu Ngọc', '0868209093', 'CUSTOMER', '2025-05-31 09:01:04', '2026-03-25 02:34:00' UNION ALL
    SELECT 1850000000000008790, 'khach.locked.010@example.com', 'INACTIVE', 'Tô Minh Anh', '0888218230', 'CUSTOMER', '2025-06-24 12:46:40', '2026-04-04 16:30:00' UNION ALL
    SELECT 1850000000000008791, 'khach.locked.011@example.com', 'INACTIVE', 'Tô Thanh Uyên', '0898227367', 'CUSTOMER', '2025-07-11 13:19:20', '2026-04-15 06:26:00' UNION ALL
    SELECT 1850000000000008792, 'khach.locked.012@example.com', 'INACTIVE', 'Tô Hoàng Lâm', '0908236504', 'CUSTOMER', '2025-08-02 16:19:10', '2026-04-25 20:22:00' UNION ALL
    SELECT 1850000000000008793, 'khach.locked.013@example.com', 'INACTIVE', 'Dương Hồng Trang', '0918245641', 'CUSTOMER', '2025-08-14 03:08:58', '2026-05-06 10:18:00' UNION ALL
    SELECT 1850000000000008794, 'khach.locked.014@example.com', 'INACTIVE', 'Trần Thanh Hải', '0938254778', 'CUSTOMER', '2025-09-02 13:47:39', '2026-05-17 00:14:00' UNION ALL
    SELECT 1850000000000008795, 'khach.locked.015@example.com', 'INACTIVE', 'Tô Minh Anh', '0948263915', 'CUSTOMER', '2025-10-01 08:26:47', '2026-05-27 14:10:00' UNION ALL
    SELECT 1850000000000008796, 'khach.locked.016@example.com', 'INACTIVE', 'Hoàng Gia Nghĩa', '0968273052', 'CUSTOMER', '2025-10-23 00:39:49', '2026-06-07 04:06:00' UNION ALL
    SELECT 1850000000000008797, 'khach.locked.017@example.com', 'INACTIVE', 'Trịnh Ngọc Lan', '0978282189', 'CUSTOMER', '2025-11-01 21:10:05', '2026-06-17 18:02:00' UNION ALL
    SELECT 1850000000000008798, 'khach.locked.018@example.com', 'INACTIVE', 'Phan Tuấn Tuấn', '0988291326', 'CUSTOMER', '2025-11-23 20:25:20', '2026-06-28 07:58:00' UNION ALL
    SELECT 1850000000000008799, 'khach.locked.019@example.com', 'INACTIVE', 'Đặng Thị Nhung', '0328300463', 'CUSTOMER', '2025-12-17 15:13:46', '2026-07-08 21:54:00' UNION ALL
    SELECT 1850000000000008800, 'khach.locked.020@example.com', 'INACTIVE', 'Võ Hữu Kiên', '0338309600', 'CUSTOMER', '2026-01-07 09:18:18', '2026-07-19 11:50:00' UNION ALL
    SELECT 1850000000000008801, 'khach.locked.021@example.com', 'INACTIVE', 'Dương Mỹ My', '0358318737', 'CUSTOMER', '2026-01-23 12:28:43', '2026-08-04 21:29:00' UNION ALL
    SELECT 1850000000000008802, 'khach.locked.022@example.com', 'INACTIVE', 'Võ Tuấn Trung', '0368327874', 'CUSTOMER', '2026-02-09 02:18:59', '2026-08-20 18:30:38' UNION ALL
    SELECT 1850000000000008803, 'khach.locked.023@example.com', 'INACTIVE', 'Bùi Thùy Nhi', '0388337011', 'CUSTOMER', '2026-03-06 08:57:44', '2026-09-07 07:08:16' UNION ALL
    SELECT 1850000000000008804, 'khach.locked.024@example.com', 'INACTIVE', 'Nguyễn Bảo Nghĩa', '0398346148', 'CUSTOMER', '2026-03-30 09:36:14', '2026-09-22 18:49:15' UNION ALL
    SELECT 1850000000000008805, 'khach.locked.025@example.com', 'INACTIVE', 'Bùi Ngọc Nhi', '0708355285', 'CUSTOMER', '2026-04-10 07:45:05', '2026-10-03 09:26:16' UNION ALL
    SELECT 1850000000000008806, 'khach.locked.026@example.com', 'INACTIVE', 'Phạm Đức Lâm', '0778364422', 'CUSTOMER', '2026-05-08 16:42:43', '2026-10-17 01:19:15' UNION ALL
    SELECT 1850000000000008807, 'khach.locked.027@example.com', 'INACTIVE', 'Hồ Thanh Giang', '0798373559', 'CUSTOMER', '2026-05-29 18:04:46', '2026-10-27 11:36:52' UNION ALL
    SELECT 1850000000000008808, 'khach.locked.028@example.com', 'INACTIVE', 'Dương Bảo Huy', '0818382696', 'CUSTOMER', '2026-06-18 22:24:54', '2026-11-05 09:03:44' UNION ALL
    SELECT 1850000000000008809, 'khach.locked.029@example.com', 'INACTIVE', 'Hồ Thùy Linh', '0828391833', 'CUSTOMER', '2026-06-29 14:32:24', '2026-11-11 19:35:46' UNION ALL
    SELECT 1850000000000008810, 'khach.locked.030@example.com', 'INACTIVE', 'Đinh Văn Khoa', '0838400970', 'CUSTOMER', '2026-07-22 08:13:11', '2026-11-18 13:11:05' UNION ALL
    SELECT 1850000000000008811, 'khach.locked.031@example.com', 'INACTIVE', 'Hồ Phương Quỳnh', '0848410107', 'CUSTOMER', '2026-08-09 20:35:11', '2026-11-23 13:19:45' UNION ALL
    SELECT 1850000000000008812, 'khach.locked.032@example.com', 'INACTIVE', 'Lê Thanh Việt', '0858419244', 'CUSTOMER', '2026-08-31 20:00:00', '2026-11-27 09:14:00'
)
SELECT p.id, p.email, @demo_password_hash, p.status, p.full_name, p.phone, p.role, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM users AS u
    WHERE u.id = p.id
      AND BINARY u.email = BINARY p.email
      AND u.role = p.role
      AND u.status = p.status
);

COMMIT;

-- Kiểm tra phân bổ theo vai trò và trạng thái (kỳ vọng: ADMIN/ACTIVE=2, MANAGER/ACTIVE=3, STAFF/ACTIVE=7, CUSTOMER/ACTIVE=720, CUSTOMER/PENDING=48, CUSTOMER/INACTIVE=32).
SELECT role, status, COUNT(*) AS user_count
FROM users
WHERE id BETWEEN 1850000000000008001 AND 1850000000000008812
GROUP BY role, status
ORDER BY role, status;

-- Kiểm tra vi phạm dữ liệu trong dải ID nhóm 04 (kỳ vọng 0 dòng).
SELECT id, email, phone, status, created_at, updated_at
FROM users
WHERE id BETWEEN 1850000000000008001 AND 1850000000000008812
  AND (
    email NOT REGEXP '^[^@]+@example\\.com$'
    OR phone NOT REGEXP '^0[0-9]{9}$'
    OR password NOT REGEXP '^\\$2a\\$10\\$[./A-Za-z0-9]{53}$'
    OR updated_at < created_at
    OR created_at > '2026-12-03 23:59:59'
  );

-- Tra cứu nhanh các tài khoản nội bộ và tài khoản khách hàng mẫu.
SELECT id, email, role, status, full_name, phone, created_at, updated_at
FROM users
WHERE id BETWEEN 1850000000000008001 AND 1850000000000008032
   OR id IN (1850000000000008733, 1850000000000008734, 1850000000000008781, 1850000000000008782)
ORDER BY id;
