-- Nhóm 03. Chính sách cửa hàng (MySQL 8+, schema demo do Hibernate tạo).
-- Mốc chạy cố định của bộ seed: 2026-12-03 (kỳ lịch sử 12 tháng từ 2025-12-04 đến 2026-12-03).
-- Gồm 6 bản ghi: 3 chính sách đang hiển thị ('shipping', 'payment', 'return') phục vụ GET /api/policies/{slug}
-- và 3 bản cũ năm 2024 đã ngừng hiển thị ('shipping-v1-2024', 'payment-v1-2024', 'return-v1-2024').
-- Dải ID 1850000000000010001..1850000000000010006 dành riêng cho bảng policies (bảng #10 trong kế hoạch),
-- tránh trùng với dải 1xxx..5xxx của danh mục, hãng, sản phẩm, biến thể và ảnh.

SET NAMES utf8mb4;

INSERT INTO policies (id, title, slug, type, status, content, created_at, updated_at)
WITH planned (id, title, slug, type, status, content, created_at, updated_at) AS (
    SELECT 1850000000000010001,
           'Chính sách vận chuyển và giao nhận',
           'shipping',
           'SHIPPING',
           'ACTIVE',
           '# Chính sách vận chuyển và giao nhận

## 1. Hình thức và biểu phí giao hàng

Cửa hàng áp dụng biểu phí đồng nhất trên toàn quốc theo phương thức giao hàng khách lựa chọn tại bước thanh toán:

| Phương thức | Mã áp dụng | Phí vận chuyển | Thời gian dự kiến |
|---|---|---:|---|
| Giao hàng tiêu chuẩn | `STANDARD` | **30.000 ₫** | 2–5 ngày làm việc |
| Giao hàng nhanh | `EXPRESS` | **55.000 ₫** | 1–2 ngày làm việc |

- Phí vận chuyển được tính tách biệt với giá trị hàng hóa (`subtotal`) trước khi áp dụng mã giảm giá.
- Tổng thanh toán được tính theo công thức: `GREATEST(0, tiền hàng + phí vận chuyển - giảm giá)`.

## 2. Quy trình xử lý đơn hàng

1. **Chờ xác nhận (`PENDING`)**: Hệ thống ghi nhận đơn mới đặt (COD hoặc VNPAY) và trừ tồn kho tương ứng.
2. **Đang chuẩn bị hàng (`PROCESSING`)**: Bộ phận kho kiểm tra thiết bị, đóng gói chống sốc và dán mã vận đơn.
3. **Đang giao hàng (`SHIPPED`)**: Đơn đã bàn giao cho đơn vị vận chuyển. Từ thời điểm này, khách hàng không thể tự hủy đơn.
4. **Đã giao thành công (`DELIVERED`)**: Người nhận ký nhận hàng; hệ thống ghi nhận mốc thời hạn 7 ngày cho yêu cầu trả hàng (với đơn thành viên).

## 3. Địa chỉ giao nhận và bảo toàn lịch sử

- **Thành viên**: Có thể chọn địa chỉ mặc định/địa chỉ đã lưu trong sổ địa chỉ hoặc nhập địa chỉ giao nhận mới ngay khi đặt hàng.
- **Khách vãng lai**: Nhập trực tiếp thông tin người nhận, số điện thoại, địa chỉ giao hàng và email liên hệ khi thanh toán.
- Thông tin người nhận, số điện thoại và địa chỉ giao hàng tại thời điểm đặt đơn được lưu cố định trên đơn hàng để phục vụ đối soát, không bị thay đổi nếu khách cập nhật sổ địa chỉ về sau.

## 4. Hủy đơn trước khi giao vận

- Khách hàng hoặc quản trị viên chỉ có thể hủy đơn khi đơn đang ở trạng thái `PENDING` hoặc `PROCESSING`.
- Khi đơn bị hủy hợp lệ, toàn bộ số lượng sản phẩm trong đơn được hoàn trả về tồn kho.',
           '2025-01-01 00:00:00',
           '2025-11-01 00:00:00'
    UNION ALL
    SELECT 1850000000000010002,
           'Chính sách thanh toán và hoàn tiền',
           'payment',
           'PAYMENT',
           'ACTIVE',
           '# Chính sách thanh toán và hoàn tiền

## 1. Phương thức thanh toán được hỗ trợ

Cửa hàng hỗ trợ 2 phương thức thanh toán cho cả tài khoản thành viên và khách vãng lai:

1. **Thanh toán khi nhận hàng (`COD`)**
   - Đơn hàng được khởi tạo ở trạng thái `PENDING` / `UNPAID`.
   - Khách thanh toán tiền mặt trực tiếp cho nhân viên giao hàng khi nhận kiện hàng.
2. **Thanh toán trực tuyến qua cổng `VNPAY`**
   - Đơn hàng được tạo ở trạng thái `PENDING` / `UNPAID` trước khi chuyển hướng sang cổng thanh toán VNPAY.
   - Khi cổng VNPAY phản hồi thành công (mã giao dịch và mã phản hồi đều là `00`), hệ thống ghi nhận log giao dịch với số tiền VND thực tế và chuyển trạng thái thanh toán sang `PAID`.
   - Nếu khách hủy tại cổng (ví dụ mã `24`) hoặc giao dịch thất bại, đơn giữ trạng thái `UNPAID` để khách có thể thực hiện thử thanh toán lại.

## 2. Quy tắc áp dụng mã giảm giá và tính tiền

- **Điều kiện giá trị đơn tối thiểu (`min_order_value`)**: Chỉ tính trên tổng tiền hàng (`subtotal`), không bao gồm phí vận chuyển (`30.000 ₫` giao tiêu chuẩn hoặc `55.000 ₫` giao nhanh).
- **Mã giảm theo phần trăm (`PERCENTAGE`)**: Số tiền giảm được làm tròn `HALF_UP` đến đơn vị đồng.
- **Mã giảm số tiền cố định (`FIXED_AMOUNT`)**: Mức giảm tối đa không vượt quá tổng tiền hàng; tổng thanh toán tối thiểu là `0 ₫` (hoặc chỉ còn phí vận chuyển nếu mã bù hết tiền hàng).
- Lượt sử dụng mã giảm giá (`used_count`) và số tiền giảm (`discount_amount`) được ghi nhận tại thời điểm đặt đơn thành công.

## 3. Hủy đơn đã thanh toán và hoàn tiền

- Với đơn VNPAY đã chuyển sang `PAID`, nếu bị hủy hợp lệ trước khi giao vận (`PENDING` hoặc `PROCESSING`), trạng thái thanh toán được chuyển sang `PENDING_REFUND` để bộ phận tài chính đối soát hoàn tiền về tài khoản nguồn.
- Với đơn `UNPAID` bị hủy, hệ thống không phát sinh giao dịch hoàn tiền.',
           '2025-01-01 00:00:00',
           '2025-11-01 00:00:00'
    UNION ALL
    SELECT 1850000000000010003,
           'Chính sách trả hàng và kiểm tra kho',
           'return',
           'RETURN',
           'ACTIVE',
           '# Chính sách trả hàng và kiểm tra kho

## 1. Điều kiện và thời hạn trả hàng

- **Thời hạn yêu cầu**: Trong vòng **7 ngày** kể từ thời điểm đơn hàng được giao thành công (`DELIVERED`, đối chiếu theo mốc `return_deadline`).
- **Đối tượng áp dụng**: Yêu cầu trả hàng trực tuyến áp dụng cho đơn hàng của **tài khoản thành viên** đã mua sản phẩm.
- **Phạm vi trả**: Hệ thống xử lý trả theo **từng dòng sản phẩm (`order_item`)**. Khách có thể chọn trả một phần hoặc toàn bộ số lượng đã mua của dòng đó (tối thiểu `1` và tối đa bằng số lượng đã mua).
- Mỗi dòng sản phẩm chỉ được tạo **tối đa 1 yêu cầu trả hàng** (kể cả khi yêu cầu trước đó đã bị từ chối).

## 2. Quy định về lý do và ảnh chứng cứ

Khách hàng gửi kèm mô tả chi tiết và ảnh chứng minh (tối đa **5 ảnh** mỗi yêu cầu):

- **Bắt buộc tải lên từ 1 đến 5 ảnh chứng cứ** đối với đúng 2 lý do sau:
  - `"Sản phẩm bị lỗi hoặc không hoạt động"`
  - `"Sản phẩm bị hư hỏng, móp méo hoặc vỡ"`
- Đối với các lý do khác (ví dụ đổi nhu cầu, đặt nhầm phiên bản), ảnh minh họa là tùy chọn (0–5 ảnh).

## 3. Quy trình xét duyệt và cập nhật tồn kho

1. Khi tạo yêu cầu, yêu cầu mang trạng thái `PENDING` và đơn hàng chuyển sang trạng thái tổng hợp `RETURN_REQUESTED`.
2. **Khi được duyệt (`APPROVED`)**: Bộ phận xử lý xác nhận nhận lại hàng và cộng đúng số lượng được duyệt trở lại tồn kho của biến thể (SKU) tương ứng.
3. **Khi bị từ chối (`REJECTED`)**: Quản trị viên ghi rõ nguyên nhân từ chối vào ghi chú xử lý (`admin_note`); số lượng tồn kho không thay đổi.
4. Khi mọi yêu cầu trên đơn đã được xử lý xong: đơn chuyển sang `RETURNED` nếu có ít nhất 1 yêu cầu `APPROVED`, hoặc `RETURN_REJECTED` nếu toàn bộ yêu cầu đều bị `REJECTED`.',
           '2025-01-01 00:00:00',
           '2025-11-01 00:00:00'
    UNION ALL
    SELECT 1850000000000010004,
           'Chính sách vận chuyển (Phiên bản 2024 - Ngừng áp dụng)',
           'shipping-v1-2024',
           'SHIPPING',
           'INACTIVE',
           '# Chính sách vận chuyển (Phiên bản lưu trữ 2024)

> **Lưu ý**: Phiên bản này đã hết hiệu lực và được thay thế từ ngày `2025-01-01` bởi chính sách vận chuyển hiện hành (`shipping`).

- Áp dụng đồng giá giao hàng nội thành `25.000 ₫` và ngoại tỉnh `45.000 ₫` trong năm 2024.
- Chưa tách riêng phương thức giao hàng tiêu chuẩn (`STANDARD` **30.000 ₫**) và giao hàng nhanh (`EXPRESS` **55.000 ₫**) như phiên bản hiện hành.',
           '2024-06-01 00:00:00',
           '2025-01-01 00:00:00'
    UNION ALL
    SELECT 1850000000000010005,
           'Chính sách thanh toán (Phiên bản 2024 - Ngừng áp dụng)',
           'payment-v1-2024',
           'PAYMENT',
           'INACTIVE',
           '# Chính sách thanh toán (Phiên bản lưu trữ 2024)

> **Lưu ý**: Phiên bản này đã hết hiệu lực và được thay thế từ ngày `2025-01-01` bởi chính sách thanh toán hiện hành (`payment`).

- Chỉ hỗ trợ thanh toán tiền mặt khi nhận hàng (`COD`) và chuyển khoản thủ công trong giai đoạn thử nghiệm năm 2024.
- Đã được thay thế khi cửa hàng tích hợp cổng thanh toán trực tuyến `VNPAY` và cơ chế đối soát mã giảm giá tự động.',
           '2024-06-01 00:00:00',
           '2025-01-01 00:00:00'
    UNION ALL
    SELECT 1850000000000010006,
           'Chính sách trả hàng (Phiên bản 2024 - Ngừng áp dụng)',
           'return-v1-2024',
           'RETURN',
           'INACTIVE',
           '# Chính sách trả hàng (Phiên bản lưu trữ 2024)

> **Lưu ý**: Phiên bản này đã hết hiệu lực và được thay thế từ ngày `2025-01-01` bởi chính sách trả hàng hiện hành (`return`).

- Quy trình tiếp nhận trả hàng theo toàn bộ đơn qua email hỗ trợ trong vòng 3 ngày kể từ ngày nhận.
- Đã được thay thế bởi quy trình trả hàng theo từng dòng đơn hàng trong thời hạn **7 ngày** kèm yêu cầu chứng cứ ảnh trực tiếp trên hệ thống.',
           '2024-06-01 00:00:00',
           '2025-01-01 00:00:00'
)
SELECT p.id, p.title, p.slug, p.type, p.status, p.content, p.created_at, p.updated_at
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM policies AS pol
    WHERE pol.id = p.id
      AND BINARY pol.slug = BINARY p.slug
      AND pol.type = p.type
      AND pol.status = p.status
      AND BINARY pol.title = BINARY p.title
      AND BINARY pol.content = BINARY p.content
);

-- Kiểm tra phân bổ 6 chính sách: kỳ vọng 6 nhóm (mỗi cặp type + status có đúng 1 bản ghi).
SELECT type, status, COUNT(*) AS policy_count
FROM policies
WHERE id BETWEEN 1850000000000010001 AND 1850000000000010006
GROUP BY type, status
ORDER BY type, status;

-- Kiểm tra chi tiết nội dung và mốc thời gian của từng chính sách.
SELECT id, type, status, slug, title, CHAR_LENGTH(content) AS content_len, created_at, updated_at
FROM policies
WHERE id BETWEEN 1850000000000010001 AND 1850000000000010006
ORDER BY id;

-- Kiểm tra tính duy nhất của 3 slug đang hiển thị (kỳ vọng active_count = 1 cho mỗi slug).
SELECT slug, COUNT(*) AS active_count
FROM policies
WHERE status = 'ACTIVE'
  AND slug IN ('shipping', 'payment', 'return')
GROUP BY slug
ORDER BY slug;
