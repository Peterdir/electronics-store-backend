# Kế hoạch sinh dữ liệu MySQL cho cửa hàng điện tử

Bộ dữ liệu đề xuất gồm **18 loại thiết bị và phụ kiện, 180 mẫu sản phẩm, khoảng 540 SKU và 5.000 đơn hàng trong 12 tháng**, phủ 20 bảng MySQL mà backend đang ánh xạ. Mục tiêu là có thể đăng nhập, chọn mua một cấu hình thật, thanh toán, hủy đơn, yêu cầu trả từng món và đối soát báo cáo trên cùng một bộ dữ liệu. Quy mô và tỷ lệ dưới đây là chỉ tiêu thiết kế cho môi trường demo và kiểm thử.

Đầu ra của giai đoạn triển khai là **một tệp `seed_ecommerce_full.sql`**. Tệp chứa dữ liệu, mốc thời gian, chú thích để tra cứu các ca mẫu và phần đối soát. Backend hiện dùng Hibernate với `ddl-auto=update`. Tệp SQL sẽ nạp vào schema đã được đúng phiên bản ứng dụng khởi tạo. Seed hiện có chứa 20 mẫu sản phẩm, một số ảnh dùng localhost và logo dùng placeholder. Seed mới cần có thể chạy độc lập trên schema demo trống. [Cấu hình JPA](src/main/resources/application.properties) · [Seed hiện có](src/main/resources/seed_products.sql)

## 1. Quy mô theo bảng

| Bảng MySQL | Mục tiêu | Dữ liệu cần nhìn thấy sau khi nạp |
|---|---:|---|
| `categories` | 13 | 11 danh mục có hàng, 1 danh mục đang hoạt động còn trống, 1 danh mục ngừng hoạt động |
| `brands` | 18 | Hãng có nhiều sản phẩm, hãng ít sản phẩm, hãng chưa có sản phẩm, hãng ngừng hoạt động. Logo đúng hãng |
| `products` | 180 | 156 đang bán, 14 ngừng bán, 10 ẩn. Có sản phẩm mới, bán chạy, chưa bán, hết hàng và chưa có đánh giá |
| `product_variants` | Khoảng 540 | Mỗi mẫu có ít nhất 1 SKU thật về cấu hình, mã nội bộ duy nhất kể cả khi so sánh không phân biệt hoa thường. Có SKU đang bán và ngừng bán |
| `product_images` | Ít nhất 540 ảnh cấp sản phẩm, thêm ảnh cấp SKU theo nguồn | Mỗi mẫu có ảnh chính và ít nhất 2 góc khác. SKU có ảnh đại diện đúng ngoại hình |
| `inventories` | Bằng số SKU | Mỗi SKU có đúng một dòng tồn. Dành SKU có tồn 0, 1, 10, 11 và SKU dư hàng để thử bộ lọc |
| `inventory_history` | Tính từ giao dịch | Xuất lúc đặt, nhập lại lúc hủy, nhập bổ sung, điều chỉnh giảm. Số dòng phát sinh theo từng sự kiện |
| `users` | 812 | 800 khách hàng, 2 quản trị viên, 3 quản lý, 7 nhân viên |
| `addresses` | Khoảng 1.100 | Khách chưa lưu địa chỉ, có một địa chỉ, có nhiều địa chỉ và có người nhận khác chủ tài khoản |
| `policies` | 6 | Chính sách giao hàng, thanh toán, trả hàng. Mỗi loại có bản đang hiển thị và bản cũ ngừng hiển thị |
| `coupons` | 48 | Đủ hai cách tính tiền, sáu nhóm tình trạng sử dụng và các giỏ hàng ở ngưỡng áp dụng |
| `carts` | 560 | Có giỏ trống, giỏ hợp lệ và giỏ cần cập nhật. Một khách có tối đa một giỏ |
| `cart_items` | Khoảng 1.400 | Mỗi cặp giỏ và SKU là một dòng. Có cùng mẫu nhưng khác SKU trong một giỏ |
| `wishlists` | Khoảng 2.400 | Cặp khách và sản phẩm duy nhất. Có món yêu thích chưa mua, đã mua và sau đó ngừng bán |
| `orders` | 5.000 | 4.000 đơn thành viên, 1.000 đơn khách vãng lai. Đủ 8 trạng thái đơn |
| `order_items` | Khoảng 12.000 | 1–6 dòng mỗi đơn. Có mua nhiều chiếc của một SKU, nhiều SKU cùng mẫu và đơn kết hợp nhiều ngành hàng |
| `transaction_logs` | Theo lượt phản hồi VNPAY | Có thanh toán thành công ngay, hủy, thất bại, thử lại thành công và đơn còn chờ phản hồi |
| `return_requests` | 400 trên 300 đơn | 120 yêu cầu chờ xử lý, 180 được duyệt, 100 bị từ chối. Có trả một phần số lượng và nhiều yêu cầu trên cùng đơn |
| `return_request_images` | Theo lý do và ca mẫu | 0–5 ảnh mỗi yêu cầu. Có yêu cầu đúng 1 và đúng 5 ảnh. Thứ tự ảnh bắt đầu từ 0 |
| `reviews` | 1.200 | Đủ 1–5 sao, có ảnh, chỉ chấm điểm, có phản hồi của cửa hàng, bị ẩn và đã xóa mềm |

