-- Nhóm 01. Danh mục cửa hàng điện tử (MySQL 8+, schema demo do Hibernate tạo).
-- 11 danh mục dành cho 180 mẫu. Máy chiếu chờ mở bán. Máy nghe nhạc MP3 đã ngừng kinh doanh.
-- Ảnh danh mục sử dụng ảnh chụp thiết bị thật độ phân giải cao (HTTPS Unsplash CDN, w=800, q=85),
-- hiển thị nổi bật trên giao diện nền tối tương tự phong cách FPT Shop.
-- Sử dụng ON DUPLICATE KEY UPDATE image_url để chạy lại vẫn cập nhật đè được icon cũ nếu đã nạp trước đó.

SET NAMES utf8mb4;

INSERT INTO categories (id, name, status, image_url, created_at, updated_at)
WITH planned (id, name, status, image_url) AS (
    SELECT 1850000000000001001, 'Điện thoại', 'ACTIVE', 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=800&q=85' UNION ALL -- 24 mẫu
    SELECT 1850000000000001002, 'Laptop', 'ACTIVE', 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=800&q=85' UNION ALL -- 22 mẫu
    SELECT 1850000000000001003, 'Máy tính bảng', 'ACTIVE', 'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?auto=format&fit=crop&w=800&q=85' UNION ALL -- 12 mẫu
    SELECT 1850000000000001004, 'Âm thanh', 'ACTIVE', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=800&q=85' UNION ALL -- 22 mẫu
    SELECT 1850000000000001005, 'Bàn phím & Chuột', 'ACTIVE', 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&fit=crop&w=800&q=85' UNION ALL -- 20 mẫu
    SELECT 1850000000000001006, 'Màn hình', 'ACTIVE', 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?auto=format&fit=crop&w=800&q=85' UNION ALL -- 12 mẫu
    SELECT 1850000000000001007, 'Đồng hồ thông minh', 'ACTIVE', 'https://images.unsplash.com/photo-1546868871-7041f2a55e12?auto=format&fit=crop&w=800&q=85' UNION ALL -- 8 mẫu
    SELECT 1850000000000001008, 'Webcam & Micro', 'ACTIVE', 'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?auto=format&fit=crop&w=800&q=85' UNION ALL -- 12 mẫu
    SELECT 1850000000000001009, 'Lưu trữ', 'ACTIVE', 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?auto=format&fit=crop&w=800&q=85' UNION ALL -- 14 mẫu
    SELECT 1850000000000001010, 'Thiết bị mạng', 'ACTIVE', 'https://images.unsplash.com/photo-1606904825846-647eb07f5be2?auto=format&fit=crop&w=800&q=85' UNION ALL -- 14 mẫu
    SELECT 1850000000000001011, 'Sạc & Cáp', 'ACTIVE', 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?auto=format&fit=crop&w=800&q=85' UNION ALL -- 20 mẫu
    SELECT 1850000000000001012, 'Máy chiếu', 'ACTIVE', 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?auto=format&fit=crop&w=800&q=85' UNION ALL -- 0 mẫu
    SELECT 1850000000000001013, 'Máy nghe nhạc MP3', 'INACTIVE', 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=800&q=85' -- 0 mẫu
)
SELECT p.id, p.name, p.status, p.image_url, '2025-01-01 00:00:00',
       CASE
           WHEN p.status = 'INACTIVE'
               THEN '2025-11-01 00:00:00'
           ELSE '2025-01-01 00:00:00'
       END
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    status = VALUES(status),
    updated_at = VALUES(updated_at);

-- Kết quả mong đợi trong dải ID của nhóm là 12 ACTIVE và 1 INACTIVE.
SELECT status, COUNT(*) AS category_count
FROM categories
WHERE id BETWEEN 1850000000000001001 AND 1850000000000001013
GROUP BY status;

-- Kiểm tra hình ảnh danh mục.
SELECT id, name, status, image_url
FROM categories
WHERE id BETWEEN 1850000000000001001 AND 1850000000000001013
ORDER BY id;
