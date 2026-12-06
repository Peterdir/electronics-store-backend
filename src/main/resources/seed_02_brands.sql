-- Nhóm 02. Thương hiệu của cửa hàng (MySQL 8+, schema demo).
-- 16 hãng dành cho sản phẩm. Acer đang hoạt động, chờ nhập mẫu đầu tiên.
-- Nokia ngừng kinh doanh tại cửa hàng demo. Trạng thái chỉ áp dụng cho cửa hàng.
-- Logo sử dụng màu sắc nhận diện chính thức của từng thương hiệu qua Simple Icons CDN (cdn.simpleicons.org),
-- tối ưu độ tương phản khi hiển thị trên giao diện nền tối.
-- Sử dụng ON DUPLICATE KEY UPDATE logo để chạy lại vẫn cập nhật đè được logo đơn sắc cũ nếu đã nạp trước đó.

SET NAMES utf8mb4;

INSERT INTO brands (id, name, status, logo, created_at, updated_at)
WITH planned (id, name, status, logo) AS (
    SELECT 1850000000000002001, 'Apple', 'ACTIVE', 'https://cdn.simpleicons.org/apple/F5F5F7' UNION ALL
    SELECT 1850000000000002002, 'Samsung', 'ACTIVE', 'https://cdn.simpleicons.org/samsung/2D68FF' UNION ALL
    SELECT 1850000000000002003, 'Dell', 'ACTIVE', 'https://cdn.simpleicons.org/dell/0085C3' UNION ALL
    SELECT 1850000000000002004, 'Sony', 'ACTIVE', 'https://cdn.simpleicons.org/sony/FFFFFF' UNION ALL
    SELECT 1850000000000002005, 'Logitech', 'ACTIVE', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/17/Logitech_logo.svg/1280px-Logitech_logo.svg.png' UNION ALL
    SELECT 1850000000000002006, 'Asus', 'ACTIVE', 'https://cdn.simpleicons.org/asus/0078D7' UNION ALL
    SELECT 1850000000000002007, 'LG', 'ACTIVE', 'https://cdn.simpleicons.org/lg/E6004C' UNION ALL
    SELECT 1850000000000002008, 'Xiaomi', 'ACTIVE', 'https://cdn.simpleicons.org/xiaomi/FF6900' UNION ALL
    SELECT 1850000000000002009, 'Marshall', 'ACTIVE', 'https://www.marshall.com/mobify/bundle/3608/static/img/global/apple-touch-icon.png' UNION ALL
    SELECT 1850000000000002010, 'Lenovo', 'ACTIVE', 'https://cdn.simpleicons.org/lenovo/E2231A' UNION ALL
    SELECT 1850000000000002011, 'TP-Link', 'ACTIVE', 'https://cdn.simpleicons.org/tplink/4ACBD6' UNION ALL
    SELECT 1850000000000002012, 'SanDisk', 'ACTIVE', 'https://upload.wikimedia.org/wikipedia/commons/5/5f/SanDisk_2024_logo.svg' UNION ALL
    SELECT 1850000000000002013, 'Kingston', 'ACTIVE', 'https://cdn.simpleicons.org/kingstontechnology/E60028' UNION ALL
    SELECT 1850000000000002014, 'Razer', 'ACTIVE', 'https://cdn.simpleicons.org/razer/44D62C' UNION ALL
    SELECT 1850000000000002015, 'Huawei', 'ACTIVE', 'https://cdn.simpleicons.org/huawei/CF0A2C' UNION ALL
    SELECT 1850000000000002016, 'NETGEAR', 'ACTIVE', 'https://cdn.simpleicons.org/netgear/9B51E0' UNION ALL
    SELECT 1850000000000002017, 'Acer', 'ACTIVE', 'https://cdn.simpleicons.org/acer/83B81A' UNION ALL
    SELECT 1850000000000002018, 'Nokia', 'INACTIVE', 'https://cdn.simpleicons.org/nokia/2E6BFF'
)
SELECT p.id, p.name, p.status, p.logo, '2025-01-01 00:00:00',
       CASE WHEN p.status = 'INACTIVE' THEN '2025-11-01 00:00:00' ELSE '2025-01-01 00:00:00' END
FROM planned AS p
ON DUPLICATE KEY UPDATE
    logo = VALUES(logo),
    status = VALUES(status),
    updated_at = VALUES(updated_at);

-- Kết quả trong dải ID của nhóm là 17 ACTIVE và 1 INACTIVE.
SELECT status, COUNT(*) AS brand_count
FROM brands
WHERE id BETWEEN 1850000000000002001 AND 1850000000000002018
GROUP BY status;

-- Kiểm tra logo các thương hiệu.
SELECT id, name, status, logo
FROM brands
WHERE id BETWEEN 1850000000000002001 AND 1850000000000002018
ORDER BY id;