## 2. Sản phẩm và thông số kỹ thuật

Phân bổ 120 mẫu cho 9 loại ban đầu và 60 mẫu cho 9 loại bổ sung. Điện thoại và laptop có nhiều mẫu để thử tìm kiếm, phân trang và so sánh. Nhóm sạc, cáp và lưu trữ cung cấp mặt hàng mua kèm ở nhiều mức giá để thử điều kiện dùng mã và trả riêng một phần đơn. Mỗi mẫu bắt đầu từ mã model hoặc mã thương mại của hãng. Chỉ tạo các tổ hợp thuộc tính mà hãng thực sự bán.

| Danh mục trong MySQL | Loại thiết bị hoặc phụ kiện | Số mẫu | Thông số cần đối chiếu với hãng | Thuộc tính có thể phân biệt SKU |
|---|---|---:|---|---|
| Điện thoại | Điện thoại | 24 | SoC, màn hình, tần số quét, camera, kết nối, cổng sạc | Màu, bộ nhớ trong, RAM |
| Laptop | Laptop | 22 | Mã cấu hình, CPU, GPU, màn hình, RAM, SSD, cổng, trọng lượng | CPU/GPU/RAM/SSD, màu, layout |
| Máy tính bảng | Máy tính bảng | 12 | Chip, màn hình, kích thước, cổng, bút tương thích, chuẩn kết nối | Màu, dung lượng, Wi-Fi hoặc Cellular |
| Âm thanh | Tai nghe | 14 | Kiểu đeo, driver, kết nối, codec, chống ồn, pin theo điều kiện đo | Màu, hộp sạc, đầu nối |
| Âm thanh | Loa | 8 | Cấu hình driver, công suất nếu công bố, nguồn điện, kết nối, kích thước | Màu, lớp hoàn thiện |
| Bàn phím & Chuột | Bàn phím | 10 | Kích thước bố cục, layout, switch, kết nối, đèn nền, khả năng thay switch | Layout, switch, màu |
| Bàn phím & Chuột | Chuột | 10 | Cảm biến, dải DPI, số nút, kết nối, khối lượng, nguồn điện | Màu, phiên bản kết nối |
| Màn hình | Màn hình | 12 | Kích thước, tấm nền, độ phân giải gốc, tần số quét, độ sáng, cổng, VESA | Phiên bản chân đế hoặc màu nếu hãng có bán |
| Đồng hồ thông minh | Đồng hồ thông minh | 8 | Kích thước vỏ, màn hình, cảm biến, GPS, khả năng kháng nước, pin theo chế độ | Cỡ vỏ, vật liệu, màu, GPS hoặc LTE |
| Webcam & Micro | Webcam | 6 | Độ phân giải và tốc độ khung hình theo từng chế độ, góc nhìn, lấy nét, đầu nối | Màu, phiên bản có phụ kiện đi kèm |
| Webcam & Micro | Micro USB | 6 | Loại đầu thu, hướng thu, tần số lấy mẫu, độ sâu bit, cổng tai nghe | Màu, bộ kèm chân hoặc tay đỡ |
| Lưu trữ | SSD di động | 8 | Chuẩn giao tiếp, tốc độ đọc/ghi theo dung lượng, kích thước, độ bền nếu công bố | Dung lượng, màu |
| Lưu trữ | Thẻ nhớ | 6 | Kích thước thẻ, giao tiếp, cấp tốc độ, tốc độ đọc/ghi theo dung lượng | Dung lượng, bộ kèm đầu đọc hoặc adapter |
| Thiết bị mạng | Router Wi-Fi | 8 | Chuẩn Wi-Fi, băng tần, tốc độ danh định mỗi băng tần, số và tốc độ cổng WAN/LAN | Phiên bản phần cứng nếu có mã bán riêng |
| Thiết bị mạng | Bộ Wi-Fi mesh | 6 | Chuẩn Wi-Fi, băng tần, kết nối giữa các nút, cổng Ethernet | Bộ 1, 2 hoặc 3 nút theo quy cách đóng gói |
| Sạc & Cáp | Củ sạc | 8 | Chuẩn sạc, số cổng, công suất từng cổng và khi dùng đồng thời | Màu, loại phích, bộ kèm cáp |
| Sạc & Cáp | Cáp USB-C | 6 | Đầu nối hai đầu, công suất sạc, tốc độ dữ liệu, hỗ trợ xuất hình nếu có | Chiều dài, màu |
| Sạc & Cáp | Pin sạc dự phòng | 6 | Dung lượng danh định, năng lượng Wh, công suất vào/ra, số cổng, trọng lượng | Màu, dung lượng nếu cùng dòng |

Mỗi sản phẩm liên kết với một danh mục qua `category_id`. Tên loại chi tiết dùng trong tên sản phẩm và bộ thông số để phân biệt các mặt hàng cùng danh mục. Mỗi loại có ít nhất 3 mẫu đang bán và còn hàng để người dùng so sánh. Với mesh, bộ hai nút là một SKU đóng gói sẵn. Khách mua một bộ tạo dòng đơn có số lượng 1 và khi trả nguyên bộ thì kho nhận lại 1 bộ. [Ánh xạ danh mục](src/main/java/com/ecommerce/backend/modules/category/entity/Category.java) · [Ánh xạ sản phẩm](src/main/java/com/ecommerce/backend/modules/product/entity/Product.java)

**Quy tắc đặt tên.** Tên cấp sản phẩm gồm loại hàng, hãng, dòng, mã model và đặc điểm chung giúp người mua nhận diện. Ví dụ, **Màn hình Dell UltraSharp U2724D 27 inch QHD 120 Hz** có thể lưu các trường chung như kích thước 27 inch, độ phân giải 2560 × 1440 và tấm nền IPS Black. Với sản phẩm có nhiều dung lượng, tên cấp sản phẩm dùng chung cho các SKU và dung lượng xuất hiện ở bộ chọn biến thể. [Thông số U2724D của Dell](https://www.dell.com/en-us/shop/monitors/apd/dell-ultrasharp-27-monitor-u2724d/u2724d_monitor/-)

**Cách lưu.** `products.specification` chứa đối tượng JSON với khóa thống nhất giữa các mẫu cùng loại để so sánh được. Ví dụ, màn hình dùng `screenSizeInches`, `resolution`, `refreshRateHz`, `panelType`. `product_variants.attributes` chứa đúng giá trị dùng để chọn SKU, ví dụ `color`, `storage`, `layout`. Chuẩn hóa đơn vị và cách ghi trước khi sinh. Các trị số phụ thuộc cấu hình phải gắn với đúng SKU. Thông số chưa được hãng công bố thì bỏ trường đó. Mô tả tiếng Việt viết riêng cho từng mẫu và nằm trong độ dài cột thực. Giá bán là giá VND giả lập cho demo. Chọn `base_price` bằng giá SKU đang bán thấp nhất khi có SKU đang bán, dùng giá SKU thấp nhất cho sản phẩm đã ngừng toàn bộ. Checkout lấy giá từ SKU. [Entity sản phẩm](src/main/java/com/ecommerce/backend/modules/product/entity/Product.java) · [Service sản phẩm](src/main/java/com/ecommerce/backend/modules/product/service/ProductServiceImpl.java)

**Ảnh sản phẩm.** Với mỗi mẫu, ghi nhận trang hãng, mã model, phiên bản màu, URL ảnh gốc và vai trò của ảnh trong danh sách nguồn dùng khi sinh SQL. Ưu tiên ảnh sản phẩm chính diện, góc nghiêng và mặt sau hoặc chi tiết cổng. Chọn ảnh gốc sắc nét nhất có thể nhúng, ưu tiên cạnh dài từ 1.600 px và kiểm tra bằng kích thước ảnh giải mã thực tế. Mỗi URL phải dùng HTTPS, trả ảnh hợp lệ khi tải trực tiếp và hiển thị được từ trang demo. Kiểm tra redirect, ảnh sai màu, ảnh trùng giữa các góc, ảnh có watermark, URL có token hết hạn và giới hạn độ dài cột. Nếu nguồn chính bị chặn hoặc chỉ có thumbnail, tìm ảnh chính thức khác hoặc dùng nguồn phân phối được phép. Ví dụ có thể lấy danh tính model và lần theo thư viện ảnh của hãng cho **Chuột không dây Logitech MX Master 3S for Business**. [Trang sản phẩm Logitech](https://www.logitech.com/en-eu/business/shop/p/mx-master-3s-business-wireless-mouse.910-006582) · [Ảnh thư viện trên CDN Logitech](https://resource.logitech.com/content/dam/logitech/en/products/mice/mx-master-3s-business-wireless-mouse/gallery/mx-master-3s-for-business-gallery-1.png)

**Ánh xạ ảnh.** Gallery chung dùng `product_images.product_variant_id IS NULL` và đúng một ảnh chính cấp sản phẩm. Gallery theo màu dùng cả `product_id` và `product_variant_id` của cùng một mẫu. Đặt `product_variants.image_url` cho từng SKU vì giỏ hàng và ảnh chụp tại lúc đặt đơn đọc trực tiếp cột này. Hai SKU chỉ khác dung lượng có thể dùng cùng ảnh khi ngoại hình giống nhau. Kiểm tra cả danh sách sản phẩm, chi tiết SKU, giỏ và lịch sử đơn. [Mapper sản phẩm](src/main/java/com/ecommerce/backend/modules/product/mapper/ProductMapper.java) · [Checkout](src/main/java/com/ecommerce/backend/modules/order/service/CheckoutServiceImpl.java)

## 3. Khách hàng và dữ liệu trước khi mua

- **Tài khoản.** Trong 800 khách, đề xuất 720 `ACTIVE`, 48 `PENDING`, 32 `INACTIVE`. Có khách mới chưa mua, khách mua một lần, khách quay lại và khách bị khóa sau khi đã có đơn. Dùng tên tiếng Việt giả lập, email riêng trên miền `example.com` và mật khẩu demo được mã hóa BCrypt. Dành tài khoản dễ tra cứu cho từng vai trò và từng ca cần thao tác. Token xác thực email, đặt lại mật khẩu và danh sách token đăng xuất do Redis quản lý.
- **Địa chỉ.** Điền tên người nhận, điện thoại, tỉnh/thành, quận/huyện, phường/xã và địa chỉ cụ thể theo cấu trúc DTO. Mỗi sổ có địa chỉ sẽ có đúng một địa chỉ mặc định trong bộ mẫu. Có một đơn cũ mà thông tin người nhận khác địa chỉ hiện tại để thử việc giữ lịch sử giao hàng.
- **Giỏ hàng.** Dành giỏ trống, giỏ một món, nhiều món, đúng lượng còn lại, SKU đã ngừng bán, hết hàng và giỏ có số lượng lớn hơn tồn hiện tại vì tồn đã giảm sau lúc thêm. Đặt sẵn một giỏ đủ điều kiện dùng mã và một giỏ thiếu đúng 1 đồng. Khách vãng lai gửi danh sách mua trực tiếp khi checkout.
- **Yêu thích và chính sách.** Tạo khách chưa có món yêu thích, khách có một món, nhiều món và sản phẩm được nhiều khách yêu thích. Dùng các slug đang hiển thị `shipping`, `payment`, `return` cùng các slug riêng cho bản cũ. Nội dung chính sách demo nêu đúng hai mức phí giao hàng và thời hạn trả 7 ngày.

## 4. Đơn hàng và thanh toán

| Trạng thái đơn cuối cùng | Số đơn | Ca nghiệp vụ cần chuẩn bị |
|---|---:|---|
| `PENDING` | 260 | COD vừa đặt, VNPAY chờ thanh toán, VNPAY đã thanh toán chờ xử lý |
| `PROCESSING` | 220 | Đã tiếp nhận chuẩn bị hàng. Dành một số đơn để khách hoặc quản trị viên hủy |
| `SHIPPED` | 220 | Đã giao cho vận chuyển. Có đơn dùng để kiểm tra thao tác hủy bị chặn |
| `DELIVERED` | 3.370 | COD và VNPAY, đơn mới giao còn hạn trả, vừa quá hạn, có và chưa có đánh giá |
| `CANCELLED` | 630 | Hủy từ chờ xác nhận hoặc đang xử lý, hủy bởi khách hoặc quản trị viên. Có lý do, thời điểm và lượng hoàn kho |
| `RETURN_REQUESTED` | 120 | Còn ít nhất một dòng hàng có yêu cầu đang chờ |
| `RETURNED` | 130 | Có yêu cầu được duyệt và mọi yêu cầu đã được xử lý |
| `RETURN_REJECTED` | 50 | Tất cả yêu cầu trên đơn đều bị từ chối |

1. **Tạo giao dịch.** Phân bổ dự kiến 3.000 COD và 2.000 VNPAY, có cả hai phương thức cho khách thành viên và vãng lai. Thành viên có ca mua từ giỏ, mua ngay, dùng sổ địa chỉ và nhập địa chỉ mới. Guest có `user_id = NULL`, thông tin người nhận và ca có hoặc thiếu email liên hệ. Với thành viên, thử email mặc định và email liên hệ khác. Mua từ giỏ xóa dòng giỏ sau khi đặt thành công. Mua ngay giữ giỏ hiện hữu. Loại đường vào checkout được ghi trong chú thích ca mẫu vì đơn không có cột lưu thông tin này.
2. **Chụp dữ liệu tại lúc đặt.** Lưu tên sản phẩm, SKU, URL ảnh, đơn giá, số lượng và thành tiền ngay trên `order_items`. Tạo một mẫu có giá sau này thay đổi để chứng minh đơn cũ giữ đúng đơn giá. Gộp cùng SKU khi đầu vào mua ngay lặp dòng. Hai SKU khác màu trên cùng đơn vẫn tách dòng.
3. **Tính tiền.** Thành tiền dòng bằng đơn giá nhân số lượng. `subtotal` là tổng các dòng. Giao tiêu chuẩn 30.000 ₫, giao nhanh 55.000 ₫. `total_price = GREATEST(0, subtotal + shipping_fee - discount_amount)`. Ví dụ mua 2 món giá 499.000 ₫ và 1 món giá 1.490.000 ₫, dùng mã 8% và giao tiêu chuẩn sẽ có tiền hàng 2.488.000 ₫, giảm 199.040 ₫ và thanh toán **2.318.960 ₫**.
4. **Theo dõi thanh toán.** Checkout tạo `PENDING/UNPAID`. Phản hồi VNPAY thành công có cả hai mã bằng `00` và đưa thanh toán sang `PAID`. Tạo riêng ca khách hủy tại cổng (mã phản hồi `24`), lần thất bại vẫn `UNPAID`, hai lần thử khác nhau rồi thành công và ca chưa có phản hồi. `vnp_txn_ref` bằng ID đơn dạng chuỗi, `transaction_logs.amount` bằng số VND thực. Đầu vào VNPAY dùng số tiền nhân 100. Kiểm tra gửi lại cùng callback chỉ giữ một log.
5. **Hủy và hoàn.** Hủy trước khi giao vận hoàn đủ số lượng từng SKU. Đơn đã trả tiền chuyển sang `PENDING_REFUND`. Backend hiện chuyển sang `PAID` ở luồng VNPAY. Luồng giao thành công của COD chỉ đổi trạng thái đơn, nên có ca `DELIVERED/UNPAID`. Enum có `REFUNDED` nhưng chưa thấy thao tác hoàn tất hoàn tiền. Trong bộ mô phỏng luồng thật, số đơn `REFUNDED` kỳ vọng bằng 0, bộ lọc trạng thái này có thể được thử với kết quả rỗng. [Trạng thái đơn](src/main/java/com/ecommerce/backend/modules/order/enums/OrderStatus.java) · [Hủy và cập nhật đơn](src/main/java/com/ecommerce/backend/modules/order/service/OrderAdminServiceImpl.java) · [Xử lý VNPAY](src/main/java/com/ecommerce/backend/modules/payment/service/VnPayServiceImpl.java)

## 5. Mã giảm giá

Chia 48 mã thành 24 mã `PERCENTAGE` và 24 mã `FIXED_AMOUNT`. Tại thời điểm nạp, bố trí 24 mã đang dùng còn nhiều lượt, 6 mã còn đúng một lượt, 6 mã đã hết lượt, 6 mã hết hạn, 4 mã chưa bắt đầu và 2 mã bị tắt. Các nhóm này có thể nhận diện độc lập. Dành các mã đã dùng cho những đơn có thời điểm đặt nằm trong thời gian hiệu lực của mã.

| Ca mẫu | Dữ liệu chuẩn bị | Kết quả đối chiếu |
|---|---|---|
| Chạm ngưỡng | Ba giỏ lần lượt thấp hơn 1 ₫, bằng và cao hơn 1 ₫ so với `min_order_value` | So sánh trên tiền hàng trước phí vận chuyển. Hai giỏ sau dùng được mã |
| Làm tròn phần trăm | Tiền hàng 1.000.005 ₫ và mã 10% | Giảm 100.001 ₫ theo `HALF_UP` đến đồng |
| Mức cố định lớn hơn tiền hàng | Tiền hàng 199.000 ₫, mã giảm 300.000 ₫, giao chuẩn | Giảm 199.000 ₫, còn phải trả 30.000 ₫ |
| Cạnh thời gian | Mã có thời điểm bắt đầu và kết thúc đã biết | Kiểm tra trước, đúng và sau mỗi mốc bằng đồng hồ kiểm thử cố định |
| Lượt cuối | Hai khách có giỏ đủ điều kiện dùng cùng một mã còn một lượt | Khi chạy đồng thời chỉ một checkout thành công. Đơn thất bại không trừ kho |
| Mã bị từ chối | Tắt, hết hạn, chưa bắt đầu, hết lượt, mã không tồn tại | API từ chối. Không phát sinh đơn, xuất kho hoặc tăng lượt |
| Đơn sau đó bị hủy hoặc trả | Đơn có `coupon_code` đã đặt thành công trước khi bị hủy hoặc trả | `used_count` vẫn tính đơn này. Chụp `discount_amount` tại thời điểm đặt |

Đơn không dùng mã có `coupon_code = NULL` và `discount_amount = 0`. Để đối soát được `used_count` trong bộ seed, giữ mã duy nhất và bảo toàn chuỗi mã qua lịch sử. [Tính tiền và kiểm tra mã](src/main/java/com/ecommerce/backend/modules/order/service/CheckoutServiceImpl.java) · [Cập nhật lượt dùng](src/main/java/com/ecommerce/backend/modules/coupon/repository/CouponRepository.java)

## 6. Yêu cầu trả hàng và tồn kho

Backend thực hiện trả theo **dòng đơn hàng**. Mỗi yêu cầu thuộc về thành viên đã mua, liên kết đúng đơn và đúng dòng, có số lượng từ 1 đến số đã mua. Một dòng chỉ được mở một yêu cầu, kể cả sau khi bị từ chối. Thời hạn là 7 ngày từ mốc giao. Ghi rõ `return_deadline` cho các ca cần thao tác và giữ nguyên hạn sau khi xử lý. Ca đã xử lý từ lâu vẫn hợp lệ nếu thời điểm gửi yêu cầu nằm trong hạn. Nghiệp vụ hiện lưu yêu cầu trả hàng và xử lý tồn kho. Việc gửi sản phẩm thay thế chưa có thực thể hoặc luồng xử lý tương ứng.

| Nhóm đơn | Yêu cầu cơ sở | Yêu cầu thêm trên các dòng khác | Kết quả |
|---|---|---|---|
| 120 đơn còn chờ | 120 `PENDING` | 30 `APPROVED`, 20 `REJECTED` | Đơn có cả chờ và đã duyệt vẫn là `RETURN_REQUESTED` |
| 130 đơn đã trả | 130 `APPROVED` | 20 `APPROVED`, 30 `REJECTED` | Đơn có cả duyệt và từ chối là `RETURNED` sau khi xử lý hết |
| 50 đơn bị từ chối | 50 `REJECTED` | 0 | Trạng thái đơn là `RETURN_REJECTED` |

- **Chứng cứ.** Hai lý do chính xác là “Sản phẩm bị lỗi hoặc không hoạt động” và “Sản phẩm bị hư hỏng, móp méo hoặc vỡ” cần 1–5 ảnh. Tạo lý do khác có và không có ảnh. Ảnh minh họa phải khớp mô tả, truy cập được trên môi trường demo và sắp từ 0 theo `display_order`. Ca từ chối có `admin_note` nêu nguyên nhân cụ thể.
- **Thao tác thử.** Dành riêng đơn vừa giao chưa gửi yêu cầu, đơn quá hạn, dòng đã có yêu cầu và đơn nhiều dòng. Thử trả 1 trong 3 chiếc, trả toàn bộ một dòng, sai chủ đơn, số lượng 0 hoặc vượt số mua, thiếu ảnh bắt buộc, gửi 6 ảnh và xử lý yêu cầu lần hai. Dữ liệu ban đầu của các ca bị từ chối vẫn phải hợp lệ để đo được tác động thực của API.
- **Kho.** Mô phỏng sự kiện theo thời gian cho từng SKU. Tồn cuối bằng tồn ban đầu cộng nhập và điều chỉnh tăng, trừ điều chỉnh giảm và số đã đặt, cộng số hoàn khi hủy và số trả đã duyệt. Ghi lịch sử xuất lúc checkout, lịch sử nhập khi hủy và các thao tác điều chỉnh được service ghi nhận. Cả `ADD` và `DEDUCT` đều lưu độ lớn dương ở `quantity_changed`. Trường `action` chưa gắn `@Enumerated(STRING)`, nên phải đối chiếu DDL thực và mã thứ tự enum (`ADD=0`, `DEDUCT=1` theo khai báo hiện tại) trước khi ghi.
- **Đối soát kho trả.** Duyệt trả cộng đúng số được duyệt vào tồn và giữ trạng thái thanh toán hiện có. Service duyệt trả hiện chỉ cập nhật số tồn. Khi kiểm `final_stock`, cộng cả lượng trả đã duyệt vào đúng thời điểm giữa hai lần ghi lịch sử. Ca chờ và ca từ chối không làm đổi tồn. Cần có SKU mà lần thay đổi cuối là duyệt trả để bắt lỗi đối soát chỉ dựa vào dòng lịch sử cuối. [Xử lý trả hàng](src/main/java/com/ecommerce/backend/modules/returnrequest/service/ReturnRequestServiceImpl.java) · [Trạng thái tổng hợp của đơn](src/main/java/com/ecommerce/backend/modules/order/entity/Order.java) · [Lịch sử kho](src/main/java/com/ecommerce/backend/modules/inventory/entity/InventoryHistory.java)

## 7. Đánh giá và báo cáo

- **Đánh giá.** Gắn 1.200 đánh giá với dòng đã giao của chính người mua, bao gồm đơn đã đi qua quy trình trả. Khớp đủ khách, sản phẩm, SKU và dòng đơn. Đề xuất 1.050 công khai, 100 ẩn, 50 xóa mềm. Dành một dòng có đánh giá đã xóa để thử viết lại và một dòng có đánh giá đang ẩn để thử chặn gửi trùng. Mỗi cặp khách và dòng đơn chỉ có tối đa một đánh giá chưa xóa. Các ca có ảnh dùng ảnh demo tồn tại, đúng dạng URL do dịch vụ lưu tệp trả về. `average_rating` là trung bình đánh giá đang công khai, bằng 0 khi chưa có đánh giá công khai. [Service đánh giá](src/main/java/com/ecommerce/backend/modules/review/service/ReviewServiceImpl.java)
- **Phân bố thời gian.** Chốt một mốc chạy cho toàn bộ seed. Rải lịch sử 12 tháng, gồm ngày thường, cuối tuần, đợt bán cao điểm, ngày không có đơn và ngày chỉ có đơn hủy. Đặt các ca cần thao tác trong 30 ngày gần nhất, đặc biệt là đơn mới giao còn hạn trả và mã sắp hết hạn. Mọi mốc tạo tài khoản, mở bán, đặt, giao, trả và đánh giá phải theo đúng thứ tự. Đồng bộ cách hiểu ngày của JVM và MySQL khi kiểm báo cáo, có ca ngay hai phía của nửa đêm giờ Việt Nam.
- **Doanh thu.** Dashboard đếm tất cả đơn được tạo trong kỳ. Công thức doanh thu tính các đơn `DELIVERED` hoặc các đơn `PAID` có trạng thái khác `CANCELLED` và `RETURNED`, nhóm theo ngày tạo đơn. Báo cáo doanh thu chỉ đếm tập đơn đạt điều kiện này. Dành cùng một ngày có COD đã giao, VNPAY đã thu nhưng đang xử lý, đơn đã trả và đơn đã hủy để đối chiếu từng khoản. Kiểm thêm một khoảng ngày hoàn toàn trống cho preview và xuất CSV. [Truy vấn doanh thu](src/main/java/com/ecommerce/backend/modules/order/repository/OrderRepository.java) · [Xuất báo cáo](src/main/java/com/ecommerce/backend/modules/report/service/ReportServiceImpl.java)

## 8. Thứ tự sinh và tiêu chí nghiệm thu

1. **Chốt schema đích.** Trên MySQL demo do ứng dụng khởi tạo, lấy `SHOW CREATE TABLE` cho 20 bảng. Kiểm tên cột, kiểu enum, JSON, độ dài URL và mô tả, độ chính xác tiền, khóa ngoại, unique và cột bắt buộc. Dùng `utf8mb4`. Chuẩn bị ID `BIGINT` cố định tương thích `@Tsid`, có thể tra được theo ca mẫu. Khi đi qua JavaScript, giữ ID dưới dạng chuỗi để bảo toàn số nguyên lớn.
2. **Chốt danh mục thật.** Đối chiếu model, cấu hình, tên, ảnh và thông số cho từng mẫu. Kiểm tất cả URL riêng biệt bằng tải và giải mã ảnh. Đếm đủ 18 loại trong 11 danh mục có hàng, 180 mẫu và ít nhất 3 mẫu đang bán còn hàng mỗi loại. Kiểm trang so sánh, bộ chọn SKU theo màu, dung lượng, chiều dài cáp và số nút mesh. Chỉ xuất catalog khi toàn bộ mẫu đạt yêu cầu.
3. **Sinh dữ liệu nền.** Tạo hãng, danh mục, người dùng, chính sách, mã, sản phẩm, biến thể, ảnh, bản ghi tồn ban đầu, địa chỉ và giỏ. Cấp tài khoản và SKU riêng cho các ca thử có thể làm thay đổi dữ liệu như mua hết chiếc cuối hoặc dùng hết lượt mã.
4. **Sinh các giao dịch có liên hệ.** Chốt trước số lượng theo ma trận. Tạo đơn, dòng đơn, log thanh toán, yêu cầu trả, ảnh trả và đánh giá theo trình tự thời gian. Từng nghiệp vụ cập nhật tồn, lịch sử kho và lượt mã cùng lúc trong mô hình sinh. Cuối cùng tính điểm trung bình và tạo trạng thái giỏ, yêu thích đúng với lịch sử. Dùng cùng hạt giống và mốc thời gian để tái tạo kết quả.
5. **Đóng gói một tệp SQL.** Ghi rõ phiên bản MySQL đã kiểm thử, mốc chạy và tên schema demo cần chọn khi import. Phần chú thích đầu tệp có bảng tra tài khoản, SKU, mã, ID đơn hoặc dòng đơn, thao tác và kết quả mong đợi. Nạp theo thứ tự khóa ngoại, chia lô INSERT và dùng transaction cho dữ liệu. Kiểm xung đột trước khi ghi. Chạy lại cùng bản seed đã nạp đủ thì bỏ qua an toàn. Nếu dữ liệu đã bị chỉnh sửa hoặc va chạm với dữ liệu khác thì dừng với thông báo rõ ràng. Giữ nguyên kiểm tra khóa ngoại trong suốt quá trình.
6. **Đối soát trên hai lớp.** Trên MySQL, kiểm số bản ghi, khóa, JSON, ảnh chính, số dư kho theo dòng thời gian, lượt mã, tiền đơn, số lượng trả, điểm trung bình và doanh thu theo ngày. Mọi truy vấn tìm vi phạm phải trả 0 dòng. Trên API, dùng các tài khoản mẫu để thử đăng nhập, tìm/lọc/so sánh sản phẩm, giỏ, checkout, trả hàng, duyệt/từ chối, đánh giá và báo cáo. Với mỗi thao tác bị từ chối, so sánh số đơn, tồn và lượt mã trước và sau. Với mua lại, thử đủ ba kết quả là thêm được tất cả, thêm được một phần và hết hàng toàn bộ.
7. **Kiểm khả năng dùng lại.** Import trên schema demo mới, chạy đối soát, import lại cùng tệp và so sánh số dòng cùng tổng tiền, số tồn, lượt dùng mã. Thử một lần lỗi giữa chừng trên schema dùng cho kiểm thử để xác nhận rollback. Kiểm số liệu dashboard 30 ngày và báo cáo qua ít nhất hai tháng. Ca còn hạn phải thao tác được ngay sau lần nạp đầu tiên.
