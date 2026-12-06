-- Nhóm 05. Sổ địa chỉ khách hàng (MySQL 8+, schema demo do Hibernate tạo).
-- Phụ thuộc: seed_04_users.sql (bảng users, dải ID khách hàng 1850000000000008013..1850000000000008812).
-- Tổng 1.100 bản ghi (dải ID 1850000000000090001..1850000000000091100):
--   - Bao phủ khách chưa có địa chỉ (customer.new, PENDING, một phần ACTIVE/INACTIVE),
--     khách có 1 địa chỉ, khách có 2-3 địa chỉ và các địa chỉ có người nhận khác chủ tài khoản.
--   - Ràng buộc bất biến: mỗi khách hàng có địa chỉ sở hữu đúng 1 bản ghi is_default = 1.

SET NAMES utf8mb4;

START TRANSACTION;

-- Đợt 1: Địa chỉ (1850000000000090001..1850000000000090100) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090001, 'Nguyễn Văn An', '0701118781', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 126 Đường Bạch Đằng, Tầng 2', 1, 1850000000000008013 UNION ALL
    SELECT 1850000000000090002, 'Nguyễn Văn An', '0701118781', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 50 Đường Hàm Nghi', 0, 1850000000000008013 UNION ALL
    SELECT 1850000000000090003, 'Lê Gia Thảo', '0933362068', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 210 Đại lộ Hòa Bình', 0, 1850000000000008013 UNION ALL
    SELECT 1850000000000090004, 'Lê Minh Khang', '0791137055', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 69 Đường Nguyễn Huệ', 1, 1850000000000008015 UNION ALL
    SELECT 1850000000000090005, 'Phạm Hoàng Yến', '0811146192', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 114 Đường Tô Hiệu', 1, 1850000000000008016 UNION ALL
    SELECT 1850000000000090006, 'Phạm Hoàng Yến', '0811146192', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 162 Đường Yersin', 0, 1850000000000008016 UNION ALL
    SELECT 1850000000000090007, 'Vũ Phương Quân', '0323702585', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 288 Đường Quốc lộ 1K', 0, 1850000000000008016 UNION ALL
    SELECT 1850000000000090008, 'Võ Thanh Hải', '0821155329', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 356 Đường Hàm Nghi', 1, 1850000000000008017 UNION ALL
    SELECT 1850000000000090009, 'Bùi Đức Thịnh', '0841173603', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 337 Đường Cộng Hòa', 1, 1850000000000008019 UNION ALL
    SELECT 1850000000000090010, 'Hoàng Thảo Vy', '0851182740', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 94 Đường Lạch Tray, Tầng 10', 1, 1850000000000008020 UNION ALL
    SELECT 1850000000000090011, 'Đỗ Quang Huy', '0861191877', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 161 Đường Quốc lộ 1K', 1, 1850000000000008021 UNION ALL
    SELECT 1850000000000090012, 'Phan Mỹ Duyên', '0881201014', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 117 Đường Phạm Hùng', 1, 1850000000000008022 UNION ALL
    SELECT 1850000000000090013, 'Ngô Văn Tài', '0891210151', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 103 Đường Hoàng Văn Thụ', 1, 1850000000000008023 UNION ALL
    SELECT 1850000000000090014, 'Dương Minh Thư', '0901219288', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 95 Đường Lê Lợi', 1, 1850000000000008024 UNION ALL
    SELECT 1850000000000090015, 'Đinh Tuấn Vũ', '0931237562', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 100 Đường Nguyễn Chí Thanh', 1, 1850000000000008026 UNION ALL
    SELECT 1850000000000090016, 'Trịnh Ngọc Ánh', '0941246699', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 225 Đường Ngô Quyền', 1, 1850000000000008027 UNION ALL
    SELECT 1850000000000090017, 'Mai Trung Kiên', '0961255836', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 213 Đường Hà Huy Tập', 1, 1850000000000008028 UNION ALL
    SELECT 1850000000000090018, 'Tô Phương Thảo', '0971264973', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 276 Đường Nguyễn Văn Cừ', 1, 1850000000000008029 UNION ALL
    SELECT 1850000000000090019, 'Hồ Nhật Minh', '0981274110', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 284 Đường Phạm Hùng, Tầng 8', 1, 1850000000000008030 UNION ALL
    SELECT 1850000000000090020, 'Nguyễn Thị Kim Oanh', '0321283247', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 169 Đường Hà Huy Tập', 1, 1850000000000008031 UNION ALL
    SELECT 1850000000000090021, 'Đặng Quỳnh Chi', '0831164466', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 130 Đường Nguyễn Văn Cừ', 1, 1850000000000008018 UNION ALL
    SELECT 1850000000000090022, 'Đặng Quỳnh Chi', '0831164466', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 302 Đường Khuất Duy Tiến', 0, 1850000000000008018 UNION ALL
    SELECT 1850000000000090023, 'Lý Gia Hân', '0911228425', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 149 Đường 30 Tháng 4, Tầng 7', 1, 1850000000000008025 UNION ALL
    SELECT 1850000000000090024, 'Lý Gia Hân', '0911228425', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 240 Đường Nguyễn Hữu Cảnh', 0, 1850000000000008025 UNION ALL
    SELECT 1850000000000090025, 'Trần Hữu Phước', '0331292384', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 334 Đường Điện Biên Phủ, Tầng 12', 1, 1850000000000008032 UNION ALL
    SELECT 1850000000000090026, 'Lê Gia Thảo', '0935500198', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 361 Đường Nguyễn Huệ', 0, 1850000000000008032 UNION ALL
    SELECT 1850000000000090027, 'Vũ Quốc Cường', '0708135997', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 236 Đường Xô Viết Nghệ Tĩnh', 1, 1850000000000008781 UNION ALL
    SELECT 1850000000000090028, 'Trịnh Khánh Giang', '0798154271', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 335 Phố Bạch Mai', 1, 1850000000000008783 UNION ALL
    SELECT 1850000000000090029, 'Phạm Minh Phúc', '0818163408', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 368 Đường Lý Thái Tổ', 1, 1850000000000008784 UNION ALL
    SELECT 1850000000000090030, 'Huỳnh Minh Linh', '0828172545', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 214 Đường Võ Nguyên Giáp, Tầng 7', 1, 1850000000000008785 UNION ALL
    SELECT 1850000000000090031, 'Nguyễn Bảo Kiên', '0838181682', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 367 Đường Điện Biên Phủ', 1, 1850000000000008786 UNION ALL
    SELECT 1850000000000090032, 'Mai Phương Mai', '0848190819', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 103 Đại lộ Lê Nin', 1, 1850000000000008787 UNION ALL
    SELECT 1850000000000090033, 'Mai Tuấn Minh', '0858199956', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 226 Đường Khuất Duy Tiến', 1, 1850000000000008788 UNION ALL
    SELECT 1850000000000090034, 'Võ Thu Ngọc', '0868209093', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 370 Đường Phạm Văn Thuận', 1, 1850000000000008789 UNION ALL
    SELECT 1850000000000090035, 'Tô Minh Anh', '0888218230', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 150 Đại lộ Bình Dương, Tầng 11', 1, 1850000000000008790 UNION ALL
    SELECT 1850000000000090036, 'Tô Thanh Uyên', '0898227367', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 149 Đường Lạch Tray', 1, 1850000000000008791 UNION ALL
    SELECT 1850000000000090037, 'Tô Hoàng Lâm', '0908236504', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 296 Đường Trần Phú', 1, 1850000000000008792 UNION ALL
    SELECT 1850000000000090038, 'Dương Hồng Trang', '0918245641', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 99 Đại lộ Bình Dương', 1, 1850000000000008793 UNION ALL
    SELECT 1850000000000090039, 'Trần Thanh Hải', '0938254778', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 226 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008794 UNION ALL
    SELECT 1850000000000090040, 'Tô Minh Anh', '0948263915', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 49 Đường Hùng Vương, Tầng 3', 1, 1850000000000008795 UNION ALL
    SELECT 1850000000000090041, 'Hoàng Gia Nghĩa', '0968273052', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 63 Đường Hàm Nghi', 1, 1850000000000008796 UNION ALL
    SELECT 1850000000000090042, 'Trịnh Ngọc Lan', '0978282189', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 216 Đường Xô Viết Nghệ Tĩnh', 1, 1850000000000008797 UNION ALL
    SELECT 1850000000000090043, 'Phan Tuấn Tuấn', '0988291326', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 327 Đường 3 Tháng 2', 1, 1850000000000008798 UNION ALL
    SELECT 1850000000000090044, 'Đặng Thị Nhung', '0328300463', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 205 Đường Lê Hồng Phong', 1, 1850000000000008799 UNION ALL
    SELECT 1850000000000090045, 'Võ Hữu Kiên', '0338309600', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 235 Phố Tràng Tiền, Tầng 7', 1, 1850000000000008800 UNION ALL
    SELECT 1850000000000090046, 'Đặng Hồng My', '0351301521', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 283 Đường Nguyễn Trãi', 1, 1850000000000008033 UNION ALL
    SELECT 1850000000000090047, 'Phạm Anh Hiếu', '0361310658', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 93 Đường Tô Hiệu, Tầng 11', 1, 1850000000000008034 UNION ALL
    SELECT 1850000000000090048, 'Bùi Thùy Nhi', '0381319795', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 151 Đường Nguyễn Thiện Thuật', 1, 1850000000000008035 UNION ALL
    SELECT 1850000000000090049, 'Đặng Quang Đạt', '0391328932', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 276 Đường Cộng Hòa', 1, 1850000000000008036 UNION ALL
    SELECT 1850000000000090050, 'Mai Bảo Anh', '0701338069', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 94 Đường Quốc lộ 1K', 1, 1850000000000008037 UNION ALL
    SELECT 1850000000000090051, 'Đặng Quốc Thắng', '0771347206', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 88 Đường Nguyễn Hữu Thọ', 1, 1850000000000008038 UNION ALL
    SELECT 1850000000000090052, 'Hoàng Mỹ Diệp', '0791356343', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 315 Phố Duy Tân, Tầng 3', 1, 1850000000000008039 UNION ALL
    SELECT 1850000000000090053, 'Lý Đức Bảo', '0811365480', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 149 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008040 UNION ALL
    SELECT 1850000000000090054, 'Đỗ Gia Tâm', '0821374617', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 272 Đường Trần Phú', 1, 1850000000000008041 UNION ALL
    SELECT 1850000000000090055, 'Đặng Gia Nam', '0831383754', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 273 Đường Điện Biên Phủ', 1, 1850000000000008042 UNION ALL
    SELECT 1850000000000090056, 'Mai Minh Hiền', '0841392891', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 165 Đường Đồng Khởi', 1, 1850000000000008043 UNION ALL
    SELECT 1850000000000090057, 'Nguyễn Tuấn Khang', '0851402028', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 189 Đường Võ Nguyên Giáp, Tầng 7', 1, 1850000000000008044 UNION ALL
    SELECT 1850000000000090058, 'Võ Minh Nhung', '0861411165', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 289 Phố Chùa Láng', 1, 1850000000000008045 UNION ALL
    SELECT 1850000000000090059, 'Bùi Quốc Hiếu', '0881420302', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 186 Đường Điện Biên Phủ', 1, 1850000000000008046 UNION ALL
    SELECT 1850000000000090060, 'Đỗ Thị Ngân', '0891429439', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 298 Đường Khuất Duy Tiến', 1, 1850000000000008047 UNION ALL
    SELECT 1850000000000090061, 'Trần Hữu Dũng', '0901438576', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 382 Phố Chùa Láng', 1, 1850000000000008048 UNION ALL
    SELECT 1850000000000090062, 'Đặng Minh Thủy', '0911447713', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 150 Đường Lê Hồng Phong, Tầng 11', 1, 1850000000000008049 UNION ALL
    SELECT 1850000000000090063, 'Ngô Anh Nam', '0931456850', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 358 Đường Võ Nguyên Giáp', 1, 1850000000000008050 UNION ALL
    SELECT 1850000000000090064, 'Vũ Ngọc Thu', '0941465987', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 90 Phố Bạch Mai', 1, 1850000000000008051 UNION ALL
    SELECT 1850000000000090065, 'Lý Thanh Kiên', '0961475124', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 264 Đường Tô Hiệu', 1, 1850000000000008052 UNION ALL
    SELECT 1850000000000090066, 'Phạm Thùy Ngọc', '0971484261', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 302 Đường Trần Phú', 1, 1850000000000008053 UNION ALL
    SELECT 1850000000000090067, 'Lê Hoàng Lâm', '0981493398', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 76 Đường Phạm Văn Đồng, Tầng 3', 1, 1850000000000008054 UNION ALL
    SELECT 1850000000000090068, 'Ngô Hồng Dung', '0321502535', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 232 Đường Hàm Nghi', 1, 1850000000000008055 UNION ALL
    SELECT 1850000000000090069, 'Trần Thanh Tuấn', '0331511672', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 39 Đường Hoàng Văn Thụ', 1, 1850000000000008056 UNION ALL
    SELECT 1850000000000090070, 'Trịnh Thu Giang', '0351520809', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 155 Đường Đà Nẵng', 1, 1850000000000008057 UNION ALL
    SELECT 1850000000000090071, 'Huỳnh Gia Khánh', '0361529946', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 261 Đường Lê Văn Lương', 1, 1850000000000008058 UNION ALL
    SELECT 1850000000000090072, 'Trần Mỹ Quỳnh', '0381539083', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 318 Đường Trần Phú, Tầng 7', 1, 1850000000000008059 UNION ALL
    SELECT 1850000000000090073, 'Trịnh Đức Lâm', '0391548220', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 111 Đường Trần Hưng Đạo', 1, 1850000000000008060 UNION ALL
    SELECT 1850000000000090074, 'Phan Thu Vân', '0701557357', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 302 Đường Đồng Khởi', 1, 1850000000000008061 UNION ALL
    SELECT 1850000000000090075, 'Phạm Gia Thịnh', '0771566494', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 72 Đường Hạ Long', 1, 1850000000000008062 UNION ALL
    SELECT 1850000000000090076, 'Đặng Thu Quỳnh', '0791575631', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 148 Đường Hà Huy Tập', 1, 1850000000000008063 UNION ALL
    SELECT 1850000000000090077, 'Trần Văn Anh', '0811584768', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 341 Đường Ngô Quyền, Tầng 11', 1, 1850000000000008064 UNION ALL
    SELECT 1850000000000090078, 'Trần Ngọc Hà', '0821593905', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 367 Đường Nguyễn Văn Cừ', 1, 1850000000000008065 UNION ALL
    SELECT 1850000000000090079, 'Phạm Bảo Khoa', '0831603042', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 221 Đường Cộng Hòa', 1, 1850000000000008066 UNION ALL
    SELECT 1850000000000090080, 'Phạm Thị Vy', '0841612179', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 241 Đường Đồng Khởi', 1, 1850000000000008067 UNION ALL
    SELECT 1850000000000090081, 'Đinh Hữu Bảo', '0851621316', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 108 Đường Kha Vạn Cân', 1, 1850000000000008068 UNION ALL
    SELECT 1850000000000090082, 'Trần Gia Chi', '0861630453', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 155 Đường Đồng Khởi, Tầng 3', 1, 1850000000000008069 UNION ALL
    SELECT 1850000000000090083, 'Huỳnh Quốc Thắng', '0881639590', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 318 Đường Điện Biên Phủ', 1, 1850000000000008070 UNION ALL
    SELECT 1850000000000090084, 'Lý Hồng Hân', '0891648727', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 90 Phố Bạch Mai', 1, 1850000000000008071 UNION ALL
    SELECT 1850000000000090085, 'Bùi Bảo Khánh', '0901657864', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 311 Đường Trần Phú', 1, 1850000000000008072 UNION ALL
    SELECT 1850000000000090086, 'Đinh Ngọc Thủy', '0911667001', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 317 Phố Duy Tân', 1, 1850000000000008073 UNION ALL
    SELECT 1850000000000090087, 'Bùi Hoàng Tùng', '0931676138', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 149 Đường Nguyễn An Ninh, Tầng 7', 1, 1850000000000008074 UNION ALL
    SELECT 1850000000000090088, 'Đinh Thị Nhi', '0941685275', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 266 Đường Điện Biên Phủ', 1, 1850000000000008075 UNION ALL
    SELECT 1850000000000090089, 'Phạm Quang Trung', '0961694412', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 335 Đường Lê Hồng Phong', 1, 1850000000000008076 UNION ALL
    SELECT 1850000000000090090, 'Trần Phương Tâm', '0971703549', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 225 Đường Trần Phú', 1, 1850000000000008077 UNION ALL
    SELECT 1850000000000090091, 'Ngô Bảo Việt', '0981712686', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 294 Đường Quang Trung', 1, 1850000000000008078 UNION ALL
    SELECT 1850000000000090092, 'Bùi Khánh Quỳnh', '0321721823', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 54 Đường Lý Thái Tổ, Tầng 11', 1, 1850000000000008079 UNION ALL
    SELECT 1850000000000090093, 'Vũ Anh Hiếu', '0331730960', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 140 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008080 UNION ALL
    SELECT 1850000000000090094, 'Trịnh Phương Quỳnh', '0351740097', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 339 Đường Đồng Khởi', 1, 1850000000000008081 UNION ALL
    SELECT 1850000000000090095, 'Đỗ Quốc Bảo', '0361749234', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 143 Đường Quốc lộ 1K', 1, 1850000000000008082 UNION ALL
    SELECT 1850000000000090096, 'Trịnh Ngọc Hà', '0381758371', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 197 Đường Hoàng Văn Thụ', 1, 1850000000000008083 UNION ALL
    SELECT 1850000000000090097, 'Mai Văn Toàn', '0391767508', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 340 Đường Trần Hưng Đạo, Tầng 3', 1, 1850000000000008084 UNION ALL
    SELECT 1850000000000090098, 'Huỳnh Bảo Trinh', '0701776645', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 110 Đường Tô Hiệu', 1, 1850000000000008085 UNION ALL
    SELECT 1850000000000090099, 'Hoàng Quang Nhật', '0771785782', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 300 Đường Hạ Long', 1, 1850000000000008086 UNION ALL
    SELECT 1850000000000090100, 'Dương Thu Ly', '0791794919', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 291 Đường Yersin', 1, 1850000000000008087
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 2: Địa chỉ (1850000000000090101..1850000000000090200) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090101, 'Huỳnh Minh Nhật', '0811804056', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 60 Đường Trần Quốc Nghiễn', 1, 1850000000000008088 UNION ALL
    SELECT 1850000000000090102, 'Hoàng Thanh Oanh', '0821813193', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 273 Đường Nam Kỳ Khởi Nghĩa, Tầng 7', 1, 1850000000000008089 UNION ALL
    SELECT 1850000000000090103, 'Trịnh Đức Hiếu', '0831822330', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 44 Đường Trần Phú', 1, 1850000000000008090 UNION ALL
    SELECT 1850000000000090104, 'Hồ Hồng Mai', '0841831467', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 229 Đường Lê Lợi', 1, 1850000000000008091 UNION ALL
    SELECT 1850000000000090105, 'Hồ Tuấn Nghĩa', '0851840604', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 384 Đường 30 Tháng 4', 1, 1850000000000008092 UNION ALL
    SELECT 1850000000000090106, 'Bùi Bảo Ngân', '0861849741', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 27 Đường Trần Phú', 1, 1850000000000008093 UNION ALL
    SELECT 1850000000000090107, 'Đỗ Hữu Bảo', '0881858878', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 262 Đường Điện Biên Phủ, Tầng 11', 1, 1850000000000008094 UNION ALL
    SELECT 1850000000000090108, 'Trịnh Thu Chi', '0891868015', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 332 Phố Duy Tân', 1, 1850000000000008095 UNION ALL
    SELECT 1850000000000090109, 'Tô Tuấn Toàn', '0901877152', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 32 Đường Nguyễn Hữu Thọ', 1, 1850000000000008096 UNION ALL
    SELECT 1850000000000090110, 'Phạm Thùy Lan', '0911886289', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 226 Phố Duy Tân', 1, 1850000000000008097 UNION ALL
    SELECT 1850000000000090111, 'Mai Hữu Đạt', '0931895426', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 29 Đường Kha Vạn Cân', 1, 1850000000000008098 UNION ALL
    SELECT 1850000000000090112, 'Đinh Mỹ Vân', '0941904563', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 96 Đường Nam Kỳ Khởi Nghĩa, Tầng 3', 1, 1850000000000008099 UNION ALL
    SELECT 1850000000000090113, 'Đặng Tuấn Toàn', '0961913700', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 268 Phố Tràng Tiền', 1, 1850000000000008100 UNION ALL
    SELECT 1850000000000090114, 'Lý Thị Linh', '0971922837', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 316 Đường Trần Hưng Đạo', 1, 1850000000000008101 UNION ALL
    SELECT 1850000000000090115, 'Vũ Tuấn Anh', '0981931974', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 58 Đường Nguyễn Văn Cừ', 1, 1850000000000008102 UNION ALL
    SELECT 1850000000000090116, 'Đinh Thị Nhung', '0321941111', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 261 Đường Trường Sơn', 1, 1850000000000008103 UNION ALL
    SELECT 1850000000000090117, 'Ngô Hữu Quân', '0331950248', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 83 Phố Duy Tân, Tầng 7', 1, 1850000000000008104 UNION ALL
    SELECT 1850000000000090118, 'Đỗ Minh An', '0351959385', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 219 Đường Đà Nẵng', 1, 1850000000000008105 UNION ALL
    SELECT 1850000000000090119, 'Ngô Tuấn Phúc', '0361968522', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 214 Đường Điện Biên Phủ', 1, 1850000000000008106 UNION ALL
    SELECT 1850000000000090120, 'Nguyễn Thị Lan', '0381977659', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 354 Phố Tràng Tiền', 1, 1850000000000008107 UNION ALL
    SELECT 1850000000000090121, 'Vũ Anh Nhật', '0391986796', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 214 Đường Quang Trung', 1, 1850000000000008108 UNION ALL
    SELECT 1850000000000090122, 'Phạm Thùy Thu', '0701995933', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 24 Đường Ngô Quyền, Tầng 11', 1, 1850000000000008109 UNION ALL
    SELECT 1850000000000090123, 'Tô Hữu Anh', '0772005070', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 163 Đường Đồng Khởi', 1, 1850000000000008110 UNION ALL
    SELECT 1850000000000090124, 'Hoàng Minh Bình', '0792014207', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 224 Đường Yersin', 1, 1850000000000008111 UNION ALL
    SELECT 1850000000000090125, 'Võ Tuấn Vinh', '0812023344', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 298 Đường Lê Văn Lương', 1, 1850000000000008112 UNION ALL
    SELECT 1850000000000090126, 'Hồ Thùy Trinh', '0822032481', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 99 Đường Võ Nguyên Giáp', 1, 1850000000000008113 UNION ALL
    SELECT 1850000000000090127, 'Bùi Đức Tuấn', '0832041618', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 269 Đường Nguyễn Văn Cừ, Tầng 3', 1, 1850000000000008114 UNION ALL
    SELECT 1850000000000090128, 'Trịnh Khánh Lan', '0842050755', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 326 Đường Lê Hồng Phong', 1, 1850000000000008115 UNION ALL
    SELECT 1850000000000090129, 'Lê Tuấn Huy', '0852059892', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 106 Phố Tràng Tiền', 1, 1850000000000008116 UNION ALL
    SELECT 1850000000000090130, 'Tô Thùy An', '0862069029', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 305 Đường Yersin', 1, 1850000000000008117 UNION ALL
    SELECT 1850000000000090131, 'Ngô Quang Thành', '0882078166', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 376 Đường Điện Biên Phủ', 1, 1850000000000008118 UNION ALL
    SELECT 1850000000000090132, 'Ngô Thanh Hiền', '0892087303', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 237 Đường Khuất Duy Tiến, Tầng 7', 1, 1850000000000008119 UNION ALL
    SELECT 1850000000000090133, 'Bùi Quốc Toàn', '0902096440', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 363 Đường Nguyễn Văn Cừ', 1, 1850000000000008120 UNION ALL
    SELECT 1850000000000090134, 'Phan Mỹ Nhung', '0912105577', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 53 Đường Trần Phú', 1, 1850000000000008121 UNION ALL
    SELECT 1850000000000090135, 'Võ Đức Nhật', '0932114714', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 165 Đường Đồng Khởi', 1, 1850000000000008122 UNION ALL
    SELECT 1850000000000090136, 'Phan Thùy Oanh', '0942123851', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 343 Đường Yersin', 1, 1850000000000008123 UNION ALL
    SELECT 1850000000000090137, 'Phan Anh Huy', '0962132988', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 49 Đường 3 Tháng 2, Tầng 11', 1, 1850000000000008124 UNION ALL
    SELECT 1850000000000090138, 'Huỳnh Phương Quỳnh', '0972142125', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 252 Đường Khuất Duy Tiến', 1, 1850000000000008125 UNION ALL
    SELECT 1850000000000090139, 'Phạm Quốc Nghĩa', '0982151262', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 46 Phố Tràng Tiền', 1, 1850000000000008126 UNION ALL
    SELECT 1850000000000090140, 'Phan Thanh An', '0322160399', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 36 Phố Duy Tân', 1, 1850000000000008127 UNION ALL
    SELECT 1850000000000090141, 'Bùi Văn Lâm', '0332169536', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 309 Đường Kha Vạn Cân', 1, 1850000000000008128 UNION ALL
    SELECT 1850000000000090142, 'Vũ Gia Mai', '0352178673', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 315 Đường Phạm Văn Đồng, Tầng 3', 1, 1850000000000008129 UNION ALL
    SELECT 1850000000000090143, 'Tô Hoàng Khánh', '0362187810', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 161 Đường Ngô Quyền', 1, 1850000000000008130 UNION ALL
    SELECT 1850000000000090144, 'Trần Thùy Thủy', '0382196947', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 220 Đường Đồng Khởi', 1, 1850000000000008131 UNION ALL
    SELECT 1850000000000090145, 'Đinh Văn Toàn', '0392206084', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 377 Đường Phạm Văn Đồng', 1, 1850000000000008132 UNION ALL
    SELECT 1850000000000090146, 'Phạm Thanh Tuyết', '0702215221', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 84 Đường Tô Hiệu', 1, 1850000000000008133 UNION ALL
    SELECT 1850000000000090147, 'Ngô Hoàng Tuấn', '0772224358', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 269 Đường Hoàng Văn Thụ, Tầng 7', 1, 1850000000000008134 UNION ALL
    SELECT 1850000000000090148, 'Tô Bảo Thủy', '0792233495', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 131 Phố Tràng Tiền', 1, 1850000000000008135 UNION ALL
    SELECT 1850000000000090149, 'Đặng Bảo Khoa', '0812242632', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 280 Đường Trường Sơn', 1, 1850000000000008136 UNION ALL
    SELECT 1850000000000090150, 'Phạm Bảo Hạnh', '0822251769', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 265 Đường Hàm Nghi', 1, 1850000000000008137 UNION ALL
    SELECT 1850000000000090151, 'Ngô Bảo Minh', '0832260906', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 129 Đường 3 Tháng 2', 1, 1850000000000008138 UNION ALL
    SELECT 1850000000000090152, 'Nguyễn Khánh Oanh', '0842270043', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 303 Đường Hàm Nghi, Tầng 11', 1, 1850000000000008139 UNION ALL
    SELECT 1850000000000090153, 'Phan Gia Thành', '0852279180', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 59 Đường Hoàng Văn Thụ', 1, 1850000000000008140 UNION ALL
    SELECT 1850000000000090154, 'Hồ Khánh Vy', '0862288317', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 53 Phố Chùa Láng', 1, 1850000000000008141 UNION ALL
    SELECT 1850000000000090155, 'Bùi Gia Nghĩa', '0882297454', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 319 Phố Bạch Mai', 1, 1850000000000008142 UNION ALL
    SELECT 1850000000000090156, 'Lý Thu Diệp', '0892306591', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 335 Đường Võ Nguyên Giáp', 1, 1850000000000008143 UNION ALL
    SELECT 1850000000000090157, 'Nguyễn Văn Trung', '0902315728', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 210 Đường Nguyễn Hữu Thọ, Tầng 3', 1, 1850000000000008144 UNION ALL
    SELECT 1850000000000090158, 'Đỗ Phương Hiền', '0912324865', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 282 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008145 UNION ALL
    SELECT 1850000000000090159, 'Đỗ Hoàng Quân', '0932334002', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 359 Đường Nguyễn Huệ', 1, 1850000000000008146 UNION ALL
    SELECT 1850000000000090160, 'Bùi Khánh Trinh', '0942343139', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 261 Đường Nguyễn Đăng Đạo', 1, 1850000000000008147 UNION ALL
    SELECT 1850000000000090161, 'Đặng Anh Tuấn', '0962352276', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 234 Đại lộ Lê Nin', 1, 1850000000000008148 UNION ALL
    SELECT 1850000000000090162, 'Nguyễn Gia Nhi', '0972361413', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 129 Đường Nguyễn Văn Cừ, Tầng 7', 1, 1850000000000008149 UNION ALL
    SELECT 1850000000000090163, 'Ngô Minh Kiên', '0982370550', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 252 Đường Kha Vạn Cân', 1, 1850000000000008150 UNION ALL
    SELECT 1850000000000090164, 'Phan Bảo Ngân', '0322379687', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 343 Đường Đồng Khởi', 1, 1850000000000008151 UNION ALL
    SELECT 1850000000000090165, 'Dương Văn Nam', '0332388824', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 391 Đường Võ Nguyên Giáp', 1, 1850000000000008152 UNION ALL
    SELECT 1850000000000090166, 'Phan Ngọc Uyên', '0352397961', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 277 Đường Yersin', 1, 1850000000000008153 UNION ALL
    SELECT 1850000000000090167, 'Nguyễn Bảo Hiếu', '0362407098', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 286 Đường Tô Hiệu, Tầng 11', 1, 1850000000000008154 UNION ALL
    SELECT 1850000000000090168, 'Hoàng Thị Tâm', '0382416235', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 93 Đường Đồng Khởi', 1, 1850000000000008155 UNION ALL
    SELECT 1850000000000090169, 'Trần Minh Kiên', '0392425372', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 311 Đường Yersin', 1, 1850000000000008156 UNION ALL
    SELECT 1850000000000090170, 'Hồ Ngọc Nhung', '0702434509', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 21 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008157 UNION ALL
    SELECT 1850000000000090171, 'Dương Thanh Khánh', '0772443646', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 157 Đường Võ Nguyên Giáp', 1, 1850000000000008158 UNION ALL
    SELECT 1850000000000090172, 'Tô Thanh Ly', '0792452783', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 368 Đường Nguyễn Văn Cừ, Tầng 3', 1, 1850000000000008159 UNION ALL
    SELECT 1850000000000090173, 'Dương Anh Lâm', '0812461920', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 97 Phố Tràng Tiền', 1, 1850000000000008160 UNION ALL
    SELECT 1850000000000090174, 'Trần Hồng An', '0822471057', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 135 Đường Kha Vạn Cân', 1, 1850000000000008161 UNION ALL
    SELECT 1850000000000090175, 'Trịnh Anh Hiếu', '0832480194', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 377 Đường Yersin', 1, 1850000000000008162 UNION ALL
    SELECT 1850000000000090176, 'Dương Khánh Vân', '0842489331', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 112 Đường Trường Sơn', 1, 1850000000000008163 UNION ALL
    SELECT 1850000000000090177, 'Lê Gia Cường', '0852498468', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 126 Phố Tràng Tiền, Tầng 7', 1, 1850000000000008164 UNION ALL
    SELECT 1850000000000090178, 'Ngô Thị Ly', '0862507605', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 330 Phố Duy Tân', 1, 1850000000000008165 UNION ALL
    SELECT 1850000000000090179, 'Võ Gia Quân', '0882516742', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 47 Phố Bạch Mai', 1, 1850000000000008166 UNION ALL
    SELECT 1850000000000090180, 'Ngô Phương Linh', '0892525879', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 221 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008167 UNION ALL
    SELECT 1850000000000090181, 'Lê Quốc Dũng', '0902535016', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 17 Đường Hùng Vương', 1, 1850000000000008168 UNION ALL
    SELECT 1850000000000090182, 'Mai Hồng Hoa', '0912544153', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 203 Đường Trần Phú, Tầng 11', 1, 1850000000000008169 UNION ALL
    SELECT 1850000000000090183, 'Huỳnh Văn Tùng', '0932553290', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 326 Đường Hàm Nghi', 1, 1850000000000008170 UNION ALL
    SELECT 1850000000000090184, 'Trịnh Thị Yến', '0942562427', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 84 Đường Cộng Hòa', 1, 1850000000000008171 UNION ALL
    SELECT 1850000000000090185, 'Huỳnh Quang Sơn', '0962571564', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 135 Đường Lê Hồng Phong', 1, 1850000000000008172 UNION ALL
    SELECT 1850000000000090186, 'Hồ Hồng Anh', '0972580701', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 320 Đường Trần Hưng Đạo', 1, 1850000000000008173 UNION ALL
    SELECT 1850000000000090187, 'Lê Hữu Đạt', '0982589838', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 46 Đường Trần Phú, Tầng 3', 1, 1850000000000008174 UNION ALL
    SELECT 1850000000000090188, 'Phan Thị Diệp', '0322598975', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 125 Đường Trần Quốc Nghiễn', 1, 1850000000000008175 UNION ALL
    SELECT 1850000000000090189, 'Dương Đức Tài', '0332608112', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 346 Đường Võ Nguyên Giáp', 1, 1850000000000008176 UNION ALL
    SELECT 1850000000000090190, 'Trịnh Bảo Hoa', '0352617249', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 62 Đường Nguyễn Văn Cừ', 1, 1850000000000008177 UNION ALL
    SELECT 1850000000000090191, 'Hồ Hữu Huy', '0362626386', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 214 Phố Tràng Tiền', 1, 1850000000000008178 UNION ALL
    SELECT 1850000000000090192, 'Lê Hồng Thu', '0382635523', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 15 Đường Trần Hưng Đạo, Tầng 7', 1, 1850000000000008179 UNION ALL
    SELECT 1850000000000090193, 'Hồ Hoàng Cường', '0392644660', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 118 Phố Tràng Tiền', 1, 1850000000000008180 UNION ALL
    SELECT 1850000000000090194, 'Trịnh Hồng Tâm', '0702653797', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 231 Đường Nguyễn Hữu Cảnh', 1, 1850000000000008181 UNION ALL
    SELECT 1850000000000090195, 'Ngô Văn Tài', '0772662934', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 70 Đường Hạ Long', 1, 1850000000000008182 UNION ALL
    SELECT 1850000000000090196, 'Vũ Mỹ Diệp', '0792672071', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 206 Đường Trần Phú', 1, 1850000000000008183 UNION ALL
    SELECT 1850000000000090197, 'Vũ Minh Tùng', '0812681208', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 213 Đường Nguyễn Hữu Thọ, Tầng 11', 1, 1850000000000008184 UNION ALL
    SELECT 1850000000000090198, 'Trần Hồng Ngân', '0822690345', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 367 Đường Võ Nguyên Giáp', 1, 1850000000000008185 UNION ALL
    SELECT 1850000000000090199, 'Đinh Hữu Khoa', '0832699482', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 246 Đường Phạm Văn Đồng', 1, 1850000000000008186 UNION ALL
    SELECT 1850000000000090200, 'Trịnh Bảo Trang', '0842708619', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 222 Đường Trần Quốc Nghiễn', 1, 1850000000000008187
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 3: Địa chỉ (1850000000000090201..1850000000000090300) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090201, 'Trịnh Quang Thắng', '0852717756', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 62 Phố Bạch Mai', 1, 1850000000000008188 UNION ALL
    SELECT 1850000000000090202, 'Trần Mỹ Châu', '0862726893', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 205 Đường Nguyễn Trãi, Tầng 3', 1, 1850000000000008189 UNION ALL
    SELECT 1850000000000090203, 'Đặng Bảo Vinh', '0882736030', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 248 Đường Đồng Khởi', 1, 1850000000000008190 UNION ALL
    SELECT 1850000000000090204, 'Ngô Bảo Bình', '0892745167', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 161 Đường Hàm Nghi', 1, 1850000000000008191 UNION ALL
    SELECT 1850000000000090205, 'Đỗ Văn Trung', '0902754304', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 211 Phố Tràng Tiền', 1, 1850000000000008192 UNION ALL
    SELECT 1850000000000090206, 'Phan Thanh Bình', '0912763441', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 389 Đại lộ Lê Nin', 1, 1850000000000008193 UNION ALL
    SELECT 1850000000000090207, 'Trần Minh Quân', '0932772578', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 175 Đường 30 Tháng 4, Tầng 7', 1, 1850000000000008194 UNION ALL
    SELECT 1850000000000090208, 'Nguyễn Thùy My', '0942781715', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 271 Đường Trần Phú', 1, 1850000000000008195 UNION ALL
    SELECT 1850000000000090209, 'Huỳnh Quang Hiếu', '0962790852', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 12 Đường Nguyễn Hữu Cảnh', 1, 1850000000000008196 UNION ALL
    SELECT 1850000000000090210, 'Đinh Bảo Vân', '0972799989', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 151 Đường Hạ Long', 1, 1850000000000008197 UNION ALL
    SELECT 1850000000000090211, 'Mai Quốc Tài', '0982809126', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 242 Phố Tràng Tiền', 1, 1850000000000008198 UNION ALL
    SELECT 1850000000000090212, 'Bùi Thanh Anh', '0322818263', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 102 Đường Lê Văn Lương, Tầng 11', 1, 1850000000000008199 UNION ALL
    SELECT 1850000000000090213, 'Phạm Tuấn Dũng', '0332827400', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 139 Đường Nguyễn Hữu Thọ', 1, 1850000000000008200 UNION ALL
    SELECT 1850000000000090214, 'Huỳnh Khánh Trang', '0352836537', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 318 Đường Trần Phú', 1, 1850000000000008201 UNION ALL
    SELECT 1850000000000090215, 'Trần Tuấn Long', '0362845674', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 115 Đại lộ Bình Dương', 1, 1850000000000008202 UNION ALL
    SELECT 1850000000000090216, 'Võ Thị Tuyết', '0382854811', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 261 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008203 UNION ALL
    SELECT 1850000000000090217, 'Lý Anh Bảo', '0392863948', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 364 Phố Bạch Mai, Tầng 3', 1, 1850000000000008204 UNION ALL
    SELECT 1850000000000090218, 'Võ Thùy Ly', '0702873085', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 43 Đường Trần Phú', 1, 1850000000000008205 UNION ALL
    SELECT 1850000000000090219, 'Phạm Văn Tùng', '0772882222', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 242 Phố Tràng Tiền', 1, 1850000000000008206 UNION ALL
    SELECT 1850000000000090220, 'Vũ Thị Trinh', '0792891359', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 380 Đường Hà Huy Tập', 1, 1850000000000008207 UNION ALL
    SELECT 1850000000000090221, 'Huỳnh Thanh Cường', '0812900496', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 195 Đường Trần Phú', 1, 1850000000000008208 UNION ALL
    SELECT 1850000000000090222, 'Dương Minh Lan', '0822909633', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 299 Đường Hoàng Văn Thụ, Tầng 7', 1, 1850000000000008209 UNION ALL
    SELECT 1850000000000090223, 'Trịnh Thanh Hiếu', '0832918770', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 370 Phố Tràng Tiền', 1, 1850000000000008210 UNION ALL
    SELECT 1850000000000090224, 'Ngô Khánh Hiền', '0842927907', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 142 Đường Nguyễn Hữu Thọ', 1, 1850000000000008211 UNION ALL
    SELECT 1850000000000090225, 'Hoàng Quốc Hải', '0852937044', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 232 Đường Khuất Duy Tiến', 1, 1850000000000008212 UNION ALL
    SELECT 1850000000000090226, 'Phan Phương Quỳnh', '0862946181', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 368 Đường Quang Trung', 1, 1850000000000008213 UNION ALL
    SELECT 1850000000000090227, 'Dương Đức Anh', '0882955318', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 202 Đường Nam Kỳ Khởi Nghĩa, Tầng 11', 1, 1850000000000008214 UNION ALL
    SELECT 1850000000000090228, 'Phạm Hồng Bình', '0892964455', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 317 Phố Tràng Tiền', 1, 1850000000000008215 UNION ALL
    SELECT 1850000000000090229, 'Phan Anh Huy', '0902973592', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 362 Đường Đồng Khởi', 1, 1850000000000008216 UNION ALL
    SELECT 1850000000000090230, 'Ngô Thu Oanh', '0912982729', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 271 Đường Trần Phú', 1, 1850000000000008217 UNION ALL
    SELECT 1850000000000090231, 'Lê Quang Minh', '0932991866', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 339 Đường 30 Tháng 4', 1, 1850000000000008218 UNION ALL
    SELECT 1850000000000090232, 'Đặng Khánh Hương', '0943001003', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 146 Đường Hùng Vương, Tầng 3', 1, 1850000000000008219 UNION ALL
    SELECT 1850000000000090233, 'Ngô Bảo Huy', '0963010140', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 300 Đường Trần Quốc Nghiễn', 1, 1850000000000008220 UNION ALL
    SELECT 1850000000000090234, 'Võ Mỹ Nhung', '0973019277', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 331 Đường Nguyễn Văn Cừ', 1, 1850000000000008221 UNION ALL
    SELECT 1850000000000090235, 'Tô Minh Nhật', '0983028414', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 70 Phố Bạch Mai', 1, 1850000000000008222 UNION ALL
    SELECT 1850000000000090236, 'Mai Gia Diệp', '0323037551', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 263 Đại lộ Lê Nin', 1, 1850000000000008223 UNION ALL
    SELECT 1850000000000090237, 'Vũ Minh Khang', '0333046688', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 23 Đường Nguyễn Ái Quốc, Tầng 7', 1, 1850000000000008224 UNION ALL
    SELECT 1850000000000090238, 'Bùi Bảo Bình', '0353055825', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 222 Đường 3 Tháng 2', 1, 1850000000000008225 UNION ALL
    SELECT 1850000000000090239, 'Dương Thanh Anh', '0363064962', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 365 Phố Bạch Mai', 1, 1850000000000008226 UNION ALL
    SELECT 1850000000000090240, 'Đinh Thị Mai', '0383074099', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 338 Đường Khuất Duy Tiến', 1, 1850000000000008227 UNION ALL
    SELECT 1850000000000090241, 'Nguyễn Hữu Nghĩa', '0393083236', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 182 Đường Nguyễn Hữu Thọ', 1, 1850000000000008228 UNION ALL
    SELECT 1850000000000090242, 'Đặng Bảo Trang', '0703092373', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 316 Đường Quốc lộ 1K, Tầng 11', 1, 1850000000000008229 UNION ALL
    SELECT 1850000000000090243, 'Đinh Anh Huy', '0773101510', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 144 Đường Đồng Khởi', 1, 1850000000000008230 UNION ALL
    SELECT 1850000000000090244, 'Lý Ngọc Lan', '0793110647', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 119 Đường Hàm Nghi', 1, 1850000000000008231 UNION ALL
    SELECT 1850000000000090245, 'Đỗ Gia Vinh', '0813119784', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 274 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008232 UNION ALL
    SELECT 1850000000000090246, 'Vũ Thanh Oanh', '0823128921', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 44 Phố Bạch Mai', 1, 1850000000000008233 UNION ALL
    SELECT 1850000000000090247, 'Đặng Hữu Nam', '0833138058', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 178 Đường Đà Nẵng, Tầng 3', 1, 1850000000000008234 UNION ALL
    SELECT 1850000000000090248, 'Nguyễn Khánh Quỳnh', '0843147195', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 355 Đường Tô Hiệu', 1, 1850000000000008235 UNION ALL
    SELECT 1850000000000090249, 'Huỳnh Anh Tài', '0853156332', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 55 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008236 UNION ALL
    SELECT 1850000000000090250, 'Phạm Ngọc Hà', '0863165469', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 262 Đường Quang Trung', 1, 1850000000000008237 UNION ALL
    SELECT 1850000000000090251, 'Đỗ Đức Kiên', '0883174606', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 32 Đường Trần Phú', 1, 1850000000000008238 UNION ALL
    SELECT 1850000000000090252, 'Vũ Thu Thảo', '0893183743', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 217 Đường Võ Nguyên Giáp, Tầng 7', 1, 1850000000000008239 UNION ALL
    SELECT 1850000000000090253, 'Bùi Văn Lâm', '0903192880', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 196 Đường Hà Huy Tập', 1, 1850000000000008240 UNION ALL
    SELECT 1850000000000090254, 'Tô Thu Quỳnh', '0913202017', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 358 Đường Trần Phú', 1, 1850000000000008241 UNION ALL
    SELECT 1850000000000090255, 'Lê Minh Cường', '0933211154', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 117 Đường Nguyễn Văn Cừ', 1, 1850000000000008242 UNION ALL
    SELECT 1850000000000090256, 'Đặng Thanh Hoa', '0943220291', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 250 Phố Tràng Tiền', 1, 1850000000000008243 UNION ALL
    SELECT 1850000000000090257, 'Phạm Anh Sơn', '0963229428', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 24 Đường Trần Phú, Tầng 11', 1, 1850000000000008244 UNION ALL
    SELECT 1850000000000090258, 'Tô Thùy Châu', '0973238565', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 224 Đường Nguyễn Văn Cừ', 1, 1850000000000008245 UNION ALL
    SELECT 1850000000000090259, 'Vũ Bảo Trung', '0983247702', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 16 Đường Hùng Vương', 1, 1850000000000008246 UNION ALL
    SELECT 1850000000000090260, 'Võ Thị Vân', '0323256839', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 39 Đường Kha Vạn Cân', 1, 1850000000000008247 UNION ALL
    SELECT 1850000000000090261, 'Võ Anh Phúc', '0333265976', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 253 Phố Chùa Láng', 1, 1850000000000008248 UNION ALL
    SELECT 1850000000000090262, 'Nguyễn Thanh Hoa', '0353275113', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 311 Đường Hà Huy Tập, Tầng 3', 1, 1850000000000008249 UNION ALL
    SELECT 1850000000000090263, 'Bùi Gia Anh', '0363284250', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 122 Đường Tô Hiệu', 1, 1850000000000008250 UNION ALL
    SELECT 1850000000000090264, 'Võ Thanh Diệp', '0383293387', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 171 Đường Nguyễn Văn Cừ', 1, 1850000000000008251 UNION ALL
    SELECT 1850000000000090265, 'Lê Tuấn Hiếu', '0393302524', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 359 Phố Bạch Mai', 1, 1850000000000008252 UNION ALL
    SELECT 1850000000000090266, 'Lý Gia Tuyết', '0703311661', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 240 Đường Quốc lộ 1K', 1, 1850000000000008253 UNION ALL
    SELECT 1850000000000090267, 'Bùi Thanh Đạt', '0773320798', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 369 Đường Nguyễn Văn Cừ, Tầng 7', 1, 1850000000000008254 UNION ALL
    SELECT 1850000000000090268, 'Lý Hồng Trinh', '0793329935', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 377 Đường Hồ Sen', 1, 1850000000000008255 UNION ALL
    SELECT 1850000000000090269, 'Nguyễn Anh Dũng', '0813339072', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 124 Phố Duy Tân', 1, 1850000000000008256 UNION ALL
    SELECT 1850000000000090270, 'Phạm Thu Thu', '0823348209', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 325 Đường Võ Nguyên Giáp', 1, 1850000000000008257 UNION ALL
    SELECT 1850000000000090271, 'Võ Thanh Minh', '0833357346', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 37 Đường Hùng Vương', 1, 1850000000000008258 UNION ALL
    SELECT 1850000000000090272, 'Phạm Thùy Thủy', '0843366483', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 153 Đại lộ Bình Dương, Tầng 11', 1, 1850000000000008259 UNION ALL
    SELECT 1850000000000090273, 'Đinh Anh Tuấn', '0853375620', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 340 Phố Duy Tân', 1, 1850000000000008260 UNION ALL
    SELECT 1850000000000090274, 'Bùi Mỹ Thu', '0863384757', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 109 Phố Chùa Láng', 1, 1850000000000008261 UNION ALL
    SELECT 1850000000000090275, 'Võ Tuấn Tùng', '0883393894', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 199 Đường Trần Quốc Nghiễn', 1, 1850000000000008262 UNION ALL
    SELECT 1850000000000090276, 'Ngô Thị Hà', '0893403031', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 34 Đường Trần Phú', 1, 1850000000000008263 UNION ALL
    SELECT 1850000000000090277, 'Phan Hoàng Sơn', '0903412168', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 45 Đường Hùng Vương, Tầng 3', 1, 1850000000000008264 UNION ALL
    SELECT 1850000000000090278, 'Trịnh Minh Linh', '0913421305', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 249 Đường Lê Văn Lương', 1, 1850000000000008265 UNION ALL
    SELECT 1850000000000090279, 'Trịnh Anh Lâm', '0933430442', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 92 Đường Nguyễn Ái Quốc', 1, 1850000000000008266 UNION ALL
    SELECT 1850000000000090280, 'Vũ Gia Uyên', '0943439579', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 88 Đường Hùng Vương', 1, 1850000000000008267 UNION ALL
    SELECT 1850000000000090281, 'Hồ Hữu Khang', '0963448716', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 336 Đường Tô Hiệu', 1, 1850000000000008268 UNION ALL
    SELECT 1850000000000090282, 'Ngô Ngọc Diệp', '0973457853', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 105 Đường Võ Nguyên Giáp, Tầng 7', 1, 1850000000000008269 UNION ALL
    SELECT 1850000000000090283, 'Hoàng Bảo Thắng', '0983466990', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 154 Phố Tràng Tiền', 1, 1850000000000008270 UNION ALL
    SELECT 1850000000000090284, 'Hồ Ngọc Linh', '0323476127', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 355 Đường Lê Lợi', 1, 1850000000000008271 UNION ALL
    SELECT 1850000000000090285, 'Đỗ Bảo Dũng', '0333485264', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 149 Đường 3 Tháng 2', 1, 1850000000000008272 UNION ALL
    SELECT 1850000000000090286, 'Mai Thu Trang', '0353494401', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 154 Đường Trần Phú', 1, 1850000000000008273 UNION ALL
    SELECT 1850000000000090287, 'Đinh Thanh Đạt', '0363503538', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 345 Đường Nguyễn Hữu Thọ, Tầng 11', 1, 1850000000000008274 UNION ALL
    SELECT 1850000000000090288, 'Đinh Thanh Thủy', '0383512675', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 59 Đường Hàm Nghi', 1, 1850000000000008275 UNION ALL
    SELECT 1850000000000090289, 'Bùi Bảo Thắng', '0393521812', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 205 Đường Điện Biên Phủ', 1, 1850000000000008276 UNION ALL
    SELECT 1850000000000090290, 'Ngô Hồng Hân', '0703530949', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 376 Đường Điện Biên Phủ', 1, 1850000000000008277 UNION ALL
    SELECT 1850000000000090291, 'Hồ Quang Thắng', '0773540086', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 183 Đường Trần Hưng Đạo', 1, 1850000000000008278 UNION ALL
    SELECT 1850000000000090292, 'Trịnh Thu My', '0793549223', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 353 Đường Đà Nẵng, Tầng 3', 1, 1850000000000008279 UNION ALL
    SELECT 1850000000000090293, 'Đỗ Quốc Tài', '0813558360', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 368 Đường Trần Quốc Nghiễn', 1, 1850000000000008280 UNION ALL
    SELECT 1850000000000090294, 'Trần Thị Quỳnh', '0823567497', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 207 Đường Xô Viết Nghệ Tĩnh', 1, 1850000000000008281 UNION ALL
    SELECT 1850000000000090295, 'Tô Bảo Vinh', '0833576634', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 253 Đường Nguyễn Hữu Thọ', 1, 1850000000000008282 UNION ALL
    SELECT 1850000000000090296, 'Dương Hồng Thủy', '0843585771', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 37 Đường Nguyễn Hữu Thọ', 1, 1850000000000008283 UNION ALL
    SELECT 1850000000000090297, 'Trần Quang Nhật', '0853594908', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 270 Đường Khuất Duy Tiến, Tầng 7', 1, 1850000000000008284 UNION ALL
    SELECT 1850000000000090298, 'Lý Thùy Vy', '0863604045', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 326 Đường Đồng Khởi', 1, 1850000000000008285 UNION ALL
    SELECT 1850000000000090299, 'Tô Bảo Bảo', '0883613182', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 131 Đường Đồng Khởi', 1, 1850000000000008286 UNION ALL
    SELECT 1850000000000090300, 'Tô Mỹ Quỳnh', '0893622319', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 194 Đường Nguyễn Thiện Thuật', 1, 1850000000000008287
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 4: Địa chỉ (1850000000000090301..1850000000000090400) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090301, 'Đinh Quốc Quân', '0903631456', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 283 Phố Chùa Láng', 1, 1850000000000008288 UNION ALL
    SELECT 1850000000000090302, 'Tô Minh Châu', '0913640593', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 132 Đại lộ Bình Dương, Tầng 11', 1, 1850000000000008289 UNION ALL
    SELECT 1850000000000090303, 'Huỳnh Hoàng Tài', '0933649730', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 213 Đường Hoàng Văn Thụ', 1, 1850000000000008290 UNION ALL
    SELECT 1850000000000090304, 'Đinh Minh Phương', '0943658867', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 348 Đường Phạm Văn Đồng', 1, 1850000000000008291 UNION ALL
    SELECT 1850000000000090305, 'Dương Đức Sơn', '0963668004', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 200 Đường Quốc lộ 1K', 1, 1850000000000008292 UNION ALL
    SELECT 1850000000000090306, 'Trịnh Thùy Oanh', '0973677141', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 185 Đường Nguyễn Văn Cừ', 1, 1850000000000008293 UNION ALL
    SELECT 1850000000000090307, 'Trần Anh Tùng', '0983686278', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 51 Đường Nguyễn Văn Cừ, Tầng 3', 1, 1850000000000008294 UNION ALL
    SELECT 1850000000000090308, 'Võ Thùy Tuyết', '0323695415', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 103 Phố Chùa Láng', 1, 1850000000000008295 UNION ALL
    SELECT 1850000000000090309, 'Đặng Hoàng Toàn', '0333704552', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 209 Phố Bạch Mai', 1, 1850000000000008296 UNION ALL
    SELECT 1850000000000090310, 'Huỳnh Bảo Oanh', '0353713689', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 107 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008297 UNION ALL
    SELECT 1850000000000090311, 'Dương Hoàng Phúc', '0363722826', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 175 Đường Lý Thái Tổ', 1, 1850000000000008298 UNION ALL
    SELECT 1850000000000090312, 'Nguyễn Bảo Hương', '0383731963', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 362 Đường Trần Hưng Đạo, Tầng 7', 1, 1850000000000008299 UNION ALL
    SELECT 1850000000000090313, 'Đặng Anh Toàn', '0393741100', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 373 Đường 3 Tháng 2', 1, 1850000000000008300 UNION ALL
    SELECT 1850000000000090314, 'Vũ Thu Ngân', '0703750237', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 308 Đường Trường Sơn', 1, 1850000000000008301 UNION ALL
    SELECT 1850000000000090315, 'Hồ Quang Khang', '0773759374', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 23 Phố Duy Tân', 1, 1850000000000008302 UNION ALL
    SELECT 1850000000000090316, 'Đặng Phương Yến', '0793768511', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 187 Đường Hùng Vương', 1, 1850000000000008303 UNION ALL
    SELECT 1850000000000090317, 'Trần Bảo Bảo', '0813777648', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 290 Đường Trần Quốc Nghiễn, Tầng 11', 1, 1850000000000008304 UNION ALL
    SELECT 1850000000000090318, 'Mai Gia Lan', '0823786785', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 347 Đường Hàm Nghi', 1, 1850000000000008305 UNION ALL
    SELECT 1850000000000090319, 'Hồ Đức Hiếu', '0833795922', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 147 Đường Hùng Vương', 1, 1850000000000008306 UNION ALL
    SELECT 1850000000000090320, 'Lý Bảo Quỳnh', '0843805059', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 301 Đường Kha Vạn Cân', 1, 1850000000000008307 UNION ALL
    SELECT 1850000000000090321, 'Võ Hữu Tùng', '0853814196', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 74 Đường Đồng Khởi', 1, 1850000000000008308 UNION ALL
    SELECT 1850000000000090322, 'Huỳnh Thị Linh', '0863823333', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 243 Đường Nguyễn Trãi, Tầng 3', 1, 1850000000000008309 UNION ALL
    SELECT 1850000000000090323, 'Tô Hữu Anh', '0883832470', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 341 Đường Nguyễn Hữu Thọ', 1, 1850000000000008310 UNION ALL
    SELECT 1850000000000090324, 'Lê Hồng Mai', '0893841607', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 18 Đường Võ Nguyên Giáp', 1, 1850000000000008311 UNION ALL
    SELECT 1850000000000090325, 'Lý Bảo Khánh', '0903850744', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 154 Đường Hùng Vương', 1, 1850000000000008312 UNION ALL
    SELECT 1850000000000090326, 'Nguyễn Bảo Hoa', '0913859881', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 24 Đường Trường Sơn', 1, 1850000000000008313 UNION ALL
    SELECT 1850000000000090327, 'Đinh Quốc Huy', '0933869018', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 43 Phố Bạch Mai, Tầng 7', 1, 1850000000000008314 UNION ALL
    SELECT 1850000000000090328, 'Vũ Ngọc Phương', '0943878155', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 234 Đường Hùng Vương', 1, 1850000000000008315 UNION ALL
    SELECT 1850000000000090329, 'Mai Bảo Vinh', '0963887292', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 273 Đường Điện Biên Phủ', 1, 1850000000000008316 UNION ALL
    SELECT 1850000000000090330, 'Ngô Thùy Linh', '0973896429', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 173 Đường Hàm Nghi', 1, 1850000000000008317 UNION ALL
    SELECT 1850000000000090331, 'Bùi Bảo Long', '0983905566', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 266 Đường Trần Phú', 1, 1850000000000008318 UNION ALL
    SELECT 1850000000000090332, 'Đặng Thị Nam', '0357366254', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 208 Đường Nguyễn Văn Cừ', 0, 1850000000000008318 UNION ALL
    SELECT 1850000000000090333, 'Trần Ngọc My', '0323914703', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 51 Phố Hai Bà Trưng', 1, 1850000000000008319 UNION ALL
    SELECT 1850000000000090334, 'Trần Hoàng Quân', '0917485039', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 381 Đường Khuất Duy Tiến', 0, 1850000000000008319 UNION ALL
    SELECT 1850000000000090335, 'Ngô Tuấn Toàn', '0333923840', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 154 Đường Trần Hưng Đạo, Tầng 9', 1, 1850000000000008320 UNION ALL
    SELECT 1850000000000090336, 'Đặng Thị Tuấn', '0357603824', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 197 Đường Nguyễn Ái Quốc', 0, 1850000000000008320 UNION ALL
    SELECT 1850000000000090337, 'Huỳnh Phương Bình', '0353932977', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 12 Phố Hàng Bài', 1, 1850000000000008321 UNION ALL
    SELECT 1850000000000090338, 'Trần Hoàng Bình', '0917722609', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 355 Đường Nguyễn An Ninh, Tầng 7', 0, 1850000000000008321 UNION ALL
    SELECT 1850000000000090339, 'Đặng Hoàng Nghĩa', '0363942114', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 129 Đường Nguyễn Hữu Thọ', 1, 1850000000000008322 UNION ALL
    SELECT 1850000000000090340, 'Đặng Thị Hà', '0357841394', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 84 Đường Hạ Long', 0, 1850000000000008322 UNION ALL
    SELECT 1850000000000090341, 'Huỳnh Minh Hân', '0383951251', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 172 Đường Hùng Vương', 1, 1850000000000008323 UNION ALL
    SELECT 1850000000000090342, 'Trần Hoàng Lan', '0917960179', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 221 Đường Trần Hưng Đạo', 0, 1850000000000008323 UNION ALL
    SELECT 1850000000000090343, 'Bùi Hoàng Thành', '0393960388', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 109 Đường Hai Bà Trưng', 1, 1850000000000008324 UNION ALL
    SELECT 1850000000000090344, 'Đặng Thị Nam', '0358078964', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 93 Đường Trần Hưng Đạo', 0, 1850000000000008324 UNION ALL
    SELECT 1850000000000090345, 'Nguyễn Gia Thủy', '0703969525', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 149 Đường Hùng Vương, Tầng 6', 1, 1850000000000008325 UNION ALL
    SELECT 1850000000000090346, 'Nguyễn Gia Thủy', '0703969525', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 252 Đường Trần Phú', 0, 1850000000000008325 UNION ALL
    SELECT 1850000000000090347, 'Lê Hoàng Kiên', '0773978662', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 328 Đường Nguyễn Hữu Thọ', 1, 1850000000000008326 UNION ALL
    SELECT 1850000000000090348, 'Lê Hoàng Kiên', '0773978662', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 378 Đại lộ Hòa Bình, Tầng 4', 0, 1850000000000008326 UNION ALL
    SELECT 1850000000000090349, 'Lê Thu Ly', '0793987799', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 158 Đường Hùng Vương', 1, 1850000000000008327 UNION ALL
    SELECT 1850000000000090350, 'Lê Thu Ly', '0793987799', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 213 Phố Huỳnh Thúc Kháng', 0, 1850000000000008327 UNION ALL
    SELECT 1850000000000090351, 'Đỗ Văn Anh', '0813996936', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 224 Đường Cộng Hòa', 1, 1850000000000008328 UNION ALL
    SELECT 1850000000000090352, 'Đỗ Văn Anh', '0813996936', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 251 Đường Bạch Đằng', 0, 1850000000000008328 UNION ALL
    SELECT 1850000000000090353, 'Đặng Thu Diệp', '0824006073', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 32 Đường Nguyễn Đăng Đạo', 1, 1850000000000008329 UNION ALL
    SELECT 1850000000000090354, 'Đặng Thu Diệp', '0824006073', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 77 Đường 3 Tháng 2', 0, 1850000000000008329 UNION ALL
    SELECT 1850000000000090355, 'Vũ Gia Bảo', '0834015210', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 220 Đường Trần Hưng Đạo, Tầng 3', 1, 1850000000000008330 UNION ALL
    SELECT 1850000000000090356, 'Vũ Gia Bảo', '0834015210', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 245 Phố Hai Bà Trưng', 0, 1850000000000008330 UNION ALL
    SELECT 1850000000000090357, 'Phạm Gia Thu', '0844024347', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 278 Đường Quang Trung', 1, 1850000000000008331 UNION ALL
    SELECT 1850000000000090358, 'Phạm Gia Thu', '0844024347', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 340 Đường Lê Văn Việt, Tầng 13', 0, 1850000000000008331 UNION ALL
    SELECT 1850000000000090359, 'Trịnh Văn Toàn', '0854033484', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 102 Đường Tú Xương', 1, 1850000000000008332 UNION ALL
    SELECT 1850000000000090360, 'Trịnh Văn Toàn', '0854033484', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 176 Đường Hoàng Văn Thụ', 0, 1850000000000008332 UNION ALL
    SELECT 1850000000000090361, 'Trần Bảo Tâm', '0864042621', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 235 Đường Nguyễn Đăng Đạo', 1, 1850000000000008333 UNION ALL
    SELECT 1850000000000090362, 'Trần Bảo Tâm', '0864042621', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 339 Đường Đồng Khởi', 0, 1850000000000008333 UNION ALL
    SELECT 1850000000000090363, 'Huỳnh Hữu Khánh', '0884051758', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 57 Đường Nguyễn Văn Cừ', 1, 1850000000000008334 UNION ALL
    SELECT 1850000000000090364, 'Huỳnh Hữu Khánh', '0884051758', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 59 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008334 UNION ALL
    SELECT 1850000000000090365, 'Phan Thanh Thủy', '0894060895', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 146 Xa lộ Hà Nội, Tầng 12', 1, 1850000000000008335 UNION ALL
    SELECT 1850000000000090366, 'Phan Thanh Thủy', '0894060895', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 193 Đường Hai Bà Trưng', 0, 1850000000000008335 UNION ALL
    SELECT 1850000000000090367, 'Dương Hữu Huy', '0904070032', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 368 Đường Hà Huy Tập', 1, 1850000000000008336 UNION ALL
    SELECT 1850000000000090368, 'Dương Hữu Huy', '0904070032', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 321 Đường Lê Đức Thọ, Tầng 10', 0, 1850000000000008336 UNION ALL
    SELECT 1850000000000090369, 'Huỳnh Minh Uyên', '0914079169', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 89 Đường Nguyễn Văn Cừ', 1, 1850000000000008337 UNION ALL
    SELECT 1850000000000090370, 'Huỳnh Minh Uyên', '0914079169', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 91 Đường Lạch Tray', 0, 1850000000000008337 UNION ALL
    SELECT 1850000000000090371, 'Trần Đức Sơn', '0934088306', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 237 Đường Phạm Văn Đồng', 1, 1850000000000008338 UNION ALL
    SELECT 1850000000000090372, 'Đặng Thị Tuấn', '0359741954', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 315 Đường Nguyễn Văn Cừ', 0, 1850000000000008338 UNION ALL
    SELECT 1850000000000090373, 'Ngô Thị Uyên', '0944097443', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 338 Đường Nguyễn Đăng Đạo', 1, 1850000000000008339 UNION ALL
    SELECT 1850000000000090374, 'Trần Hoàng Bình', '0919860739', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 352 Đường Nguyễn An Ninh', 0, 1850000000000008339 UNION ALL
    SELECT 1850000000000090375, 'Lê Gia Quân', '0964106580', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 156 Đường Lê Thanh Nghị, Tầng 9', 1, 1850000000000008340 UNION ALL
    SELECT 1850000000000090376, 'Đặng Thị Hà', '0359979524', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 242 Đường Võ Văn Tần', 0, 1850000000000008340 UNION ALL
    SELECT 1850000000000090377, 'Trần Gia Vy', '0974115717', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 386 Phố Hàng Bài', 1, 1850000000000008341 UNION ALL
    SELECT 1850000000000090378, 'Trần Hoàng Lan', '0910098309', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 383 Đường Lạch Tray, Tầng 7', 0, 1850000000000008341 UNION ALL
    SELECT 1850000000000090379, 'Nguyễn Anh Việt', '0984124854', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 170 Đường Phạm Văn Thuận', 1, 1850000000000008342 UNION ALL
    SELECT 1850000000000090380, 'Đặng Thị Nam', '0350217094', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 159 Đường Pasteur', 0, 1850000000000008342 UNION ALL
    SELECT 1850000000000090381, 'Đinh Thu Thủy', '0324133991', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 357 Đường Phạm Văn Thuận', 1, 1850000000000008343 UNION ALL
    SELECT 1850000000000090382, 'Trần Hoàng Quân', '0910335879', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 304 Đường Lạch Tray', 0, 1850000000000008343 UNION ALL
    SELECT 1850000000000090383, 'Bùi Quang Huy', '0334143128', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 17 Đường Hà Huy Tập', 1, 1850000000000008344 UNION ALL
    SELECT 1850000000000090384, 'Đặng Thị Tuấn', '0350454664', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 391 Đường Lạch Tray', 0, 1850000000000008344 UNION ALL
    SELECT 1850000000000090385, 'Võ Thanh An', '0354152265', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 125 Đường Yersin, Tầng 6', 1, 1850000000000008345 UNION ALL
    SELECT 1850000000000090386, 'Võ Thanh An', '0354152265', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 181 Đường Nguyễn An Ninh', 0, 1850000000000008345 UNION ALL
    SELECT 1850000000000090387, 'Tô Hữu Phong', '0364161402', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 371 Đường Đồng Khởi', 1, 1850000000000008346 UNION ALL
    SELECT 1850000000000090388, 'Tô Hữu Phong', '0364161402', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 17 Đường Nguyễn Ái Quốc, Tầng 4', 0, 1850000000000008346 UNION ALL
    SELECT 1850000000000090389, 'Dương Gia Tâm', '0384170539', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 115 Đường Nguyễn Chí Thanh', 1, 1850000000000008347 UNION ALL
    SELECT 1850000000000090390, 'Dương Gia Tâm', '0384170539', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 71 Đường Cầu Giấy', 0, 1850000000000008347 UNION ALL
    SELECT 1850000000000090391, 'Trịnh Quang Tùng', '0394179676', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 336 Đường Hai Bà Trưng', 1, 1850000000000008348 UNION ALL
    SELECT 1850000000000090392, 'Trịnh Quang Tùng', '0394179676', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 294 Đường Khuất Duy Tiến', 0, 1850000000000008348 UNION ALL
    SELECT 1850000000000090393, 'Phạm Mỹ Ngân', '0704188813', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 97 Đường Nguyễn Văn Cừ', 1, 1850000000000008349 UNION ALL
    SELECT 1850000000000090394, 'Phạm Mỹ Ngân', '0704188813', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 118 Đường Khuất Duy Tiến', 0, 1850000000000008349 UNION ALL
    SELECT 1850000000000090395, 'Lý Quang Lâm', '0774197950', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 224 Đường Đà Nẵng, Tầng 3', 1, 1850000000000008350 UNION ALL
    SELECT 1850000000000090396, 'Lý Quang Lâm', '0774197950', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 304 Đường Lạch Tray', 0, 1850000000000008350 UNION ALL
    SELECT 1850000000000090397, 'Nguyễn Hồng Thu', '0794207087', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 28 Đường Hùng Vương', 1, 1850000000000008351 UNION ALL
    SELECT 1850000000000090398, 'Nguyễn Hồng Thu', '0794207087', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 356 Đường Nguyễn Ái Quốc, Tầng 13', 0, 1850000000000008351 UNION ALL
    SELECT 1850000000000090399, 'Phan Thanh Tuấn', '0814216224', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 112 Đường Hai Bà Trưng', 1, 1850000000000008352 UNION ALL
    SELECT 1850000000000090400, 'Phan Thanh Tuấn', '0814216224', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 94 Đường Võ Nguyên Giáp', 0, 1850000000000008352
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 5: Địa chỉ (1850000000000090401..1850000000000090500) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090401, 'Đinh Thanh Lan', '0824225361', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 218 Đường Xuân Thủy', 1, 1850000000000008353 UNION ALL
    SELECT 1850000000000090402, 'Đinh Thanh Lan', '0824225361', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 388 Đường Võ Nguyên Giáp', 0, 1850000000000008353 UNION ALL
    SELECT 1850000000000090403, 'Lý Quốc Nghĩa', '0834234498', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 92 Phố Chùa Láng', 1, 1850000000000008354 UNION ALL
    SELECT 1850000000000090404, 'Lý Quốc Nghĩa', '0834234498', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 369 Đường Phạm Hùng', 0, 1850000000000008354 UNION ALL
    SELECT 1850000000000090405, 'Huỳnh Khánh An', '0844243635', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 226 Đường Hùng Vương, Tầng 12', 1, 1850000000000008355 UNION ALL
    SELECT 1850000000000090406, 'Huỳnh Khánh An', '0844243635', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 152 Phố Lý Thường Kiệt', 0, 1850000000000008355 UNION ALL
    SELECT 1850000000000090407, 'Đinh Quang Nghĩa', '0854252772', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 22 Đường Hồ Sen', 1, 1850000000000008356 UNION ALL
    SELECT 1850000000000090408, 'Đinh Quang Nghĩa', '0854252772', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 305 Đường Võ Văn Tần, Tầng 10', 0, 1850000000000008356 UNION ALL
    SELECT 1850000000000090409, 'Bùi Thanh Trang', '0864261909', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 189 Đường Hùng Vương', 1, 1850000000000008357 UNION ALL
    SELECT 1850000000000090410, 'Bùi Thanh Trang', '0864261909', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 215 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008357 UNION ALL
    SELECT 1850000000000090411, 'Đinh Tuấn Huy', '0884271046', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 364 Đường Đà Nẵng', 1, 1850000000000008358 UNION ALL
    SELECT 1850000000000090412, 'Đặng Thị Hà', '0352117654', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 320 Đường Nguyễn Ái Quốc', 0, 1850000000000008358 UNION ALL
    SELECT 1850000000000090413, 'Lê Thị Hiền', '0894280183', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 96 Đường Hồ Sen', 1, 1850000000000008359 UNION ALL
    SELECT 1850000000000090414, 'Trần Hoàng Lan', '0912236439', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 56 Đường Cầu Giấy', 0, 1850000000000008359 UNION ALL
    SELECT 1850000000000090415, 'Đinh Hữu Minh', '0904289320', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 171 Đường Hai Bà Trưng, Tầng 9', 1, 1850000000000008360 UNION ALL
    SELECT 1850000000000090416, 'Đặng Thị Nam', '0352355224', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 255 Đường Láng', 0, 1850000000000008360 UNION ALL
    SELECT 1850000000000090417, 'Nguyễn Bảo Quỳnh', '0914298457', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 12 Đường Đà Nẵng', 1, 1850000000000008361 UNION ALL
    SELECT 1850000000000090418, 'Trần Hoàng Quân', '0912474009', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 365 Đường Nguyễn Thiện Thuật, Tầng 7', 0, 1850000000000008361 UNION ALL
    SELECT 1850000000000090419, 'Phạm Anh Khang', '0934307594', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 131 Đường Nguyễn Trãi', 1, 1850000000000008362 UNION ALL
    SELECT 1850000000000090420, 'Đặng Thị Tuấn', '0352592794', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 180 Đường Nguyễn Thiện Thuật', 0, 1850000000000008362 UNION ALL
    SELECT 1850000000000090421, 'Lê Thanh Linh', '0944316731', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 328 Đường Điện Biên Phủ', 1, 1850000000000008363 UNION ALL
    SELECT 1850000000000090422, 'Trần Hoàng Bình', '0912711579', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 356 Phố Trần Hữu Dực', 0, 1850000000000008363 UNION ALL
    SELECT 1850000000000090423, 'Hồ Hoàng Hiếu', '0964325868', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 102 Đường Tú Xương', 1, 1850000000000008364 UNION ALL
    SELECT 1850000000000090424, 'Đặng Thị Hà', '0352830364', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 174 Đường Xuân Thủy', 0, 1850000000000008364 UNION ALL
    SELECT 1850000000000090425, 'Huỳnh Ngọc Anh', '0974335005', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 235 Đường Đà Nẵng, Tầng 6', 1, 1850000000000008365 UNION ALL
    SELECT 1850000000000090426, 'Huỳnh Ngọc Anh', '0974335005', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 216 Phố Tràng Tiền', 0, 1850000000000008365 UNION ALL
    SELECT 1850000000000090427, 'Phan Đức Nghĩa', '0984344142', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 321 Đường Đồng Khởi', 1, 1850000000000008366 UNION ALL
    SELECT 1850000000000090428, 'Phan Đức Nghĩa', '0984344142', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 368 Đường Phạm Hùng, Tầng 4', 0, 1850000000000008366 UNION ALL
    SELECT 1850000000000090429, 'Lý Hồng Ly', '0324353279', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 169 Đường Yersin', 1, 1850000000000008367 UNION ALL
    SELECT 1850000000000090430, 'Lý Hồng Ly', '0324353279', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 240 Đường Nguyễn Ái Quốc', 0, 1850000000000008367 UNION ALL
    SELECT 1850000000000090431, 'Võ Quốc Kiên', '0334362416', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 223 Đường Quang Trung', 1, 1850000000000008368 UNION ALL
    SELECT 1850000000000090432, 'Võ Quốc Kiên', '0334362416', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 344 Đường Lạch Tray', 0, 1850000000000008368 UNION ALL
    SELECT 1850000000000090433, 'Vũ Phương Hương', '0354371553', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 38 Đường Nguyễn Văn Cừ', 1, 1850000000000008369 UNION ALL
    SELECT 1850000000000090434, 'Vũ Phương Hương', '0354371553', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 25 Đường Nguyễn Ái Quốc', 0, 1850000000000008369 UNION ALL
    SELECT 1850000000000090435, 'Dương Quốc Thắng', '0364380690', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 285 Đường Kha Vạn Cân, Tầng 3', 1, 1850000000000008370 UNION ALL
    SELECT 1850000000000090436, 'Dương Quốc Thắng', '0364380690', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 253 Đường Nguyễn Văn Cừ', 0, 1850000000000008370 UNION ALL
    SELECT 1850000000000090437, 'Dương Bảo Anh', '0384389827', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 343 Đường Nguyễn Huệ', 1, 1850000000000008371 UNION ALL
    SELECT 1850000000000090438, 'Dương Bảo Anh', '0384389827', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 24 Đường Lê Thanh Nghị, Tầng 13', 0, 1850000000000008371 UNION ALL
    SELECT 1850000000000090439, 'Trịnh Gia Cường', '0394398964', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 106 Phố Trần Hữu Dực', 1, 1850000000000008372 UNION ALL
    SELECT 1850000000000090440, 'Trịnh Gia Cường', '0394398964', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 175 Đường Bạch Đằng', 0, 1850000000000008372 UNION ALL
    SELECT 1850000000000090441, 'Lê Minh Bình', '0704408101', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 328 Phố Hàng Bài', 1, 1850000000000008373 UNION ALL
    SELECT 1850000000000090442, 'Lê Minh Bình', '0704408101', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 390 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008373 UNION ALL
    SELECT 1850000000000090443, 'Trịnh Quốc Huy', '0774417238', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 23 Đường Hà Huy Tập', 1, 1850000000000008374 UNION ALL
    SELECT 1850000000000090444, 'Trịnh Quốc Huy', '0774417238', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 43 Đường Hạ Long', 0, 1850000000000008374 UNION ALL
    SELECT 1850000000000090445, 'Đinh Gia Thảo', '0794426375', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 274 Đường Cộng Hòa, Tầng 12', 1, 1850000000000008375 UNION ALL
    SELECT 1850000000000090446, 'Đinh Gia Thảo', '0794426375', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 196 Đường Nguyễn Huệ', 0, 1850000000000008375 UNION ALL
    SELECT 1850000000000090447, 'Bùi Minh Nhật', '0814435512', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 383 Đường Lê Thanh Nghị', 1, 1850000000000008376 UNION ALL
    SELECT 1850000000000090448, 'Bùi Minh Nhật', '0814435512', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 389 Đường Võ Văn Tần, Tầng 10', 0, 1850000000000008376 UNION ALL
    SELECT 1850000000000090449, 'Tô Khánh Ly', '0824444649', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 225 Đường Điện Biên Phủ', 1, 1850000000000008377 UNION ALL
    SELECT 1850000000000090450, 'Tô Khánh Ly', '0824444649', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 174 Phố Tràng Tiền', 0, 1850000000000008377 UNION ALL
    SELECT 1850000000000090451, 'Phạm Văn Vinh', '0834453786', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 359 Đường Hà Huy Tập', 1, 1850000000000008378 UNION ALL
    SELECT 1850000000000090452, 'Đặng Thị Nam', '0354493354', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 298 Đường Nguyễn Huệ', 0, 1850000000000008378 UNION ALL
    SELECT 1850000000000090453, 'Trần Khánh Dung', '0844462923', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 48 Đường Hùng Vương', 1, 1850000000000008379 UNION ALL
    SELECT 1850000000000090454, 'Trần Hoàng Quân', '0914612139', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 33 Đường Lê Văn Việt', 0, 1850000000000008379 UNION ALL
    SELECT 1850000000000090455, 'Hoàng Đức Khánh', '0854472060', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 291 Đường Mậu Thân, Tầng 9', 1, 1850000000000008380 UNION ALL
    SELECT 1850000000000090456, 'Đặng Thị Tuấn', '0354730924', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 183 Đường Trần Hưng Đạo', 0, 1850000000000008380 UNION ALL
    SELECT 1850000000000090457, 'Phan Bảo Hiền', '0864481197', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 63 Đường Điện Biên Phủ', 1, 1850000000000008381 UNION ALL
    SELECT 1850000000000090458, 'Trần Hoàng Bình', '0914849709', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 63 Đường Trần Hưng Đạo, Tầng 7', 0, 1850000000000008381 UNION ALL
    SELECT 1850000000000090459, 'Lý Hữu Hải', '0884490334', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 101 Đường Trần Phú', 1, 1850000000000008382 UNION ALL
    SELECT 1850000000000090460, 'Đặng Thị Hà', '0354968494', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 255 Đường Phạm Hùng', 0, 1850000000000008382 UNION ALL
    SELECT 1850000000000090461, 'Lý Thị Thủy', '0894499471', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 365 Đường Trần Hưng Đạo', 1, 1850000000000008383 UNION ALL
    SELECT 1850000000000090462, 'Trần Hoàng Lan', '0915087279', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 387 Đường Tú Xương', 0, 1850000000000008383 UNION ALL
    SELECT 1850000000000090463, 'Nguyễn Tuấn Phong', '0904508608', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 148 Đường Hai Bà Trưng', 1, 1850000000000008384 UNION ALL
    SELECT 1850000000000090464, 'Đặng Thị Nam', '0355206064', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 58 Phố Hàng Bài', 0, 1850000000000008384 UNION ALL
    SELECT 1850000000000090465, 'Trịnh Thùy Diệp', '0914517745', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 211 Đường 30 Tháng 4, Tầng 6', 1, 1850000000000008385 UNION ALL
    SELECT 1850000000000090466, 'Trịnh Thùy Diệp', '0914517745', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 269 Phố Chùa Láng', 0, 1850000000000008385 UNION ALL
    SELECT 1850000000000090467, 'Vũ Anh Phúc', '0934526882', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 338 Đường Đồng Khởi', 1, 1850000000000008386 UNION ALL
    SELECT 1850000000000090468, 'Vũ Anh Phúc', '0934526882', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 377 Đường Nguyễn Huệ, Tầng 4', 0, 1850000000000008386 UNION ALL
    SELECT 1850000000000090469, 'Mai Gia Thu', '0944536019', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 189 Đường Quang Trung', 1, 1850000000000008387 UNION ALL
    SELECT 1850000000000090470, 'Mai Gia Thu', '0944536019', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 222 Đường Hà Huy Tập', 0, 1850000000000008387 UNION ALL
    SELECT 1850000000000090471, 'Võ Thanh Thành', '0964545156', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 258 Đường Nguyễn Trãi', 1, 1850000000000008388 UNION ALL
    SELECT 1850000000000090472, 'Võ Thanh Thành', '0964545156', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 380 Đường Xuân Thủy', 0, 1850000000000008388 UNION ALL
    SELECT 1850000000000090473, 'Dương Khánh Ngân', '0974554293', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 138 Đường Lê Lợi', 1, 1850000000000008389 UNION ALL
    SELECT 1850000000000090474, 'Dương Khánh Ngân', '0974554293', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 199 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008389 UNION ALL
    SELECT 1850000000000090475, 'Phan Minh Khang', '0984563430', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 304 Đường Yersin, Tầng 3', 1, 1850000000000008390 UNION ALL
    SELECT 1850000000000090476, 'Phan Minh Khang', '0984563430', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 330 Đường Nguyễn An Ninh', 0, 1850000000000008390 UNION ALL
    SELECT 1850000000000090477, 'Trần Thùy Thủy', '0324572567', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 384 Đường Trần Hưng Đạo', 1, 1850000000000008391 UNION ALL
    SELECT 1850000000000090478, 'Trần Thùy Thủy', '0324572567', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 385 Đường Võ Nguyên Giáp, Tầng 13', 0, 1850000000000008391 UNION ALL
    SELECT 1850000000000090479, 'Dương Đức Nhật', '0334581704', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 119 Đường Mậu Thân', 1, 1850000000000008392 UNION ALL
    SELECT 1850000000000090480, 'Dương Đức Nhật', '0334581704', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 235 Đường Láng', 0, 1850000000000008392 UNION ALL
    SELECT 1850000000000090481, 'Đỗ Bảo Nhung', '0354590841', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 309 Đường Quang Trung', 1, 1850000000000008393 UNION ALL
    SELECT 1850000000000090482, 'Đỗ Bảo Nhung', '0354590841', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 368 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008393 UNION ALL
    SELECT 1850000000000090483, 'Bùi Tuấn Khang', '0364599978', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 131 Đường Điện Biên Phủ', 1, 1850000000000008394 UNION ALL
    SELECT 1850000000000090484, 'Bùi Tuấn Khang', '0364599978', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 176 Đường Võ Nguyên Giáp', 0, 1850000000000008394 UNION ALL
    SELECT 1850000000000090485, 'Dương Hồng Hà', '0384609115', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 162 Đường Hùng Vương, Tầng 12', 1, 1850000000000008395 UNION ALL
    SELECT 1850000000000090486, 'Dương Hồng Hà', '0384609115', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 254 Phố Lý Thường Kiệt', 0, 1850000000000008395 UNION ALL
    SELECT 1850000000000090487, 'Dương Hoàng Minh', '0394618252', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 96 Đường Hùng Vương', 1, 1850000000000008396 UNION ALL
    SELECT 1850000000000090488, 'Dương Hoàng Minh', '0394618252', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 355 Đường Nguyễn Huệ, Tầng 10', 0, 1850000000000008396 UNION ALL
    SELECT 1850000000000090489, 'Trần Thu Trang', '0704627389', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 244 Đường Hùng Vương', 1, 1850000000000008397 UNION ALL
    SELECT 1850000000000090490, 'Trần Thu Trang', '0704627389', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 128 Đường Trần Phú', 0, 1850000000000008397 UNION ALL
    SELECT 1850000000000090491, 'Phan Tuấn Việt', '0774636526', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 364 Đường Điện Biên Phủ', 1, 1850000000000008398 UNION ALL
    SELECT 1850000000000090492, 'Đặng Thị Tuấn', '0356869054', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 305 Đường Võ Nguyên Giáp', 0, 1850000000000008398 UNION ALL
    SELECT 1850000000000090493, 'Hồ Minh Dung', '0794645663', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 60 Phố Tạ Quang Bửu', 1, 1850000000000008399 UNION ALL
    SELECT 1850000000000090494, 'Trần Hoàng Bình', '0916987839', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 87 Đường Trần Hưng Đạo', 0, 1850000000000008399 UNION ALL
    SELECT 1850000000000090495, 'Lý Đức Khánh', '0814654800', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 232 Đường Trần Hưng Đạo, Tầng 9', 1, 1850000000000008400 UNION ALL
    SELECT 1850000000000090496, 'Đặng Thị Hà', '0357106624', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 244 Đường Hoàng Văn Thụ', 0, 1850000000000008400 UNION ALL
    SELECT 1850000000000090497, 'Đặng Gia Nhung', '0824663937', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 334 Đường Cộng Hòa', 1, 1850000000000008401 UNION ALL
    SELECT 1850000000000090498, 'Trần Hoàng Lan', '0917225409', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 101 Đường Nguyễn Văn Cừ, Tầng 7', 0, 1850000000000008401 UNION ALL
    SELECT 1850000000000090499, 'Vũ Quốc Sơn', '0834673074', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 94 Đường Nguyễn Văn Cừ', 1, 1850000000000008402 UNION ALL
    SELECT 1850000000000090500, 'Đặng Thị Nam', '0357344194', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 277 Đường Võ Nguyên Giáp', 0, 1850000000000008402
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 6: Địa chỉ (1850000000000090501..1850000000000090600) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090501, 'Hoàng Bảo Nhi', '0844682211', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 273 Đường Hùng Vương', 1, 1850000000000008403 UNION ALL
    SELECT 1850000000000090502, 'Trần Hoàng Quân', '0917462979', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 326 Đường Hạ Long', 0, 1850000000000008403 UNION ALL
    SELECT 1850000000000090503, 'Bùi Anh Minh', '0854691348', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 168 Đường Hùng Vương', 1, 1850000000000008404 UNION ALL
    SELECT 1850000000000090504, 'Đặng Thị Tuấn', '0357581764', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 131 Đường Trần Hưng Đạo', 0, 1850000000000008404 UNION ALL
    SELECT 1850000000000090505, 'Tô Thu Nhi', '0864700485', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 225 Đường 30 Tháng 4, Tầng 6', 1, 1850000000000008405 UNION ALL
    SELECT 1850000000000090506, 'Tô Thu Nhi', '0864700485', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 191 Đường Nguyễn Hữu Thọ', 0, 1850000000000008405 UNION ALL
    SELECT 1850000000000090507, 'Trịnh Anh Đạt', '0884709622', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 70 Đường Hồ Sen', 1, 1850000000000008406 UNION ALL
    SELECT 1850000000000090508, 'Trịnh Anh Đạt', '0884709622', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 101 Đường Nguyễn Ái Quốc, Tầng 4', 0, 1850000000000008406 UNION ALL
    SELECT 1850000000000090509, 'Phan Phương Quỳnh', '0894718759', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 264 Đường Nguyễn Trãi', 1, 1850000000000008407 UNION ALL
    SELECT 1850000000000090510, 'Phan Phương Quỳnh', '0894718759', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 115 Đường Nguyễn An Ninh', 0, 1850000000000008407 UNION ALL
    SELECT 1850000000000090511, 'Phan Bảo Minh', '0904727896', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 307 Đường Tú Xương', 1, 1850000000000008408 UNION ALL
    SELECT 1850000000000090512, 'Phan Bảo Minh', '0904727896', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 21 Đường Trần Hưng Đạo', 0, 1850000000000008408 UNION ALL
    SELECT 1850000000000090513, 'Dương Thanh My', '0914737033', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 100 Đường Bạch Đằng', 1, 1850000000000008409 UNION ALL
    SELECT 1850000000000090514, 'Dương Thanh My', '0914737033', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 202 Đường Trần Hưng Đạo', 0, 1850000000000008409 UNION ALL
    SELECT 1850000000000090515, 'Dương Quốc Toàn', '0934746170', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 220 Phố Duy Tân, Tầng 3', 1, 1850000000000008410 UNION ALL
    SELECT 1850000000000090516, 'Dương Quốc Toàn', '0934746170', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 361 Đường Lê Văn Lương', 0, 1850000000000008410 UNION ALL
    SELECT 1850000000000090517, 'Đặng Gia Thủy', '0944755307', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 369 Đường Trần Thái Tông', 1, 1850000000000008411 UNION ALL
    SELECT 1850000000000090518, 'Đặng Gia Thủy', '0944755307', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 47 Đường Cầu Giấy, Tầng 13', 0, 1850000000000008411 UNION ALL
    SELECT 1850000000000090519, 'Võ Đức Bảo', '0964764444', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 182 Đường Mậu Thân', 1, 1850000000000008412 UNION ALL
    SELECT 1850000000000090520, 'Võ Đức Bảo', '0964764444', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 264 Đường Bạch Đằng', 0, 1850000000000008412 UNION ALL
    SELECT 1850000000000090521, 'Vũ Thu Mai', '0974773581', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 283 Đường Quang Trung', 1, 1850000000000008413 UNION ALL
    SELECT 1850000000000090522, 'Vũ Thu Mai', '0974773581', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 332 Đường Nguyễn Huệ', 0, 1850000000000008413 UNION ALL
    SELECT 1850000000000090523, 'Vũ Bảo Hải', '0984782718', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 200 Phố Tràng Tiền', 1, 1850000000000008414 UNION ALL
    SELECT 1850000000000090524, 'Vũ Bảo Hải', '0984782718', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 46 Đường Võ Nguyên Giáp', 0, 1850000000000008414 UNION ALL
    SELECT 1850000000000090525, 'Nguyễn Thu Hoa', '0324791855', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 202 Đường Pasteur, Tầng 12', 1, 1850000000000008415 UNION ALL
    SELECT 1850000000000090526, 'Nguyễn Thu Hoa', '0324791855', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 343 Đường Nguyễn Văn Cừ', 0, 1850000000000008415 UNION ALL
    SELECT 1850000000000090527, 'Nguyễn Hữu Huy', '0334800992', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 94 Đường Lê Văn Việt', 1, 1850000000000008416 UNION ALL
    SELECT 1850000000000090528, 'Nguyễn Hữu Huy', '0334800992', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 28 Đường 30 Tháng 4, Tầng 10', 0, 1850000000000008416 UNION ALL
    SELECT 1850000000000090529, 'Trần Mỹ Hương', '0354810129', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 113 Đường Nguyễn Trãi', 1, 1850000000000008417 UNION ALL
    SELECT 1850000000000090530, 'Trần Mỹ Hương', '0354810129', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 141 Đường Kha Vạn Cân', 0, 1850000000000008417 UNION ALL
    SELECT 1850000000000090531, 'Phạm Hữu Anh', '0364819266', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 335 Đường Kha Vạn Cân', 1, 1850000000000008418 UNION ALL
    SELECT 1850000000000090532, 'Đặng Thị Hà', '0359244754', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 292 Phố Hai Bà Trưng', 0, 1850000000000008418 UNION ALL
    SELECT 1850000000000090533, 'Tô Mỹ Ngân', '0384828403', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 151 Đường Yersin', 1, 1850000000000008419 UNION ALL
    SELECT 1850000000000090534, 'Trần Hoàng Lan', '0919363539', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 83 Đường Lê Văn Việt', 0, 1850000000000008419 UNION ALL
    SELECT 1850000000000090535, 'Lê Tuấn Thịnh', '0394837540', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 305 Đường Phạm Văn Thuận, Tầng 9', 1, 1850000000000008420 UNION ALL
    SELECT 1850000000000090536, 'Đặng Thị Nam', '0359482324', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 376 Đường Bạch Đằng', 0, 1850000000000008420 UNION ALL
    SELECT 1850000000000090537, 'Đinh Thị Giang', '0704846677', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 82 Đường Phạm Văn Đồng', 1, 1850000000000008421 UNION ALL
    SELECT 1850000000000090538, 'Trần Hoàng Quân', '0919601109', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 374 Đường Võ Nguyên Giáp, Tầng 7', 0, 1850000000000008421 UNION ALL
    SELECT 1850000000000090539, 'Hoàng Gia Tài', '0774855814', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 147 Đường Phạm Văn Thuận', 1, 1850000000000008422 UNION ALL
    SELECT 1850000000000090540, 'Đặng Thị Tuấn', '0359719894', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 213 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008422 UNION ALL
    SELECT 1850000000000090541, 'Nguyễn Thanh Oanh', '0794864951', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 289 Đường Lê Văn Lương', 1, 1850000000000008423 UNION ALL
    SELECT 1850000000000090542, 'Trần Hoàng Bình', '0919838679', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 78 Đường Võ Nguyên Giáp', 0, 1850000000000008423 UNION ALL
    SELECT 1850000000000090543, 'Dương Văn Thắng', '0814874088', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 172 Đường Hồ Sen', 1, 1850000000000008424 UNION ALL
    SELECT 1850000000000090544, 'Đặng Thị Hà', '0359957464', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 157 Đường Khuất Duy Tiến', 0, 1850000000000008424 UNION ALL
    SELECT 1850000000000090545, 'Trịnh Hồng Oanh', '0824883225', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 326 Đường Hà Huy Tập, Tầng 6', 1, 1850000000000008425 UNION ALL
    SELECT 1850000000000090546, 'Trịnh Hồng Oanh', '0824883225', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 213 Phố Chùa Láng', 0, 1850000000000008425 UNION ALL
    SELECT 1850000000000090547, 'Huỳnh Hoàng Long', '0834892362', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 92 Đường Đồng Khởi', 1, 1850000000000008426 UNION ALL
    SELECT 1850000000000090548, 'Huỳnh Hoàng Long', '0834892362', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 131 Đường Hàm Nghi, Tầng 4', 0, 1850000000000008426 UNION ALL
    SELECT 1850000000000090549, 'Tô Minh Hạnh', '0844901499', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 228 Đường Lê Duẩn', 1, 1850000000000008427 UNION ALL
    SELECT 1850000000000090550, 'Tô Minh Hạnh', '0844901499', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 187 Đường Hạ Long', 0, 1850000000000008427 UNION ALL
    SELECT 1850000000000090551, 'Trịnh Hoàng Hiếu', '0854910636', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 275 Đường Cộng Hòa', 1, 1850000000000008428 UNION ALL
    SELECT 1850000000000090552, 'Trịnh Hoàng Hiếu', '0854910636', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 325 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008428 UNION ALL
    SELECT 1850000000000090553, 'Đỗ Khánh Nhi', '0864919773', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 81 Đường Võ Văn Tần', 1, 1850000000000008429 UNION ALL
    SELECT 1850000000000090554, 'Đỗ Khánh Nhi', '0864919773', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 144 Đường Nguyễn An Ninh', 0, 1850000000000008429 UNION ALL
    SELECT 1850000000000090555, 'Đinh Thanh Phúc', '0884928910', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 247 Đường Hà Huy Tập, Tầng 3', 1, 1850000000000008430 UNION ALL
    SELECT 1850000000000090556, 'Đinh Thanh Phúc', '0884928910', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 304 Đường Hàm Nghi', 0, 1850000000000008430 UNION ALL
    SELECT 1850000000000090557, 'Huỳnh Khánh Lan', '0894938047', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 93 Đường Phạm Văn Đồng', 1, 1850000000000008431 UNION ALL
    SELECT 1850000000000090558, 'Huỳnh Khánh Lan', '0894938047', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 12 Đường Trần Hưng Đạo, Tầng 13', 0, 1850000000000008431 UNION ALL
    SELECT 1850000000000090559, 'Hồ Tuấn Sơn', '0904947184', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 171 Đường Hai Bà Trưng', 1, 1850000000000008432 UNION ALL
    SELECT 1850000000000090560, 'Hồ Tuấn Sơn', '0904947184', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 204 Đường Hoàng Văn Thụ', 0, 1850000000000008432 UNION ALL
    SELECT 1850000000000090561, 'Tô Mỹ Thảo', '0914956321', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 369 Đường Xuân Thủy', 1, 1850000000000008433 UNION ALL
    SELECT 1850000000000090562, 'Tô Mỹ Thảo', '0914956321', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 33 Đường Nguyễn Văn Cừ', 0, 1850000000000008433 UNION ALL
    SELECT 1850000000000090563, 'Vũ Hữu Huy', '0934965458', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 147 Đường Hùng Vương', 1, 1850000000000008434 UNION ALL
    SELECT 1850000000000090564, 'Vũ Hữu Huy', '0934965458', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 74 Đường Lê Duẩn', 0, 1850000000000008434 UNION ALL
    SELECT 1850000000000090565, 'Phạm Thu Anh', '0944974595', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 268 Đường Hùng Vương, Tầng 12', 1, 1850000000000008435 UNION ALL
    SELECT 1850000000000090566, 'Phạm Thu Anh', '0944974595', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 309 Đường Nguyễn An Ninh', 0, 1850000000000008435 UNION ALL
    SELECT 1850000000000090567, 'Hoàng Đức Anh', '0964983732', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 70 Đường Nguyễn Văn Cừ', 1, 1850000000000008436 UNION ALL
    SELECT 1850000000000090568, 'Hoàng Đức Anh', '0964983732', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 133 Đường Xô Viết Nghệ Tĩnh, Tầng 10', 0, 1850000000000008436 UNION ALL
    SELECT 1850000000000090569, 'Nguyễn Phương Quỳnh', '0974992869', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 204 Đường Đại Cồ Việt', 1, 1850000000000008437 UNION ALL
    SELECT 1850000000000090570, 'Nguyễn Phương Quỳnh', '0974992869', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 281 Đường 3 Tháng 2', 0, 1850000000000008437 UNION ALL
    SELECT 1850000000000090571, 'Bùi Anh Toàn', '0985002006', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 281 Đường Nguyễn Trãi', 1, 1850000000000008438 UNION ALL
    SELECT 1850000000000090572, 'Đặng Thị Nam', '0351620454', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 302 Đường Nguyễn Ái Quốc', 0, 1850000000000008438 UNION ALL
    SELECT 1850000000000090573, 'Lê Gia An', '0325011143', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 227 Đường Yersin', 1, 1850000000000008439 UNION ALL
    SELECT 1850000000000090574, 'Trần Hoàng Quân', '0911739239', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 174 Đường 30 Tháng 4', 0, 1850000000000008439 UNION ALL
    SELECT 1850000000000090575, 'Hồ Thanh Khánh', '0335020280', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 381 Phố Trần Hữu Dực, Tầng 9', 1, 1850000000000008440 UNION ALL
    SELECT 1850000000000090576, 'Đặng Thị Tuấn', '0351858024', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 341 Đường Lê Đức Thọ', 0, 1850000000000008440 UNION ALL
    SELECT 1850000000000090577, 'Trịnh Khánh Mai', '0355029417', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 48 Đường Đại Cồ Việt', 1, 1850000000000008441 UNION ALL
    SELECT 1850000000000090578, 'Trần Hoàng Bình', '0911976809', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 168 Đường Kha Vạn Cân, Tầng 7', 0, 1850000000000008441 UNION ALL
    SELECT 1850000000000090579, 'Huỳnh Bảo Tùng', '0365038554', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 298 Đường Hàm Nghi', 1, 1850000000000008442 UNION ALL
    SELECT 1850000000000090580, 'Đặng Thị Hà', '0352095594', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 205 Đường Trần Hưng Đạo', 0, 1850000000000008442 UNION ALL
    SELECT 1850000000000090581, 'Hoàng Khánh Ngọc', '0385047691', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 344 Đường Hồ Sen', 1, 1850000000000008443 UNION ALL
    SELECT 1850000000000090582, 'Trần Hoàng Lan', '0912214379', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 390 Đường Hoàng Văn Thụ', 0, 1850000000000008443 UNION ALL
    SELECT 1850000000000090583, 'Đỗ Hữu Huy', '0395056828', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 189 Phố Trần Hữu Dực', 1, 1850000000000008444 UNION ALL
    SELECT 1850000000000090584, 'Đặng Thị Nam', '0352333164', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 197 Đường Nguyễn Văn Linh', 0, 1850000000000008444 UNION ALL
    SELECT 1850000000000090585, 'Hoàng Hồng Vy', '0705065965', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 351 Đường Phạm Văn Thuận, Tầng 6', 1, 1850000000000008445 UNION ALL
    SELECT 1850000000000090586, 'Hoàng Hồng Vy', '0705065965', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 320 Đường Đồng Khởi', 0, 1850000000000008445 UNION ALL
    SELECT 1850000000000090587, 'Đỗ Quang Khang', '0775075102', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 105 Đường Nguyễn Hữu Thọ', 1, 1850000000000008446 UNION ALL
    SELECT 1850000000000090588, 'Đỗ Quang Khang', '0775075102', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 167 Đường Phạm Hùng, Tầng 4', 0, 1850000000000008446 UNION ALL
    SELECT 1850000000000090589, 'Đinh Phương Tuyết', '0795084239', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 212 Đường Nguyễn Huệ', 1, 1850000000000008447 UNION ALL
    SELECT 1850000000000090590, 'Đinh Phương Tuyết', '0795084239', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 240 Đường Hạ Long', 0, 1850000000000008447 UNION ALL
    SELECT 1850000000000090591, 'Đinh Thanh Vinh', '0815093376', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 371 Đường Hai Bà Trưng', 1, 1850000000000008448 UNION ALL
    SELECT 1850000000000090592, 'Đinh Thanh Vinh', '0815093376', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 381 Đường Bạch Đằng', 0, 1850000000000008448 UNION ALL
    SELECT 1850000000000090593, 'Huỳnh Khánh Uyên', '0825102513', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 224 Đường Lê Lợi', 1, 1850000000000008449 UNION ALL
    SELECT 1850000000000090594, 'Huỳnh Khánh Uyên', '0825102513', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 135 Đường Nguyễn Huệ', 0, 1850000000000008449 UNION ALL
    SELECT 1850000000000090595, 'Vũ Thanh Nam', '0835111650', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 261 Đường Hà Huy Tập, Tầng 3', 1, 1850000000000008450 UNION ALL
    SELECT 1850000000000090596, 'Vũ Thanh Nam', '0835111650', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 379 Xa lộ Hà Nội', 0, 1850000000000008450 UNION ALL
    SELECT 1850000000000090597, 'Trịnh Ngọc Nhung', '0845120787', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 23 Đường Hà Huy Tập', 1, 1850000000000008451 UNION ALL
    SELECT 1850000000000090598, 'Trịnh Ngọc Nhung', '0845120787', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 164 Phố Huỳnh Thúc Kháng, Tầng 13', 0, 1850000000000008451 UNION ALL
    SELECT 1850000000000090599, 'Vũ Văn Hải', '0855129924', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 235 Đường Hà Huy Tập', 1, 1850000000000008452 UNION ALL
    SELECT 1850000000000090600, 'Vũ Văn Hải', '0855129924', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 244 Đường Nguyễn An Ninh', 0, 1850000000000008452
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 7: Địa chỉ (1850000000000090601..1850000000000090700) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090601, 'Nguyễn Minh Hiền', '0865139061', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 337 Đường Đại Cồ Việt', 1, 1850000000000008453 UNION ALL
    SELECT 1850000000000090602, 'Nguyễn Minh Hiền', '0865139061', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 43 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008453 UNION ALL
    SELECT 1850000000000090603, 'Hoàng Minh Nghĩa', '0885148198', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 201 Đường Nguyễn Đăng Đạo', 1, 1850000000000008454 UNION ALL
    SELECT 1850000000000090604, 'Hoàng Minh Nghĩa', '0885148198', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 104 Đường 30 Tháng 4', 0, 1850000000000008454 UNION ALL
    SELECT 1850000000000090605, 'Bùi Minh Hương', '0895157335', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 258 Đường Nguyễn Trãi, Tầng 12', 1, 1850000000000008455 UNION ALL
    SELECT 1850000000000090606, 'Bùi Minh Hương', '0895157335', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 298 Đường Nguyễn Văn Cừ', 0, 1850000000000008455 UNION ALL
    SELECT 1850000000000090607, 'Lê Tuấn Dũng', '0905166472', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 136 Đường Quang Trung', 1, 1850000000000008456 UNION ALL
    SELECT 1850000000000090608, 'Lê Tuấn Dũng', '0905166472', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 62 Đường Võ Nguyên Giáp, Tầng 10', 0, 1850000000000008456 UNION ALL
    SELECT 1850000000000090609, 'Ngô Minh Tuyết', '0915175609', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 290 Phố Hàng Bài', 1, 1850000000000008457 UNION ALL
    SELECT 1850000000000090610, 'Ngô Minh Tuyết', '0915175609', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 338 Đường 30 Tháng 4', 0, 1850000000000008457 UNION ALL
    SELECT 1850000000000090611, 'Vũ Đức Nam', '0935184746', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 358 Đường Đồng Khởi', 1, 1850000000000008458 UNION ALL
    SELECT 1850000000000090612, 'Đặng Thị Tuấn', '0353996154', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 75 Đường Pasteur', 0, 1850000000000008458 UNION ALL
    SELECT 1850000000000090613, 'Đỗ Khánh Hoa', '0945193883', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 147 Đường Lê Văn Lương', 1, 1850000000000008459 UNION ALL
    SELECT 1850000000000090614, 'Trần Hoàng Bình', '0914114939', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 186 Đường Võ Nguyên Giáp', 0, 1850000000000008459 UNION ALL
    SELECT 1850000000000090615, 'Mai Hữu Nhật', '0965203020', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 365 Đường Tú Xương, Tầng 9', 1, 1850000000000008460 UNION ALL
    SELECT 1850000000000090616, 'Đặng Thị Hà', '0354233724', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 346 Đường Xuân Thủy', 0, 1850000000000008460 UNION ALL
    SELECT 1850000000000090617, 'Vũ Phương Vy', '0975212157', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 148 Đường Lê Đức Thọ', 1, 1850000000000008461 UNION ALL
    SELECT 1850000000000090618, 'Trần Hoàng Lan', '0914352509', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 94 Đường Võ Nguyên Giáp, Tầng 7', 0, 1850000000000008461 UNION ALL
    SELECT 1850000000000090619, 'Dương Tuấn Huy', '0985221294', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 313 Đường Điện Biên Phủ', 1, 1850000000000008462 UNION ALL
    SELECT 1850000000000090620, 'Đặng Thị Nam', '0354471294', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 175 Đường Hàm Nghi', 0, 1850000000000008462 UNION ALL
    SELECT 1850000000000090621, 'Trịnh Minh Hiền', '0325230431', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 356 Đường Nguyễn Đăng Đạo', 1, 1850000000000008463 UNION ALL
    SELECT 1850000000000090622, 'Trần Hoàng Quân', '0914590079', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 345 Đường Lê Văn Việt', 0, 1850000000000008463 UNION ALL
    SELECT 1850000000000090623, 'Đặng Bảo Khoa', '0335239568', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 216 Đường Phạm Văn Thuận', 1, 1850000000000008464 UNION ALL
    SELECT 1850000000000090624, 'Đặng Thị Tuấn', '0354708864', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 152 Đường Hạ Long', 0, 1850000000000008464 UNION ALL
    SELECT 1850000000000090625, 'Phạm Khánh Lan', '0355248705', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 299 Phố Hàng Bài, Tầng 6', 1, 1850000000000008465 UNION ALL
    SELECT 1850000000000090626, 'Phạm Khánh Lan', '0355248705', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 366 Đường Đồng Khởi', 0, 1850000000000008465 UNION ALL
    SELECT 1850000000000090627, 'Đinh Hoàng Trung', '0365257842', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 27 Đường Nguyễn Đăng Đạo', 1, 1850000000000008466 UNION ALL
    SELECT 1850000000000090628, 'Đinh Hoàng Trung', '0365257842', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 75 Đường Nguyễn Ái Quốc, Tầng 4', 0, 1850000000000008466 UNION ALL
    SELECT 1850000000000090629, 'Phan Phương Hà', '0385266979', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 167 Đường Lê Văn Lương', 1, 1850000000000008467 UNION ALL
    SELECT 1850000000000090630, 'Phan Phương Hà', '0385266979', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 269 Đường Cầu Giấy', 0, 1850000000000008467 UNION ALL
    SELECT 1850000000000090631, 'Ngô Hữu Nam', '0395276116', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 371 Đường Hùng Vương', 1, 1850000000000008468 UNION ALL
    SELECT 1850000000000090632, 'Ngô Hữu Nam', '0395276116', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 100 Đường Trần Hưng Đạo', 0, 1850000000000008468 UNION ALL
    SELECT 1850000000000090633, 'Phan Minh Thủy', '0705285253', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 116 Đường Nguyễn Văn Linh', 1, 1850000000000008469 UNION ALL
    SELECT 1850000000000090634, 'Phan Minh Thủy', '0705285253', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 236 Đường Hoàng Văn Thụ', 0, 1850000000000008469 UNION ALL
    SELECT 1850000000000090635, 'Lý Hữu Toàn', '0775294390', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 239 Đường Nguyễn Đăng Đạo, Tầng 3', 1, 1850000000000008470 UNION ALL
    SELECT 1850000000000090636, 'Lý Hữu Toàn', '0775294390', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 292 Phố Hai Bà Trưng', 0, 1850000000000008470 UNION ALL
    SELECT 1850000000000090637, 'Nguyễn Ngọc Ly', '0795303527', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 96 Đường Hà Huy Tập', 1, 1850000000000008471 UNION ALL
    SELECT 1850000000000090638, 'Nguyễn Ngọc Ly', '0795303527', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 40 Đường Nguyễn Văn Cừ, Tầng 13', 0, 1850000000000008471 UNION ALL
    SELECT 1850000000000090639, 'Ngô Hoàng Hải', '0815312664', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 235 Đường Lê Văn Việt', 1, 1850000000000008472 UNION ALL
    SELECT 1850000000000090640, 'Ngô Hoàng Hải', '0815312664', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 229 Đường Xuân Thủy', 0, 1850000000000008472 UNION ALL
    SELECT 1850000000000090641, 'Tô Thanh An', '0825321801', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 56 Đường Võ Văn Tần', 1, 1850000000000008473 UNION ALL
    SELECT 1850000000000090642, 'Tô Thanh An', '0825321801', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 109 Phố Tràng Tiền', 0, 1850000000000008473 UNION ALL
    SELECT 1850000000000090643, 'Trịnh Hữu Minh', '0835330938', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 89 Đường Phạm Văn Đồng', 1, 1850000000000008474 UNION ALL
    SELECT 1850000000000090644, 'Trịnh Hữu Minh', '0835330938', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 283 Phố Tạ Quang Bửu', 0, 1850000000000008474 UNION ALL
    SELECT 1850000000000090645, 'Mai Thanh Ly', '0845340075', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 309 Phố Tạ Quang Bửu, Tầng 12', 1, 1850000000000008475 UNION ALL
    SELECT 1850000000000090646, 'Mai Thanh Ly', '0845340075', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 297 Đường Hạ Long', 0, 1850000000000008475 UNION ALL
    SELECT 1850000000000090647, 'Dương Minh Thành', '0855349212', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 84 Đường Nguyễn Văn Cừ', 1, 1850000000000008476 UNION ALL
    SELECT 1850000000000090648, 'Dương Minh Thành', '0855349212', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 90 Đường Lạch Tray, Tầng 10', 0, 1850000000000008476 UNION ALL
    SELECT 1850000000000090649, 'Bùi Khánh Dung', '0865358349', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 231 Đường Đại Cồ Việt', 1, 1850000000000008477 UNION ALL
    SELECT 1850000000000090650, 'Bùi Khánh Dung', '0865358349', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 339 Đường Nguyễn Thiện Thuật', 0, 1850000000000008477 UNION ALL
    SELECT 1850000000000090651, 'Đặng Bảo Nghĩa', '0885367486', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 43 Đường Nguyễn Văn Cừ', 1, 1850000000000008478 UNION ALL
    SELECT 1850000000000090652, 'Đặng Thị Hà', '0356371854', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 102 Đại lộ Hòa Bình', 0, 1850000000000008478 UNION ALL
    SELECT 1850000000000090653, 'Bùi Minh Lan', '0895376623', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 200 Đường Trần Thái Tông', 1, 1850000000000008479 UNION ALL
    SELECT 1850000000000090654, 'Trần Hoàng Lan', '0916490639', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 241 Phố Trần Hữu Dực', 0, 1850000000000008479 UNION ALL
    SELECT 1850000000000090655, 'Phạm Minh Nam', '0905385760', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 360 Đường Nguyễn Văn Linh, Tầng 9', 1, 1850000000000008480 UNION ALL
    SELECT 1850000000000090656, 'Đặng Thị Nam', '0356609424', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 280 Đường Nguyễn Huệ', 0, 1850000000000008480 UNION ALL
    SELECT 1850000000000090657, 'Trần Hồng Hoa', '0915394897', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 198 Đường Lê Lợi', 1, 1850000000000008481 UNION ALL
    SELECT 1850000000000090658, 'Trần Hoàng Quân', '0916728209', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 52 Phố Chùa Láng, Tầng 7', 0, 1850000000000008481 UNION ALL
    SELECT 1850000000000090659, 'Đặng Gia Dũng', '0935404034', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 228 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008482 UNION ALL
    SELECT 1850000000000090660, 'Đặng Thị Tuấn', '0356846994', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 367 Đường Phạm Hùng', 0, 1850000000000008482 UNION ALL
    SELECT 1850000000000090661, 'Hoàng Thu Thủy', '0945413171', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 96 Đường Phạm Văn Thuận', 1, 1850000000000008483 UNION ALL
    SELECT 1850000000000090662, 'Trần Hoàng Bình', '0916965779', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 15 Đường Hai Bà Trưng', 0, 1850000000000008483 UNION ALL
    SELECT 1850000000000090663, 'Phan Hoàng Anh', '0965422308', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 194 Đường Hồ Sen', 1, 1850000000000008484 UNION ALL
    SELECT 1850000000000090664, 'Đặng Thị Hà', '0357084564', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 183 Đường Lạch Tray', 0, 1850000000000008484 UNION ALL
    SELECT 1850000000000090665, 'Trần Thu Hương', '0975431445', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 280 Đường Nguyễn Văn Cừ, Tầng 6', 1, 1850000000000008485 UNION ALL
    SELECT 1850000000000090666, 'Trần Thu Hương', '0975431445', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 300 Đường Nguyễn Hữu Thọ', 0, 1850000000000008485 UNION ALL
    SELECT 1850000000000090667, 'Trần Minh Quân', '0985440582', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 40 Đường Phạm Văn Đồng', 1, 1850000000000008486 UNION ALL
    SELECT 1850000000000090668, 'Trần Minh Quân', '0985440582', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 200 Đường Lê Văn Lương, Tầng 4', 0, 1850000000000008486 UNION ALL
    SELECT 1850000000000090669, 'Nguyễn Bảo Oanh', '0325449719', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 326 Đường Phạm Văn Thuận', 1, 1850000000000008487 UNION ALL
    SELECT 1850000000000090670, 'Nguyễn Bảo Oanh', '0325449719', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 275 Đường 30 Tháng 4', 0, 1850000000000008487 UNION ALL
    SELECT 1850000000000090671, 'Ngô Đức Khoa', '0335458856', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 98 Đường Điện Biên Phủ', 1, 1850000000000008488 UNION ALL
    SELECT 1850000000000090672, 'Ngô Đức Khoa', '0335458856', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 31 Đường Nguyễn Huệ', 0, 1850000000000008488 UNION ALL
    SELECT 1850000000000090673, 'Trịnh Thanh My', '0355467993', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 259 Đường Hà Huy Tập', 1, 1850000000000008489 UNION ALL
    SELECT 1850000000000090674, 'Trịnh Thanh My', '0355467993', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 171 Đường Trần Hưng Đạo', 0, 1850000000000008489 UNION ALL
    SELECT 1850000000000090675, 'Nguyễn Quang Tuấn', '0365477130', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 260 Đường Phạm Văn Đồng, Tầng 3', 1, 1850000000000008490 UNION ALL
    SELECT 1850000000000090676, 'Nguyễn Quang Tuấn', '0365477130', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 68 Đường Nguyễn Huệ', 0, 1850000000000008490 UNION ALL
    SELECT 1850000000000090677, 'Dương Ngọc Hân', '0385486267', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 98 Đường Lê Văn Lương', 1, 1850000000000008491 UNION ALL
    SELECT 1850000000000090678, 'Dương Ngọc Hân', '0385486267', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 134 Đường Lê Văn Việt, Tầng 13', 0, 1850000000000008491 UNION ALL
    SELECT 1850000000000090679, 'Ngô Quang Hiếu', '0395495404', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 284 Đường Lê Thanh Nghị', 1, 1850000000000008492 UNION ALL
    SELECT 1850000000000090680, 'Ngô Quang Hiếu', '0395495404', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 289 Đường Trần Hưng Đạo', 0, 1850000000000008492 UNION ALL
    SELECT 1850000000000090681, 'Trần Khánh Nhung', '0705504541', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 342 Đường Lê Đức Thọ', 1, 1850000000000008493 UNION ALL
    SELECT 1850000000000090682, 'Trần Khánh Nhung', '0705504541', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 27 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008493 UNION ALL
    SELECT 1850000000000090683, 'Tô Bảo Thịnh', '0775513678', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 236 Đường Cộng Hòa', 1, 1850000000000008494 UNION ALL
    SELECT 1850000000000090684, 'Tô Bảo Thịnh', '0775513678', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 162 Đường Lê Duẩn', 0, 1850000000000008494 UNION ALL
    SELECT 1850000000000090685, 'Phạm Mỹ Bình', '0795522815', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 381 Đường Nguyễn Văn Cừ, Tầng 12', 1, 1850000000000008495 UNION ALL
    SELECT 1850000000000090686, 'Phạm Mỹ Bình', '0795522815', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 357 Đường Tú Xương', 0, 1850000000000008495 UNION ALL
    SELECT 1850000000000090687, 'Đinh Bảo Sơn', '0815531952', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 113 Đường Hồ Sen', 1, 1850000000000008496 UNION ALL
    SELECT 1850000000000090688, 'Đinh Bảo Sơn', '0815531952', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 204 Đường Lạch Tray, Tầng 10', 0, 1850000000000008496 UNION ALL
    SELECT 1850000000000090689, 'Vũ Phương An', '0825541089', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 295 Đường Võ Văn Tần', 1, 1850000000000008497 UNION ALL
    SELECT 1850000000000090690, 'Vũ Phương An', '0825541089', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 261 Đường Trần Hưng Đạo', 0, 1850000000000008497 UNION ALL
    SELECT 1850000000000090691, 'Bùi Bảo Nghĩa', '0835550226', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 91 Đường 3 Tháng 2', 1, 1850000000000008498 UNION ALL
    SELECT 1850000000000090692, 'Đặng Thị Nam', '0358747554', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 137 Đường Nguyễn Văn Cừ', 0, 1850000000000008498 UNION ALL
    SELECT 1850000000000090693, 'Võ Phương Tuyết', '0845559363', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 276 Đường Lê Văn Lương', 1, 1850000000000008499 UNION ALL
    SELECT 1850000000000090694, 'Trần Hoàng Quân', '0918866339', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 171 Phố Huỳnh Thúc Kháng', 0, 1850000000000008499 UNION ALL
    SELECT 1850000000000090695, 'Mai Gia Minh', '0855568500', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 331 Đường Phạm Văn Thuận, Tầng 9', 1, 1850000000000008500 UNION ALL
    SELECT 1850000000000090696, 'Đặng Thị Tuấn', '0358985124', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 33 Phố Hàng Bài', 0, 1850000000000008500 UNION ALL
    SELECT 1850000000000090697, 'Bùi Bảo Linh', '0865577637', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 109 Phố Hàng Bài', 1, 1850000000000008501 UNION ALL
    SELECT 1850000000000090698, 'Trần Hoàng Bình', '0919103909', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 212 Đường Hàm Nghi, Tầng 7', 0, 1850000000000008501 UNION ALL
    SELECT 1850000000000090699, 'Phạm Tuấn Hiếu', '0885586774', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 253 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008502 UNION ALL
    SELECT 1850000000000090700, 'Đặng Thị Hà', '0359222694', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 350 Đường Nguyễn An Ninh', 0, 1850000000000008502
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 8: Địa chỉ (1850000000000090701..1850000000000090800) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090701, 'Phan Khánh Tuyết', '0895595911', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 388 Đường Trần Hưng Đạo', 1, 1850000000000008503 UNION ALL
    SELECT 1850000000000090702, 'Trần Hoàng Lan', '0919341479', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 144 Đường Lạch Tray', 0, 1850000000000008503 UNION ALL
    SELECT 1850000000000090703, 'Đỗ Anh Huy', '0905605048', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 281 Đường Nguyễn Đăng Đạo', 1, 1850000000000008504 UNION ALL
    SELECT 1850000000000090704, 'Đặng Thị Nam', '0359460264', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 250 Đường Võ Văn Ngân', 0, 1850000000000008504 UNION ALL
    SELECT 1850000000000090705, 'Trần Thu Bình', '0915614185', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 68 Đường Nguyễn Trãi, Tầng 6', 1, 1850000000000008505 UNION ALL
    SELECT 1850000000000090706, 'Trần Thu Bình', '0915614185', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 353 Đường Võ Nguyên Giáp', 0, 1850000000000008505 UNION ALL
    SELECT 1850000000000090707, 'Lý Thanh Bảo', '0935623322', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 57 Đường Kha Vạn Cân', 1, 1850000000000008506 UNION ALL
    SELECT 1850000000000090708, 'Lý Thanh Bảo', '0935623322', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 181 Đường Phạm Hùng, Tầng 4', 0, 1850000000000008506 UNION ALL
    SELECT 1850000000000090709, 'Đinh Thu Thủy', '0945632459', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 242 Đại lộ Hòa Bình', 1, 1850000000000008507 UNION ALL
    SELECT 1850000000000090710, 'Đinh Thu Thủy', '0945632459', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 306 Đường Lạch Tray', 0, 1850000000000008507 UNION ALL
    SELECT 1850000000000090711, 'Hoàng Đức Nghĩa', '0965641596', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 60 Đường Phạm Văn Thuận', 1, 1850000000000008508 UNION ALL
    SELECT 1850000000000090712, 'Hoàng Đức Nghĩa', '0965641596', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 75 Đường Nguyễn Ái Quốc', 0, 1850000000000008508 UNION ALL
    SELECT 1850000000000090713, 'Trịnh Thị Linh', '0975650733', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 196 Đường Láng', 1, 1850000000000008509 UNION ALL
    SELECT 1850000000000090714, 'Trịnh Thị Linh', '0975650733', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 158 Phố Chùa Láng', 0, 1850000000000008509 UNION ALL
    SELECT 1850000000000090715, 'Phan Hoàng Huy', '0985659870', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 386 Đường 3 Tháng 2, Tầng 3', 1, 1850000000000008510 UNION ALL
    SELECT 1850000000000090716, 'Phan Hoàng Huy', '0985659870', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 361 Đường Khuất Duy Tiến', 0, 1850000000000008510 UNION ALL
    SELECT 1850000000000090717, 'Vũ Bảo Dung', '0325669007', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 222 Đường Nguyễn Trãi', 1, 1850000000000008511 UNION ALL
    SELECT 1850000000000090718, 'Vũ Bảo Dung', '0325669007', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 213 Đường 30 Tháng 4, Tầng 13', 0, 1850000000000008511 UNION ALL
    SELECT 1850000000000090719, 'Mai Quốc Bảo', '0335678144', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 233 Đường Phạm Văn Đồng', 1, 1850000000000008512 UNION ALL
    SELECT 1850000000000090720, 'Mai Quốc Bảo', '0335678144', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 321 Đường Lạch Tray', 0, 1850000000000008512 UNION ALL
    SELECT 1850000000000090721, 'Ngô Minh Yến', '0355687281', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 127 Đường Cộng Hòa', 1, 1850000000000008513 UNION ALL
    SELECT 1850000000000090722, 'Ngô Minh Yến', '0355687281', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 140 Đường Nguyễn Thiện Thuật', 0, 1850000000000008513 UNION ALL
    SELECT 1850000000000090723, 'Tô Tuấn Dũng', '0365696418', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 282 Đường Trần Phú', 1, 1850000000000008514 UNION ALL
    SELECT 1850000000000090724, 'Tô Tuấn Dũng', '0365696418', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 193 Đường Nguyễn An Ninh', 0, 1850000000000008514 UNION ALL
    SELECT 1850000000000090725, 'Dương Thanh Oanh', '0385705555', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 368 Đường Lê Duẩn, Tầng 12', 1, 1850000000000008515 UNION ALL
    SELECT 1850000000000090726, 'Dương Thanh Oanh', '0385705555', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 336 Đường Lạch Tray', 0, 1850000000000008515 UNION ALL
    SELECT 1850000000000090727, 'Dương Bảo Thịnh', '0395714692', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 118 Đường Hà Huy Tập', 1, 1850000000000008516 UNION ALL
    SELECT 1850000000000090728, 'Dương Bảo Thịnh', '0395714692', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 227 Đường Nguyễn An Ninh, Tầng 10', 0, 1850000000000008516 UNION ALL
    SELECT 1850000000000090729, 'Ngô Gia My', '0705723829', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 233 Đường Xuân Thủy', 1, 1850000000000008517 UNION ALL
    SELECT 1850000000000090730, 'Ngô Gia My', '0705723829', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 317 Đường Nguyễn An Ninh', 0, 1850000000000008517 UNION ALL
    SELECT 1850000000000090731, 'Hoàng Tuấn Hải', '0775732966', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 96 Đường Yersin', 1, 1850000000000008518 UNION ALL
    SELECT 1850000000000090732, 'Đặng Thị Tuấn', '0351123254', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 386 Đường Hạ Long', 0, 1850000000000008518 UNION ALL
    SELECT 1850000000000090733, 'Phạm Bảo Ngọc', '0795742103', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 271 Đường Cộng Hòa', 1, 1850000000000008519 UNION ALL
    SELECT 1850000000000090734, 'Trần Hoàng Bình', '0911242039', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 291 Đường Mậu Thân', 0, 1850000000000008519 UNION ALL
    SELECT 1850000000000090735, 'Đặng Anh Thắng', '0815751240', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 378 Đường Cộng Hòa, Tầng 9', 1, 1850000000000008520 UNION ALL
    SELECT 1850000000000090736, 'Đặng Thị Hà', '0351360824', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 15 Đường Nguyễn Huệ', 0, 1850000000000008520 UNION ALL
    SELECT 1850000000000090737, 'Mai Thu Lan', '0825760377', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 62 Đường Võ Văn Ngân', 1, 1850000000000008521 UNION ALL
    SELECT 1850000000000090738, 'Trần Hoàng Lan', '0911479609', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 256 Đường Hàm Nghi, Tầng 7', 0, 1850000000000008521 UNION ALL
    SELECT 1850000000000090739, 'Trịnh Văn Khang', '0835769514', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 348 Phố Tràng Tiền', 1, 1850000000000008522 UNION ALL
    SELECT 1850000000000090740, 'Đặng Thị Nam', '0351598394', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 357 Đường Trần Hưng Đạo', 0, 1850000000000008522 UNION ALL
    SELECT 1850000000000090741, 'Lê Ngọc My', '0845778651', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 58 Phố Tạ Quang Bửu', 1, 1850000000000008523 UNION ALL
    SELECT 1850000000000090742, 'Trần Hoàng Quân', '0911717179', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 72 Đường Nguyễn Văn Cừ', 0, 1850000000000008523 UNION ALL
    SELECT 1850000000000090743, 'Huỳnh Quang Nghĩa', '0855787788', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 216 Đường Cầu Giấy', 1, 1850000000000008524 UNION ALL
    SELECT 1850000000000090744, 'Đặng Thị Tuấn', '0351835964', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 185 Đường Nguyễn Văn Linh', 0, 1850000000000008524 UNION ALL
    SELECT 1850000000000090745, 'Bùi Thu Tâm', '0865796925', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 54 Đường Cộng Hòa, Tầng 6', 1, 1850000000000008525 UNION ALL
    SELECT 1850000000000090746, 'Bùi Thu Tâm', '0865796925', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 342 Đường Khuất Duy Tiến', 0, 1850000000000008525 UNION ALL
    SELECT 1850000000000090747, 'Tô Bảo Anh', '0885806062', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 115 Đường Hùng Vương', 1, 1850000000000008526 UNION ALL
    SELECT 1850000000000090748, 'Tô Bảo Anh', '0885806062', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 141 Đường Nguyễn Huệ, Tầng 4', 0, 1850000000000008526 UNION ALL
    SELECT 1850000000000090749, 'Hoàng Minh Oanh', '0895815199', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 354 Đường Quang Trung', 1, 1850000000000008527 UNION ALL
    SELECT 1850000000000090750, 'Hoàng Minh Oanh', '0895815199', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 243 Đường Võ Nguyên Giáp', 0, 1850000000000008527 UNION ALL
    SELECT 1850000000000090751, 'Huỳnh Anh Phúc', '0905824336', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 137 Phố Trần Hữu Dực', 1, 1850000000000008528 UNION ALL
    SELECT 1850000000000090752, 'Huỳnh Anh Phúc', '0905824336', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 181 Đường Đại Cồ Việt', 0, 1850000000000008528 UNION ALL
    SELECT 1850000000000090753, 'Lê Khánh Vy', '0915833473', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 231 Đường Nguyễn Trãi', 1, 1850000000000008529 UNION ALL
    SELECT 1850000000000090754, 'Lê Khánh Vy', '0915833473', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 168 Đường Lạch Tray', 0, 1850000000000008529 UNION ALL
    SELECT 1850000000000090755, 'Nguyễn Hoàng Tuấn', '0935842610', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 333 Đường Hùng Vương, Tầng 3', 1, 1850000000000008530 UNION ALL
    SELECT 1850000000000090756, 'Nguyễn Hoàng Tuấn', '0935842610', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 346 Đường Võ Nguyên Giáp', 0, 1850000000000008530 UNION ALL
    SELECT 1850000000000090757, 'Võ Khánh Bình', '0945851747', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 128 Đường Phạm Văn Thuận', 1, 1850000000000008531 UNION ALL
    SELECT 1850000000000090758, 'Võ Khánh Bình', '0945851747', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 240 Đường Cầu Giấy, Tầng 13', 0, 1850000000000008531 UNION ALL
    SELECT 1850000000000090759, 'Dương Đức Kiên', '0965860884', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 244 Đường Hà Huy Tập', 1, 1850000000000008532 UNION ALL
    SELECT 1850000000000090760, 'Dương Đức Kiên', '0965860884', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 264 Đường Lê Đức Thọ', 0, 1850000000000008532 UNION ALL
    SELECT 1850000000000090761, 'Phan Mỹ Ngân', '0975870021', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 67 Đường Yersin', 1, 1850000000000008533 UNION ALL
    SELECT 1850000000000090762, 'Phan Mỹ Ngân', '0975870021', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 27 Phố Bạch Mai', 0, 1850000000000008533 UNION ALL
    SELECT 1850000000000090763, 'Lê Gia Kiên', '0985879158', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 315 Đường Yersin', 1, 1850000000000008534 UNION ALL
    SELECT 1850000000000090764, 'Lê Gia Kiên', '0985879158', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 288 Phố Tạ Quang Bửu', 0, 1850000000000008534 UNION ALL
    SELECT 1850000000000090765, 'Huỳnh Mỹ Ngân', '0325888295', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 343 Đường Hà Huy Tập, Tầng 12', 1, 1850000000000008535 UNION ALL
    SELECT 1850000000000090766, 'Huỳnh Mỹ Ngân', '0325888295', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 361 Đường Hàm Nghi', 0, 1850000000000008535 UNION ALL
    SELECT 1850000000000090767, 'Dương Quốc Tùng', '0335897432', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 167 Đường Trần Hưng Đạo', 1, 1850000000000008536 UNION ALL
    SELECT 1850000000000090768, 'Dương Quốc Tùng', '0335897432', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 171 Đường Võ Nguyên Giáp, Tầng 10', 0, 1850000000000008536 UNION ALL
    SELECT 1850000000000090769, 'Ngô Thu Nhi', '0355906569', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 323 Đường Điện Biên Phủ', 1, 1850000000000008537 UNION ALL
    SELECT 1850000000000090770, 'Ngô Thu Nhi', '0355906569', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 291 Phố Duy Tân', 0, 1850000000000008537 UNION ALL
    SELECT 1850000000000090771, 'Hoàng Tuấn Lâm', '0365915706', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 175 Đường 3 Tháng 2', 1, 1850000000000008538 UNION ALL
    SELECT 1850000000000090772, 'Đặng Thị Hà', '0353498954', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 26 Đường Trần Thái Tông', 0, 1850000000000008538 UNION ALL
    SELECT 1850000000000090773, 'Trịnh Mỹ Linh', '0385924843', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 197 Đường Nguyễn Chí Thanh', 1, 1850000000000008539 UNION ALL
    SELECT 1850000000000090774, 'Trần Hoàng Lan', '0913617739', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 336 Đường Nguyễn Thiện Thuật', 0, 1850000000000008539 UNION ALL
    SELECT 1850000000000090775, 'Trịnh Đức Toàn', '0395933980', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 91 Phố Huỳnh Thúc Kháng, Tầng 9', 1, 1850000000000008540 UNION ALL
    SELECT 1850000000000090776, 'Đặng Thị Nam', '0353736524', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 355 Đường Võ Nguyên Giáp', 0, 1850000000000008540 UNION ALL
    SELECT 1850000000000090777, 'Huỳnh Ngọc Thảo', '0705943117', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 160 Đường Quang Trung', 1, 1850000000000008541 UNION ALL
    SELECT 1850000000000090778, 'Trần Hoàng Quân', '0913855309', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 98 Đường Xô Viết Nghệ Tĩnh, Tầng 7', 0, 1850000000000008541 UNION ALL
    SELECT 1850000000000090779, 'Ngô Bảo Sơn', '0775952254', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 233 Đường Nguyễn Hữu Thọ', 1, 1850000000000008542 UNION ALL
    SELECT 1850000000000090780, 'Đặng Thị Tuấn', '0353974094', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 263 Phố Hai Bà Trưng', 0, 1850000000000008542 UNION ALL
    SELECT 1850000000000090781, 'Huỳnh Gia Lan', '0795961391', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 27 Đại lộ Hòa Bình', 1, 1850000000000008543 UNION ALL
    SELECT 1850000000000090782, 'Trần Hoàng Bình', '0914092879', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 72 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008543 UNION ALL
    SELECT 1850000000000090783, 'Phan Văn Tùng', '0815970528', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 228 Đường Điện Biên Phủ', 1, 1850000000000008544 UNION ALL
    SELECT 1850000000000090784, 'Đặng Thị Hà', '0354211664', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 304 Đường Nguyễn Thiện Thuật', 0, 1850000000000008544 UNION ALL
    SELECT 1850000000000090785, 'Phạm Khánh Yến', '0825979665', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 333 Đường Quang Trung, Tầng 6', 1, 1850000000000008545 UNION ALL
    SELECT 1850000000000090786, 'Phạm Khánh Yến', '0825979665', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 62 Đường Kha Vạn Cân', 0, 1850000000000008545 UNION ALL
    SELECT 1850000000000090787, 'Võ Hoàng Vinh', '0835988802', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 261 Đường Phạm Văn Thuận', 1, 1850000000000008546 UNION ALL
    SELECT 1850000000000090788, 'Võ Hoàng Vinh', '0835988802', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 274 Đường Nguyễn Chí Thanh, Tầng 4', 0, 1850000000000008546 UNION ALL
    SELECT 1850000000000090789, 'Phan Khánh Ngọc', '0845997939', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 382 Đại lộ Hòa Bình', 1, 1850000000000008547 UNION ALL
    SELECT 1850000000000090790, 'Phan Khánh Ngọc', '0845997939', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 348 Đường Hàm Nghi', 0, 1850000000000008547 UNION ALL
    SELECT 1850000000000090791, 'Dương Minh Cường', '0856007076', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 27 Phố Huỳnh Thúc Kháng', 1, 1850000000000008548 UNION ALL
    SELECT 1850000000000090792, 'Dương Minh Cường', '0856007076', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 123 Đường Hạ Long', 0, 1850000000000008548 UNION ALL
    SELECT 1850000000000090793, 'Tô Thùy Hân', '0866016213', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 310 Đường 30 Tháng 4', 1, 1850000000000008549 UNION ALL
    SELECT 1850000000000090794, 'Tô Thùy Hân', '0866016213', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 242 Phố Bạch Mai', 0, 1850000000000008549 UNION ALL
    SELECT 1850000000000090795, 'Võ Hoàng Khánh', '0886025350', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 19 Đường Nam Kỳ Khởi Nghĩa, Tầng 3', 1, 1850000000000008550 UNION ALL
    SELECT 1850000000000090796, 'Võ Hoàng Khánh', '0886025350', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 17 Đường Lạch Tray', 0, 1850000000000008550 UNION ALL
    SELECT 1850000000000090797, 'Hồ Ngọc Hương', '0896034487', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 164 Phố Hai Bà Trưng', 1, 1850000000000008551 UNION ALL
    SELECT 1850000000000090798, 'Hồ Ngọc Hương', '0896034487', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 263 Đường Lê Văn Việt, Tầng 13', 0, 1850000000000008551 UNION ALL
    SELECT 1850000000000090799, 'Lê Anh Khánh', '0906043624', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 310 Đường Quang Trung', 1, 1850000000000008552 UNION ALL
    SELECT 1850000000000090800, 'Lê Anh Khánh', '0906043624', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 340 Đường Nguyễn Văn Linh', 0, 1850000000000008552
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 9: Địa chỉ (1850000000000090801..1850000000000090900) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090801, 'Phan Bảo Hiền', '0916052761', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 24 Đường Quang Trung', 1, 1850000000000008553 UNION ALL
    SELECT 1850000000000090802, 'Phan Bảo Hiền', '0916052761', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 178 Đường 30 Tháng 4', 0, 1850000000000008553 UNION ALL
    SELECT 1850000000000090803, 'Võ Gia Dũng', '0936061898', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 333 Đường Nguyễn Đăng Đạo', 1, 1850000000000008554 UNION ALL
    SELECT 1850000000000090804, 'Võ Gia Dũng', '0936061898', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 286 Đường 30 Tháng 4', 0, 1850000000000008554 UNION ALL
    SELECT 1850000000000090805, 'Phạm Bảo Dung', '0946071035', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 121 Đường Hùng Vương, Tầng 12', 1, 1850000000000008555 UNION ALL
    SELECT 1850000000000090806, 'Phạm Bảo Dung', '0946071035', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 100 Đường Nguyễn Ái Quốc', 0, 1850000000000008555 UNION ALL
    SELECT 1850000000000090807, 'Nguyễn Gia Trung', '0966080172', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 269 Đường Phạm Văn Thuận', 1, 1850000000000008556 UNION ALL
    SELECT 1850000000000090808, 'Nguyễn Gia Trung', '0966080172', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 116 Phố Hàng Bài, Tầng 10', 0, 1850000000000008556 UNION ALL
    SELECT 1850000000000090809, 'Hồ Thu Thủy', '0976089309', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 285 Đường Phạm Văn Đồng', 1, 1850000000000008557 UNION ALL
    SELECT 1850000000000090810, 'Hồ Thu Thủy', '0976089309', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 338 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008557 UNION ALL
    SELECT 1850000000000090811, 'Đinh Tuấn Bảo', '0986098446', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 151 Đường Trần Hưng Đạo', 1, 1850000000000008558 UNION ALL
    SELECT 1850000000000090812, 'Đặng Thị Nam', '0355874654', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 47 Đường Trần Thái Tông', 0, 1850000000000008558 UNION ALL
    SELECT 1850000000000090813, 'Đinh Minh Ly', '0326107583', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 319 Đường Nguyễn Huệ', 1, 1850000000000008559 UNION ALL
    SELECT 1850000000000090814, 'Trần Hoàng Quân', '0915993439', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 221 Đường Võ Nguyên Giáp', 0, 1850000000000008559 UNION ALL
    SELECT 1850000000000090815, 'Trần Tuấn Nhật', '0336116720', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 45 Đường Hùng Vương, Tầng 9', 1, 1850000000000008560 UNION ALL
    SELECT 1850000000000090816, 'Đặng Thị Tuấn', '0356112224', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 13 Đường Đại Cồ Việt', 0, 1850000000000008560 UNION ALL
    SELECT 1850000000000090817, 'Vũ Khánh Phương', '0356125857', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 192 Đường Láng', 1, 1850000000000008561 UNION ALL
    SELECT 1850000000000090818, 'Trần Hoàng Bình', '0916231009', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 205 Đường Nguyễn Ái Quốc, Tầng 7', 0, 1850000000000008561 UNION ALL
    SELECT 1850000000000090819, 'Trần Thanh Đạt', '0366134994', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 282 Đường Nguyễn Hữu Thọ', 1, 1850000000000008562 UNION ALL
    SELECT 1850000000000090820, 'Đặng Thị Hà', '0356349794', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 45 Phố Tạ Quang Bửu', 0, 1850000000000008562 UNION ALL
    SELECT 1850000000000090821, 'Bùi Bảo Bình', '0386144131', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 163 Đường Nguyễn Trãi', 1, 1850000000000008563 UNION ALL
    SELECT 1850000000000090822, 'Trần Hoàng Lan', '0916468579', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 161 Phố Lý Thường Kiệt', 0, 1850000000000008563 UNION ALL
    SELECT 1850000000000090823, 'Lê Đức Toàn', '0396153268', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 241 Đường Cầu Giấy', 1, 1850000000000008564 UNION ALL
    SELECT 1850000000000090824, 'Đặng Thị Nam', '0356587364', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 308 Đường Võ Văn Ngân', 0, 1850000000000008564 UNION ALL
    SELECT 1850000000000090825, 'Phan Phương Hoa', '0706162405', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 87 Đường Quang Trung, Tầng 6', 1, 1850000000000008565 UNION ALL
    SELECT 1850000000000090826, 'Phan Phương Hoa', '0706162405', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 370 Đường Đồng Khởi', 0, 1850000000000008565 UNION ALL
    SELECT 1850000000000090827, 'Ngô Minh Huy', '0776171542', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 277 Đường Đồng Khởi', 1, 1850000000000008566 UNION ALL
    SELECT 1850000000000090828, 'Ngô Minh Huy', '0776171542', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 134 Đường Võ Nguyên Giáp, Tầng 4', 0, 1850000000000008566 UNION ALL
    SELECT 1850000000000090829, 'Vũ Hồng Thu', '0796180679', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 309 Đường Cộng Hòa', 1, 1850000000000008567 UNION ALL
    SELECT 1850000000000090830, 'Vũ Hồng Thu', '0796180679', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 310 Đường Cầu Giấy', 0, 1850000000000008567 UNION ALL
    SELECT 1850000000000090831, 'Lý Gia Nam', '0816189816', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 208 Đường Hà Huy Tập', 1, 1850000000000008568 UNION ALL
    SELECT 1850000000000090832, 'Lý Gia Nam', '0816189816', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 203 Phố Hàng Bài', 0, 1850000000000008568 UNION ALL
    SELECT 1850000000000090833, 'Bùi Ngọc Uyên', '0826198953', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 190 Đường Nguyễn Đăng Đạo', 1, 1850000000000008569 UNION ALL
    SELECT 1850000000000090834, 'Bùi Ngọc Uyên', '0826198953', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 228 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008569 UNION ALL
    SELECT 1850000000000090835, 'Phan Thanh Quân', '0836208090', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 355 Đường Đà Nẵng, Tầng 3', 1, 1850000000000008570 UNION ALL
    SELECT 1850000000000090836, 'Phan Thanh Quân', '0836208090', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 107 Đường Phạm Hùng', 0, 1850000000000008570 UNION ALL
    SELECT 1850000000000090837, 'Dương Thanh My', '0846217227', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 134 Đường Yersin', 1, 1850000000000008571 UNION ALL
    SELECT 1850000000000090838, 'Dương Thanh My', '0846217227', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 284 Đường Hàm Nghi, Tầng 13', 0, 1850000000000008571 UNION ALL
    SELECT 1850000000000090839, 'Tô Gia Huy', '0856226364', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 43 Đường Nguyễn Văn Cừ', 1, 1850000000000008572 UNION ALL
    SELECT 1850000000000090840, 'Tô Gia Huy', '0856226364', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 47 Đường Trần Hưng Đạo', 0, 1850000000000008572 UNION ALL
    SELECT 1850000000000090841, 'Phan Thùy Vân', '0866235501', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 78 Đường Phạm Văn Thuận', 1, 1850000000000008573 UNION ALL
    SELECT 1850000000000090842, 'Phan Thùy Vân', '0866235501', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 57 Phố Bạch Mai', 0, 1850000000000008573 UNION ALL
    SELECT 1850000000000090843, 'Dương Thanh Việt', '0886244638', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 291 Đường Nguyễn Hữu Thọ', 1, 1850000000000008574 UNION ALL
    SELECT 1850000000000090844, 'Dương Thanh Việt', '0886244638', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 235 Đường Nguyễn Thiện Thuật', 0, 1850000000000008574 UNION ALL
    SELECT 1850000000000090845, 'Trịnh Gia Hương', '0896253775', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 77 Đường Hà Huy Tập, Tầng 12', 1, 1850000000000008575 UNION ALL
    SELECT 1850000000000090846, 'Trịnh Gia Hương', '0896253775', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 108 Đường Võ Nguyên Giáp', 0, 1850000000000008575 UNION ALL
    SELECT 1850000000000090847, 'Phan Minh Khang', '0906262912', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 256 Đường Phạm Văn Thuận', 1, 1850000000000008576 UNION ALL
    SELECT 1850000000000090848, 'Phan Minh Khang', '0906262912', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 147 Đường Hạ Long, Tầng 10', 0, 1850000000000008576 UNION ALL
    SELECT 1850000000000090849, 'Phạm Thanh Ngọc', '0916272049', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 44 Đường Võ Văn Tần', 1, 1850000000000008577 UNION ALL
    SELECT 1850000000000090850, 'Phạm Thanh Ngọc', '0916272049', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 56 Đường Hàm Nghi', 0, 1850000000000008577 UNION ALL
    SELECT 1850000000000090851, 'Trần Tuấn Phong', '0936281186', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 60 Đường Nam Kỳ Khởi Nghĩa', 1, 1850000000000008578 UNION ALL
    SELECT 1850000000000090852, 'Đặng Thị Tuấn', '0358250354', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 141 Đường Khuất Duy Tiến', 0, 1850000000000008578 UNION ALL
    SELECT 1850000000000090853, 'Nguyễn Minh Vân', '0946290323', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 310 Đường Nguyễn Trãi', 1, 1850000000000008579 UNION ALL
    SELECT 1850000000000090854, 'Trần Hoàng Bình', '0918369139', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 357 Đường Hạ Long', 0, 1850000000000008579 UNION ALL
    SELECT 1850000000000090855, 'Trần Bảo Lâm', '0966299460', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 366 Đường Trần Hưng Đạo, Tầng 9', 1, 1850000000000008580 UNION ALL
    SELECT 1850000000000090856, 'Đặng Thị Hà', '0358487924', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 54 Đường Bạch Đằng', 0, 1850000000000008580 UNION ALL
    SELECT 1850000000000090857, 'Lý Gia Oanh', '0976308597', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 227 Đường Nguyễn Trãi', 1, 1850000000000008581 UNION ALL
    SELECT 1850000000000090858, 'Trần Hoàng Lan', '0918606709', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 236 Đường Đồng Khởi, Tầng 7', 0, 1850000000000008581 UNION ALL
    SELECT 1850000000000090859, 'Ngô Thanh Minh', '0986317734', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 29 Đường Nguyễn Văn Cừ', 1, 1850000000000008582 UNION ALL
    SELECT 1850000000000090860, 'Đặng Thị Nam', '0358725494', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 343 Đường Nguyễn Huệ', 0, 1850000000000008582 UNION ALL
    SELECT 1850000000000090861, 'Trịnh Bảo Lan', '0326326871', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 70 Xa lộ Hà Nội', 1, 1850000000000008583 UNION ALL
    SELECT 1850000000000090862, 'Trịnh Bảo Lan', '0326326871', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 215 Phố Huỳnh Thúc Kháng', 0, 1850000000000008583 UNION ALL
    SELECT 1850000000000090863, 'Lê Gia Anh', '0938852198', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 229 Đường Võ Văn Tần', 0, 1850000000000008583 UNION ALL
    SELECT 1850000000000090864, 'Đinh Đức Việt', '0336336008', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 314 Đường Võ Văn Tần', 1, 1850000000000008584 UNION ALL
    SELECT 1850000000000090865, 'Đinh Đức Việt', '0336336008', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 22 Đường Nguyễn Hữu Thọ', 0, 1850000000000008584 UNION ALL
    SELECT 1850000000000090866, 'Đỗ Thu Linh', '0838978902', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 270 Đường Nguyễn Chí Thanh', 0, 1850000000000008584 UNION ALL
    SELECT 1850000000000090867, 'Ngô Mỹ Mai', '0356345145', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 129 Đường Lê Duẩn', 1, 1850000000000008585 UNION ALL
    SELECT 1850000000000090868, 'Ngô Mỹ Mai', '0356345145', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 147 Đường Nguyễn Văn Cừ', 0, 1850000000000008585 UNION ALL
    SELECT 1850000000000090869, 'Hoàng Ngọc Tuấn', '0989105606', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 215 Đường Nguyễn Ái Quốc', 0, 1850000000000008585 UNION ALL
    SELECT 1850000000000090870, 'Hồ Bảo Bảo', '0366354282', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 194 Đường Yersin', 1, 1850000000000008586 UNION ALL
    SELECT 1850000000000090871, 'Hồ Bảo Bảo', '0366354282', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 292 Đường Kha Vạn Cân', 0, 1850000000000008586 UNION ALL
    SELECT 1850000000000090872, 'Nguyễn Minh Khang', '0909232310', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 333 Đường Pasteur', 0, 1850000000000008586 UNION ALL
    SELECT 1850000000000090873, 'Phan Thị Thảo', '0386363419', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 387 Phố Tạ Quang Bửu', 1, 1850000000000008587 UNION ALL
    SELECT 1850000000000090874, 'Phan Thị Thảo', '0386363419', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 37 Đường Trường Sơn', 0, 1850000000000008587 UNION ALL
    SELECT 1850000000000090875, 'Đặng Thị Thảo', '0359359014', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 49 Đường Lê Đức Thọ', 0, 1850000000000008587 UNION ALL
    SELECT 1850000000000090876, 'Đặng Tuấn Nam', '0396372556', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 303 Đường Láng', 1, 1850000000000008588 UNION ALL
    SELECT 1850000000000090877, 'Đặng Tuấn Nam', '0396372556', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 208 Phố Tràng Tiền', 0, 1850000000000008588 UNION ALL
    SELECT 1850000000000090878, 'Lê Gia Hà', '0939485718', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 223 Đường 30 Tháng 4', 0, 1850000000000008588 UNION ALL
    SELECT 1850000000000090879, 'Tô Thanh Vy', '0706381693', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 44 Đường Hùng Vương', 1, 1850000000000008589 UNION ALL
    SELECT 1850000000000090880, 'Tô Thanh Vy', '0706381693', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 354 Đường Nguyễn Văn Cừ', 0, 1850000000000008589 UNION ALL
    SELECT 1850000000000090881, 'Đỗ Thu Phúc', '0839612422', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 375 Đường Lê Văn Lương', 0, 1850000000000008589 UNION ALL
    SELECT 1850000000000090882, 'Huỳnh Thanh Dũng', '0776390830', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 184 Phố Hàng Bài', 1, 1850000000000008590 UNION ALL
    SELECT 1850000000000090883, 'Huỳnh Thanh Dũng', '0776390830', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 166 Đại lộ Lê Nin', 0, 1850000000000008590 UNION ALL
    SELECT 1850000000000090884, 'Hoàng Ngọc Châu', '0989739126', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 198 Đường Phạm Văn Thuận', 0, 1850000000000008590 UNION ALL
    SELECT 1850000000000090885, 'Đặng Thanh Giang', '0796399967', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 12 Đường Phạm Hùng', 1, 1850000000000008591 UNION ALL
    SELECT 1850000000000090886, 'Đặng Thanh Giang', '0796399967', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 357 Đường Cộng Hòa', 0, 1850000000000008591 UNION ALL
    SELECT 1850000000000090887, 'Nguyễn Minh Nam', '0909865830', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 17 Đường Lê Lợi', 0, 1850000000000008591 UNION ALL
    SELECT 1850000000000090888, 'Phạm Thanh Vinh', '0816409104', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 56 Đường Láng', 1, 1850000000000008592 UNION ALL
    SELECT 1850000000000090889, 'Phạm Thanh Vinh', '0816409104', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 101 Đường Hàm Nghi', 0, 1850000000000008592 UNION ALL
    SELECT 1850000000000090890, 'Đặng Thị Anh', '0359992534', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 247 Đường Điện Biên Phủ', 0, 1850000000000008592 UNION ALL
    SELECT 1850000000000090891, 'Nguyễn Ngọc Phương', '0826418241', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 374 Đường Nguyễn Thiện Thuật', 1, 1850000000000008593 UNION ALL
    SELECT 1850000000000090892, 'Nguyễn Ngọc Phương', '0826418241', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 34 Đường Đồng Khởi', 0, 1850000000000008593 UNION ALL
    SELECT 1850000000000090893, 'Lê Gia Linh', '0930119238', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 319 Đường Trần Hưng Đạo', 0, 1850000000000008593 UNION ALL
    SELECT 1850000000000090894, 'Hoàng Minh Dũng', '0836427378', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 135 Đường Nguyễn Văn Linh', 1, 1850000000000008594 UNION ALL
    SELECT 1850000000000090895, 'Hoàng Minh Dũng', '0836427378', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 189 Đường Đà Nẵng', 0, 1850000000000008594 UNION ALL
    SELECT 1850000000000090896, 'Đỗ Thu Tuấn', '0830245942', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 188 Đường Nguyễn Văn Cừ', 0, 1850000000000008594 UNION ALL
    SELECT 1850000000000090897, 'Phan Thị Hân', '0846436515', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 351 Đường Phạm Văn Đồng', 1, 1850000000000008595 UNION ALL
    SELECT 1850000000000090898, 'Phan Thị Hân', '0846436515', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 312 Đường Tú Xương', 0, 1850000000000008595 UNION ALL
    SELECT 1850000000000090899, 'Hoàng Ngọc Khang', '0980372646', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 329 Đường Bạch Đằng', 0, 1850000000000008595 UNION ALL
    SELECT 1850000000000090900, 'Lê Anh Long', '0856445652', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 33 Phố Hàng Bài', 1, 1850000000000008596
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 10: Địa chỉ (1850000000000090901..1850000000000091000) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000090901, 'Lê Anh Long', '0856445652', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 38 Phố Duy Tân', 0, 1850000000000008596 UNION ALL
    SELECT 1850000000000090902, 'Nguyễn Minh Thảo', '0900499350', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 143 Xa lộ Hà Nội', 0, 1850000000000008596 UNION ALL
    SELECT 1850000000000090903, 'Đỗ Thùy Trang', '0866454789', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 265 Đường Điện Biên Phủ', 1, 1850000000000008597 UNION ALL
    SELECT 1850000000000090904, 'Đỗ Thùy Trang', '0866454789', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 300 Đường Yersin', 0, 1850000000000008597 UNION ALL
    SELECT 1850000000000090905, 'Đặng Thị Hà', '0350626054', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 266 Đường Nguyễn Văn Linh', 0, 1850000000000008597 UNION ALL
    SELECT 1850000000000090906, 'Trịnh Quang Thành', '0886463926', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 373 Đường Võ Văn Tần', 1, 1850000000000008598 UNION ALL
    SELECT 1850000000000090907, 'Trịnh Quang Thành', '0886463926', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 51 Đường 3 Tháng 2', 0, 1850000000000008598 UNION ALL
    SELECT 1850000000000090908, 'Lê Gia Phúc', '0930752758', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 388 Đường Pasteur', 0, 1850000000000008598 UNION ALL
    SELECT 1850000000000090909, 'Hồ Thu Diệp', '0896473063', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 256 Đường Nguyễn An Ninh', 1, 1850000000000008599 UNION ALL
    SELECT 1850000000000090910, 'Hồ Thu Diệp', '0896473063', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 273 Đường Ngô Quyền', 0, 1850000000000008599 UNION ALL
    SELECT 1850000000000090911, 'Đỗ Thu Châu', '0830879462', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 292 Đường Hồ Sen', 0, 1850000000000008599 UNION ALL
    SELECT 1850000000000090912, 'Bùi Gia Thịnh', '0906482200', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 301 Đường Lê Lợi', 1, 1850000000000008600 UNION ALL
    SELECT 1850000000000090913, 'Bùi Gia Thịnh', '0906482200', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 52 Phố Chùa Láng', 0, 1850000000000008600 UNION ALL
    SELECT 1850000000000090914, 'Hoàng Ngọc Nam', '0981006166', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 378 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008600 UNION ALL
    SELECT 1850000000000090915, 'Trịnh Bảo Thảo', '0916491337', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 175 Đường Trần Hưng Đạo', 1, 1850000000000008601 UNION ALL
    SELECT 1850000000000090916, 'Trịnh Bảo Thảo', '0916491337', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 184 Đường Hà Huy Tập', 0, 1850000000000008601 UNION ALL
    SELECT 1850000000000090917, 'Nguyễn Minh Anh', '0901132870', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 150 Đường Xuân Thủy', 0, 1850000000000008601 UNION ALL
    SELECT 1850000000000090918, 'Đỗ Tuấn Khang', '0936500474', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 276 Đường Nguyễn Ái Quốc', 1, 1850000000000008602 UNION ALL
    SELECT 1850000000000090919, 'Đỗ Tuấn Khang', '0936500474', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 352 Đường Lê Lợi', 0, 1850000000000008602 UNION ALL
    SELECT 1850000000000090920, 'Đặng Thị Linh', '0351259574', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 38 Đường Nguyễn Trãi', 0, 1850000000000008602 UNION ALL
    SELECT 1850000000000090921, 'Đỗ Khánh Ngân', '0946509611', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 142 Đường Lê Văn Lương', 1, 1850000000000008603 UNION ALL
    SELECT 1850000000000090922, 'Đỗ Khánh Ngân', '0946509611', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 217 Đường Lê Thanh Nghị', 0, 1850000000000008603 UNION ALL
    SELECT 1850000000000090923, 'Lê Gia Tuấn', '0931386278', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 98 Đường Nguyễn An Ninh', 0, 1850000000000008603 UNION ALL
    SELECT 1850000000000090924, 'Vũ Hoàng Thắng', '0966518748', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 314 Đường Võ Văn Tần', 1, 1850000000000008604 UNION ALL
    SELECT 1850000000000090925, 'Vũ Hoàng Thắng', '0966518748', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 252 Đường Nguyễn Thiện Thuật', 0, 1850000000000008604 UNION ALL
    SELECT 1850000000000090926, 'Đỗ Thu Khang', '0831512982', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 259 Đường Ngô Quyền', 0, 1850000000000008604 UNION ALL
    SELECT 1850000000000090927, 'Ngô Khánh Vân', '0976527885', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 67 Xa lộ Hà Nội', 1, 1850000000000008605 UNION ALL
    SELECT 1850000000000090928, 'Ngô Khánh Vân', '0976527885', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 33 Phố Trần Hữu Dực', 0, 1850000000000008605 UNION ALL
    SELECT 1850000000000090929, 'Hoàng Ngọc Thảo', '0981639686', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 71 Đường Nguyễn Trãi', 0, 1850000000000008605 UNION ALL
    SELECT 1850000000000090930, 'Dương Bảo Việt', '0986537022', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 244 Đường Võ Văn Ngân', 1, 1850000000000008606 UNION ALL
    SELECT 1850000000000090931, 'Dương Bảo Việt', '0986537022', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 240 Đường Trần Hưng Đạo', 0, 1850000000000008606 UNION ALL
    SELECT 1850000000000090932, 'Nguyễn Minh Hà', '0901766390', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 263 Phố Hai Bà Trưng', 0, 1850000000000008606 UNION ALL
    SELECT 1850000000000090933, 'Hồ Bảo Bình', '0326546159', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 371 Đường Lê Văn Lương', 1, 1850000000000008607 UNION ALL
    SELECT 1850000000000090934, 'Hồ Bảo Bình', '0326546159', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 127 Đường Nguyễn Huệ', 0, 1850000000000008607 UNION ALL
    SELECT 1850000000000090935, 'Đặng Thị Phúc', '0351893094', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 115 Đường Lê Văn Lương', 0, 1850000000000008607 UNION ALL
    SELECT 1850000000000090936, 'Ngô Văn Việt', '0336555296', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 250 Đường Võ Văn Ngân', 1, 1850000000000008608 UNION ALL
    SELECT 1850000000000090937, 'Ngô Văn Việt', '0336555296', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 254 Đường Trần Phú', 0, 1850000000000008608 UNION ALL
    SELECT 1850000000000090938, 'Lê Gia Châu', '0932019798', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 257 Đường Nguyễn Đăng Đạo', 0, 1850000000000008608 UNION ALL
    SELECT 1850000000000090939, 'Hồ Khánh Nhi', '0356564433', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 40 Đường Trường Sơn', 1, 1850000000000008609 UNION ALL
    SELECT 1850000000000090940, 'Hồ Khánh Nhi', '0356564433', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 45 Đường Nguyễn Văn Linh', 0, 1850000000000008609 UNION ALL
    SELECT 1850000000000090941, 'Đỗ Thu Nam', '0832146502', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 357 Đường Võ Nguyên Giáp', 0, 1850000000000008609 UNION ALL
    SELECT 1850000000000090942, 'Trần Hữu Tuấn', '0366573570', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 230 Đường Quang Trung', 1, 1850000000000008610 UNION ALL
    SELECT 1850000000000090943, 'Trần Hữu Tuấn', '0366573570', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 234 Đường 3 Tháng 2', 0, 1850000000000008610 UNION ALL
    SELECT 1850000000000090944, 'Hoàng Ngọc Anh', '0982273206', 'Bình Dương', 'TP. Thủ Dầu Một', 'Phường Phú Hòa', 'Số 115 Đại lộ Bình Dương', 0, 1850000000000008610 UNION ALL
    SELECT 1850000000000090945, 'Mai Bảo Hân', '0386582707', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 380 Đường Khuất Duy Tiến', 1, 1850000000000008611 UNION ALL
    SELECT 1850000000000090946, 'Mai Bảo Hân', '0386582707', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 334 Đường Nguyễn Văn Linh', 0, 1850000000000008611 UNION ALL
    SELECT 1850000000000090947, 'Nguyễn Minh Linh', '0902399910', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 391 Đường Nguyễn Đăng Đạo', 0, 1850000000000008611 UNION ALL
    SELECT 1850000000000090948, 'Vũ Minh Thịnh', '0396591844', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 167 Đường Ngô Quyền', 1, 1850000000000008612 UNION ALL
    SELECT 1850000000000090949, 'Vũ Minh Thịnh', '0396591844', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 147 Đường Nguyễn Văn Cừ', 0, 1850000000000008612 UNION ALL
    SELECT 1850000000000090950, 'Đặng Thị Tuấn', '0352526614', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 125 Phố Hai Bà Trưng', 0, 1850000000000008612 UNION ALL
    SELECT 1850000000000090951, 'Hồ Gia Nhung', '0706600981', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 322 Đường Cộng Hòa', 1, 1850000000000008613 UNION ALL
    SELECT 1850000000000090952, 'Hồ Gia Nhung', '0706600981', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 342 Đường Lê Thanh Nghị', 0, 1850000000000008613 UNION ALL
    SELECT 1850000000000090953, 'Lê Gia Khang', '0932653318', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 286 Đường Ngô Quyền', 0, 1850000000000008613 UNION ALL
    SELECT 1850000000000090954, 'Đinh Anh Hiếu', '0776610118', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 14 Đường Nguyễn Thiện Thuật', 1, 1850000000000008614 UNION ALL
    SELECT 1850000000000090955, 'Đinh Anh Hiếu', '0776610118', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 100 Đường Nguyễn Hữu Thọ', 0, 1850000000000008614 UNION ALL
    SELECT 1850000000000090956, 'Đỗ Thu Thảo', '0832780022', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 187 Đường Đà Nẵng', 0, 1850000000000008614 UNION ALL
    SELECT 1850000000000090957, 'Hồ Thu Tuyết', '0796619255', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 220 Đại lộ Hòa Bình', 1, 1850000000000008615 UNION ALL
    SELECT 1850000000000090958, 'Hồ Thu Tuyết', '0796619255', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 309 Đường Đà Nẵng', 0, 1850000000000008615 UNION ALL
    SELECT 1850000000000090959, 'Hoàng Ngọc Hà', '0982906726', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 341 Đường Đại Cồ Việt', 0, 1850000000000008615 UNION ALL
    SELECT 1850000000000090960, 'Mai Quốc Tài', '0816628392', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 24 Đường Võ Văn Ngân', 1, 1850000000000008616 UNION ALL
    SELECT 1850000000000090961, 'Mai Quốc Tài', '0816628392', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 24 Đường Đồng Khởi', 0, 1850000000000008616 UNION ALL
    SELECT 1850000000000090962, 'Nguyễn Minh Phúc', '0903033430', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 120 Đường Nguyễn Hữu Cảnh', 0, 1850000000000008616 UNION ALL
    SELECT 1850000000000090963, 'Võ Thu Tuyết', '0826637529', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 238 Đường Lạch Tray', 1, 1850000000000008617 UNION ALL
    SELECT 1850000000000090964, 'Võ Thu Tuyết', '0826637529', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 151 Đường Mậu Thân', 0, 1850000000000008617 UNION ALL
    SELECT 1850000000000090965, 'Đặng Thị Châu', '0353160134', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 195 Đường Hùng Vương', 0, 1850000000000008617 UNION ALL
    SELECT 1850000000000090966, 'Tô Quang Nam', '0836646666', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 88 Đường Bạch Đằng', 1, 1850000000000008618 UNION ALL
    SELECT 1850000000000090967, 'Tô Quang Nam', '0836646666', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 329 Đường Hàm Nghi', 0, 1850000000000008618 UNION ALL
    SELECT 1850000000000090968, 'Lê Gia Nam', '0933286838', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 343 Đường Võ Nguyên Giáp', 0, 1850000000000008618 UNION ALL
    SELECT 1850000000000090969, 'Mai Thị Vân', '0846655803', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 255 Đường Trần Thái Tông', 1, 1850000000000008619 UNION ALL
    SELECT 1850000000000090970, 'Mai Thị Vân', '0846655803', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 211 Phố Lý Thường Kiệt', 0, 1850000000000008619 UNION ALL
    SELECT 1850000000000090971, 'Đỗ Thu Anh', '0833413542', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 189 Đường Võ Văn Ngân', 0, 1850000000000008619 UNION ALL
    SELECT 1850000000000090972, 'Võ Thanh Đạt', '0856664940', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 340 Đường Nguyễn An Ninh', 1, 1850000000000008620 UNION ALL
    SELECT 1850000000000090973, 'Võ Thanh Đạt', '0856664940', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 357 Phố Chùa Láng', 0, 1850000000000008620 UNION ALL
    SELECT 1850000000000090974, 'Hoàng Ngọc Linh', '0983540246', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 386 Đường Cộng Hòa', 0, 1850000000000008620 UNION ALL
    SELECT 1850000000000090975, 'Đinh Thị Hạnh', '0866674077', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 126 Đường Ngô Quyền', 1, 1850000000000008621 UNION ALL
    SELECT 1850000000000090976, 'Đinh Thị Hạnh', '0866674077', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 236 Đường Nguyễn Trãi', 0, 1850000000000008621 UNION ALL
    SELECT 1850000000000090977, 'Nguyễn Minh Tuấn', '0903666950', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 249 Đường Nguyễn Văn Linh', 0, 1850000000000008621 UNION ALL
    SELECT 1850000000000090978, 'Hồ Quốc Nam', '0886683214', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 387 Đường Trần Hưng Đạo', 1, 1850000000000008622 UNION ALL
    SELECT 1850000000000090979, 'Hồ Quốc Nam', '0886683214', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 17 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008622 UNION ALL
    SELECT 1850000000000090980, 'Đặng Thị Khang', '0353793654', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 272 Đường Điện Biên Phủ', 0, 1850000000000008622 UNION ALL
    SELECT 1850000000000090981, 'Mai Thùy Hà', '0896692351', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 111 Đường Phạm Hùng', 1, 1850000000000008623 UNION ALL
    SELECT 1850000000000090982, 'Mai Thùy Hà', '0896692351', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 118 Đường Đồng Khởi', 0, 1850000000000008623 UNION ALL
    SELECT 1850000000000090983, 'Lê Gia Thảo', '0933920358', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 54 Đường Điện Biên Phủ', 0, 1850000000000008623 UNION ALL
    SELECT 1850000000000090984, 'Bùi Quốc Quân', '0906701488', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 182 Đường Bạch Đằng', 1, 1850000000000008624 UNION ALL
    SELECT 1850000000000090985, 'Bùi Quốc Quân', '0906701488', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 242 Đường Hồ Sen', 0, 1850000000000008624 UNION ALL
    SELECT 1850000000000090986, 'Đỗ Thu Hà', '0834047062', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 334 Đường Võ Nguyên Giáp', 0, 1850000000000008624 UNION ALL
    SELECT 1850000000000090987, 'Trần Thị Trinh', '0916710625', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 348 Đại lộ Hòa Bình', 1, 1850000000000008625 UNION ALL
    SELECT 1850000000000090988, 'Trần Thị Trinh', '0916710625', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 95 Đường Nguyễn Ái Quốc', 0, 1850000000000008625 UNION ALL
    SELECT 1850000000000090989, 'Hoàng Ngọc Phúc', '0984173766', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 36 Đường Lê Đức Thọ', 0, 1850000000000008625 UNION ALL
    SELECT 1850000000000090990, 'Phạm Quang Anh', '0936719762', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 289 Đường 30 Tháng 4', 1, 1850000000000008626 UNION ALL
    SELECT 1850000000000090991, 'Phạm Quang Anh', '0936719762', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 297 Đường Trần Phú', 0, 1850000000000008626 UNION ALL
    SELECT 1850000000000090992, 'Nguyễn Minh Châu', '0904300470', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 262 Đường Nguyễn Huệ', 0, 1850000000000008626 UNION ALL
    SELECT 1850000000000090993, 'Trần Ngọc Linh', '0946728899', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 336 Đường Lê Văn Lương', 1, 1850000000000008627 UNION ALL
    SELECT 1850000000000090994, 'Trần Ngọc Linh', '0946728899', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 47 Đường Điện Biên Phủ', 0, 1850000000000008627 UNION ALL
    SELECT 1850000000000090995, 'Đặng Thị Nam', '0354427174', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 59 Đường Võ Nguyên Giáp', 0, 1850000000000008627 UNION ALL
    SELECT 1850000000000090996, 'Trần Thanh Hiếu', '0966738036', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 270 Đường Võ Văn Ngân', 1, 1850000000000008628 UNION ALL
    SELECT 1850000000000090997, 'Trần Thanh Hiếu', '0966738036', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 184 Đường Nguyễn Ái Quốc', 0, 1850000000000008628 UNION ALL
    SELECT 1850000000000090998, 'Lê Gia Anh', '0934553878', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 186 Đường Trần Phú', 0, 1850000000000008628 UNION ALL
    SELECT 1850000000000090999, 'Tô Khánh Vy', '0976747173', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 389 Đường Khuất Duy Tiến', 1, 1850000000000008629 UNION ALL
    SELECT 1850000000000091000, 'Tô Khánh Vy', '0976747173', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 51 Đường Lê Hồng Phong', 0, 1850000000000008629
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

-- Đợt 11: Địa chỉ (1850000000000091001..1850000000000091100) (100 bản ghi)
INSERT INTO addresses (id, full_name, phone, province, district, ward, specific_address, is_default, user_id)
WITH planned (id, full_name, phone, province, district, ward, specific_address, is_default, user_id) AS (
    SELECT 1850000000000091001, 'Đỗ Thu Linh', '0834680582', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 356 Đường Võ Văn Ngân', 0, 1850000000000008629 UNION ALL
    SELECT 1850000000000091002, 'Tô Tuấn Lâm', '0986756310', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 177 Đại lộ Lê Nin', 1, 1850000000000008630 UNION ALL
    SELECT 1850000000000091003, 'Tô Tuấn Lâm', '0986756310', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 131 Đường Nguyễn Hữu Thọ', 0, 1850000000000008630 UNION ALL
    SELECT 1850000000000091004, 'Hoàng Ngọc Tuấn', '0984807286', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 103 Phố Hai Bà Trưng', 0, 1850000000000008630 UNION ALL
    SELECT 1850000000000091005, 'Hoàng Mỹ Tuyết', '0326765447', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 228 Đường Hà Huy Tập', 1, 1850000000000008631 UNION ALL
    SELECT 1850000000000091006, 'Hoàng Mỹ Tuyết', '0326765447', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 310 Đường Lê Thanh Nghị', 0, 1850000000000008631 UNION ALL
    SELECT 1850000000000091007, 'Nguyễn Minh Khang', '0904933990', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 324 Đường Lê Lợi', 0, 1850000000000008631 UNION ALL
    SELECT 1850000000000091008, 'Dương Gia Thịnh', '0336774584', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 106 Đường Trần Hưng Đạo', 1, 1850000000000008632 UNION ALL
    SELECT 1850000000000091009, 'Dương Gia Thịnh', '0336774584', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 151 Đại lộ Lê Nin', 0, 1850000000000008632 UNION ALL
    SELECT 1850000000000091010, 'Đặng Thị Thảo', '0355060694', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 68 Đường Lê Văn Lương', 0, 1850000000000008632 UNION ALL
    SELECT 1850000000000091011, 'Phan Gia Tâm', '0356783721', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 203 Đường Lý Thái Tổ', 1, 1850000000000008633 UNION ALL
    SELECT 1850000000000091012, 'Phan Gia Tâm', '0356783721', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 327 Phố Lý Thường Kiệt', 0, 1850000000000008633 UNION ALL
    SELECT 1850000000000091013, 'Lê Gia Hà', '0935187398', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 316 Đường Láng', 0, 1850000000000008633 UNION ALL
    SELECT 1850000000000091014, 'Phan Thanh Hiếu', '0366792858', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 88 Đường Cộng Hòa', 1, 1850000000000008634 UNION ALL
    SELECT 1850000000000091015, 'Phan Thanh Hiếu', '0366792858', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 45 Đường Nguyễn An Ninh', 0, 1850000000000008634 UNION ALL
    SELECT 1850000000000091016, 'Đỗ Thu Phúc', '0835314102', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 126 Đường Pasteur', 0, 1850000000000008634 UNION ALL
    SELECT 1850000000000091017, 'Đặng Gia Hiền', '0386801995', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 285 Phố Hai Bà Trưng', 1, 1850000000000008635 UNION ALL
    SELECT 1850000000000091018, 'Đặng Gia Hiền', '0386801995', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 180 Đường Nguyễn Hữu Cảnh', 0, 1850000000000008635 UNION ALL
    SELECT 1850000000000091019, 'Hoàng Ngọc Châu', '0985440806', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 347 Đường Hùng Vương', 0, 1850000000000008635 UNION ALL
    SELECT 1850000000000091020, 'Lý Thanh Sơn', '0396811132', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 333 Đường Lê Lợi', 1, 1850000000000008636 UNION ALL
    SELECT 1850000000000091021, 'Lý Thanh Sơn', '0396811132', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 19 Đường Nguyễn Trãi', 0, 1850000000000008636 UNION ALL
    SELECT 1850000000000091022, 'Nguyễn Minh Nam', '0905567510', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 379 Phố Tạ Quang Bửu', 0, 1850000000000008636 UNION ALL
    SELECT 1850000000000091023, 'Đỗ Thị Bình', '0706820269', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 237 Đường Lê Văn Lương', 1, 1850000000000008637 UNION ALL
    SELECT 1850000000000091024, 'Đỗ Thị Bình', '0706820269', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 174 Đường Lê Thanh Nghị', 0, 1850000000000008637 UNION ALL
    SELECT 1850000000000091025, 'Đặng Thị Anh', '0355694214', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 315 Đường Lý Thái Tổ', 0, 1850000000000008637 UNION ALL
    SELECT 1850000000000091026, 'Trịnh Thanh Bảo', '0776829406', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 40 Phố Hàng Bài', 1, 1850000000000008638 UNION ALL
    SELECT 1850000000000091027, 'Trịnh Thanh Bảo', '0776829406', 'Khánh Hòa', 'TP. Nha Trang', 'Phường Lộc Thọ', 'Số 81 Đường Trần Phú', 0, 1850000000000008638 UNION ALL
    SELECT 1850000000000091028, 'Lê Gia Linh', '0935820918', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 70 Đường Hùng Vương', 0, 1850000000000008638 UNION ALL
    SELECT 1850000000000091029, 'Huỳnh Khánh Châu', '0796838543', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', 'Số 221 Đường Nguyễn Huệ', 1, 1850000000000008639 UNION ALL
    SELECT 1850000000000091030, 'Huỳnh Khánh Châu', '0796838543', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 251 Đường Đà Nẵng', 0, 1850000000000008639 UNION ALL
    SELECT 1850000000000091031, 'Đỗ Thu Tuấn', '0835947622', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 223 Đường Hoàng Văn Thụ', 0, 1850000000000008639 UNION ALL
    SELECT 1850000000000091032, 'Trần Quốc Vinh', '0816847680', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 327 Đường Trần Hưng Đạo', 1, 1850000000000008640 UNION ALL
    SELECT 1850000000000091033, 'Trần Quốc Vinh', '0816847680', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 285 Đường Hạ Long', 0, 1850000000000008640 UNION ALL
    SELECT 1850000000000091034, 'Hoàng Ngọc Khang', '0986074326', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 324 Đường Trường Sơn', 0, 1850000000000008640 UNION ALL
    SELECT 1850000000000091035, 'Tô Bảo Lan', '0826856817', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 129 Đường Lê Văn Lương', 1, 1850000000000008641 UNION ALL
    SELECT 1850000000000091036, 'Tô Bảo Lan', '0826856817', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 105 Đại lộ Lê Nin', 0, 1850000000000008641 UNION ALL
    SELECT 1850000000000091037, 'Nguyễn Minh Thảo', '0906201030', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 230 Đường Võ Văn Tần', 0, 1850000000000008641 UNION ALL
    SELECT 1850000000000091038, 'Trần Bảo Sơn', '0836865954', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 360 Đại lộ Lê Nin', 1, 1850000000000008642 UNION ALL
    SELECT 1850000000000091039, 'Trần Bảo Sơn', '0836865954', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 285 Đường Cộng Hòa', 0, 1850000000000008642 UNION ALL
    SELECT 1850000000000091040, 'Đặng Thị Hà', '0356327734', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 234 Đường Nguyễn An Ninh', 0, 1850000000000008642 UNION ALL
    SELECT 1850000000000091041, 'Lê Thùy Trang', '0846875091', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 53 Đường Pasteur', 1, 1850000000000008643 UNION ALL
    SELECT 1850000000000091042, 'Lê Thùy Trang', '0846875091', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Thạch Thang', 'Số 182 Đường Nguyễn Văn Linh', 0, 1850000000000008643 UNION ALL
    SELECT 1850000000000091043, 'Lê Gia Phúc', '0936454438', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 117 Đường Ngô Quyền', 0, 1850000000000008643 UNION ALL
    SELECT 1850000000000091044, 'Ngô Gia Dũng', '0856884228', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 208 Đường Nguyễn Huệ', 1, 1850000000000008644 UNION ALL
    SELECT 1850000000000091045, 'Ngô Gia Dũng', '0856884228', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 352 Đường Lê Lợi', 0, 1850000000000008644 UNION ALL
    SELECT 1850000000000091046, 'Đỗ Thu Châu', '0836581142', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 303 Xa lộ Hà Nội', 0, 1850000000000008644 UNION ALL
    SELECT 1850000000000091047, 'Mai Hồng Linh', '0866893365', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 343 Đường Lê Lợi', 1, 1850000000000008645 UNION ALL
    SELECT 1850000000000091048, 'Mai Hồng Linh', '0866893365', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 131 Phố Lý Thường Kiệt', 0, 1850000000000008645 UNION ALL
    SELECT 1850000000000091049, 'Hoàng Ngọc Nam', '0986707846', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 45 Đường Hoàng Văn Thụ', 0, 1850000000000008645 UNION ALL
    SELECT 1850000000000091050, 'Đinh Thanh Bảo', '0886902502', 'TP. Hồ Chí Minh', 'Quận 7', 'Phường Tân Phong', 'Số 220 Đường Nguyễn Văn Linh', 1, 1850000000000008646 UNION ALL
    SELECT 1850000000000091051, 'Đinh Thanh Bảo', '0886902502', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 248 Đường 3 Tháng 2', 0, 1850000000000008646 UNION ALL
    SELECT 1850000000000091052, 'Nguyễn Minh Anh', '0906834550', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 285 Đường Trần Quốc Nghiễn', 0, 1850000000000008646 UNION ALL
    SELECT 1850000000000091053, 'Nguyễn Bảo Hiền', '0896911639', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 74 Đường Nguyễn An Ninh', 1, 1850000000000008647 UNION ALL
    SELECT 1850000000000091054, 'Nguyễn Bảo Hiền', '0896911639', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 91 Đường Trường Sơn', 0, 1850000000000008647 UNION ALL
    SELECT 1850000000000091055, 'Đặng Thị Linh', '0356961254', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 59 Đường Phạm Văn Thuận', 0, 1850000000000008647 UNION ALL
    SELECT 1850000000000091056, 'Huỳnh Tuấn Thắng', '0906920776', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 239 Đường Lê Đức Thọ', 1, 1850000000000008648 UNION ALL
    SELECT 1850000000000091057, 'Huỳnh Tuấn Thắng', '0906920776', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 215 Đường Phạm Văn Đồng', 0, 1850000000000008648 UNION ALL
    SELECT 1850000000000091058, 'Lê Gia Tuấn', '0937087958', 'Hải Phòng', 'Quận Ngô Quyền', 'Phường Máy Tơ', 'Số 189 Đường Lạch Tray', 0, 1850000000000008648 UNION ALL
    SELECT 1850000000000091059, 'Hồ Thị Hà', '0916929913', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 305 Đường Nguyễn Đăng Đạo', 1, 1850000000000008649 UNION ALL
    SELECT 1850000000000091060, 'Hồ Thị Hà', '0916929913', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 370 Phố Huỳnh Thúc Kháng', 0, 1850000000000008649 UNION ALL
    SELECT 1850000000000091061, 'Đỗ Thu Khang', '0837214662', 'Hà Nội', 'Quận Nam Từ Liêm', 'Phường Mỹ Đình 1', 'Số 321 Đường Lê Đức Thọ', 0, 1850000000000008649 UNION ALL
    SELECT 1850000000000091062, 'Lê Quang Khánh', '0936939050', 'Bắc Ninh', 'TP. Bắc Ninh', 'Phường Suối Hoa', 'Số 126 Đường Trần Hưng Đạo', 1, 1850000000000008650 UNION ALL
    SELECT 1850000000000091063, 'Lê Quang Khánh', '0936939050', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 143 Đường Tô Hiệu', 0, 1850000000000008650 UNION ALL
    SELECT 1850000000000091064, 'Hoàng Ngọc Thảo', '0987341366', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 135 Đường Trần Hưng Đạo', 0, 1850000000000008650 UNION ALL
    SELECT 1850000000000091065, 'Trịnh Ngọc Yến', '0946948187', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 233 Đường Đồng Khởi', 1, 1850000000000008651 UNION ALL
    SELECT 1850000000000091066, 'Trịnh Ngọc Yến', '0946948187', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 241 Đường Điện Biên Phủ', 0, 1850000000000008651 UNION ALL
    SELECT 1850000000000091067, 'Nguyễn Minh Hà', '0907468070', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 29 Đường Võ Văn Ngân', 0, 1850000000000008651 UNION ALL
    SELECT 1850000000000091068, 'Phạm Gia Sơn', '0966957324', 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 'Phường Linh Trung', 'Số 76 Đường Võ Văn Ngân', 1, 1850000000000008652 UNION ALL
    SELECT 1850000000000091069, 'Phạm Gia Sơn', '0966957324', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 145 Phố Tràng Tiền', 0, 1850000000000008652 UNION ALL
    SELECT 1850000000000091070, 'Đặng Thị Phúc', '0357594774', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 199 Đường Trần Quốc Nghiễn', 0, 1850000000000008652 UNION ALL
    SELECT 1850000000000091071, 'Trần Mỹ Trinh', '0976966461', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 182 Đường Hạ Long', 1, 1850000000000008653 UNION ALL
    SELECT 1850000000000091072, 'Trần Mỹ Trinh', '0976966461', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 203 Đường Mậu Thân', 0, 1850000000000008653 UNION ALL
    SELECT 1850000000000091073, 'Lê Gia Châu', '0937721478', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 218 Đường Cộng Hòa', 0, 1850000000000008653 UNION ALL
    SELECT 1850000000000091074, 'Phạm Quang Long', '0986975598', 'Đà Nẵng', 'Quận Thanh Khê', 'Phường Chính Gián', 'Số 48 Đường Điện Biên Phủ', 1, 1850000000000008654 UNION ALL
    SELECT 1850000000000091075, 'Phạm Quang Long', '0986975598', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 118 Phố Tràng Tiền', 0, 1850000000000008654 UNION ALL
    SELECT 1850000000000091076, 'Đỗ Thu Nam', '0837848182', 'Thừa Thiên Huế', 'TP. Huế', 'Phường Vĩnh Ninh', 'Số 23 Đường Nguyễn Huệ', 0, 1850000000000008654 UNION ALL
    SELECT 1850000000000091077, 'Trần Hồng Hân', '0326984735', 'Nghệ An', 'TP. Vinh', 'Phường Trường Thi', 'Số 178 Đường Quang Trung', 1, 1850000000000008655 UNION ALL
    SELECT 1850000000000091078, 'Trần Hồng Hân', '0326984735', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 302 Đường Tú Xương', 0, 1850000000000008655 UNION ALL
    SELECT 1850000000000091079, 'Hoàng Ngọc Anh', '0987974886', 'Hải Phòng', 'Quận Lê Chân', 'Phường Kênh Dương', 'Số 292 Đường Tô Hiệu', 0, 1850000000000008655 UNION ALL
    SELECT 1850000000000091080, 'Phạm Văn Dũng', '0336993872', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 75 Đường 30 Tháng 4', 1, 1850000000000008656 UNION ALL
    SELECT 1850000000000091081, 'Phạm Văn Dũng', '0336993872', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 98 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008656 UNION ALL
    SELECT 1850000000000091082, 'Nguyễn Minh Linh', '0908101590', 'TP. Hồ Chí Minh', 'Quận Tân Bình', 'Phường 2', 'Số 334 Đường Cộng Hòa', 0, 1850000000000008656 UNION ALL
    SELECT 1850000000000091083, 'Trịnh Hồng Ngọc', '0357003009', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 156 Đường Ngô Quyền', 1, 1850000000000008657 UNION ALL
    SELECT 1850000000000091084, 'Trịnh Hồng Ngọc', '0357003009', 'Hà Nội', 'Quận Thanh Xuân', 'Phường Nhân Chính', 'Số 270 Đường Nguyễn Trãi', 0, 1850000000000008657 UNION ALL
    SELECT 1850000000000091085, 'Đặng Thị Tuấn', '0358228294', 'Đồng Nai', 'TP. Biên Hòa', 'Phường Tân Phong', 'Số 203 Đường Nguyễn Ái Quốc', 0, 1850000000000008657 UNION ALL
    SELECT 1850000000000091086, 'Lê Hoàng Long', '0367012146', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 319 Đường Võ Văn Tần', 1, 1850000000000008658 UNION ALL
    SELECT 1850000000000091087, 'Lê Hoàng Long', '0367012146', 'TP. Hồ Chí Minh', 'Quận Bình Thạnh', 'Phường 22', 'Số 390 Đường Xô Viết Nghệ Tĩnh', 0, 1850000000000008658 UNION ALL
    SELECT 1850000000000091088, 'Lê Gia Khang', '0938354998', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 87 Đại lộ Hòa Bình', 0, 1850000000000008658 UNION ALL
    SELECT 1850000000000091089, 'Phạm Ngọc Ngân', '0387021283', 'Hà Nội', 'Quận Đống Đa', 'Phường Láng Thượng', 'Số 153 Đường Nguyễn Chí Thanh', 1, 1850000000000008659 UNION ALL
    SELECT 1850000000000091090, 'Phạm Ngọc Ngân', '0387021283', 'Hà Nội', 'Quận Hai Bà Trưng', 'Phường Bách Khoa', 'Số 212 Đường Lê Thanh Nghị', 0, 1850000000000008659 UNION ALL
    SELECT 1850000000000091091, 'Đỗ Thu Thảo', '0838481702', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 177 Đường Phạm Văn Đồng', 0, 1850000000000008659 UNION ALL
    SELECT 1850000000000091092, 'Vũ Thanh Cường', '0397030420', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 219 Phố Hàng Bài', 1, 1850000000000008660 UNION ALL
    SELECT 1850000000000091093, 'Vũ Thanh Cường', '0397030420', 'TP. Hồ Chí Minh', 'Quận 3', 'Phường Võ Thị Sáu', 'Số 264 Đường Nam Kỳ Khởi Nghĩa', 0, 1850000000000008660 UNION ALL
    SELECT 1850000000000091094, 'Hoàng Ngọc Hà', '0988608406', 'Bình Dương', 'TP. Dĩ An', 'Phường Đông Hòa', 'Số 357 Đường Nguyễn An Ninh', 0, 1850000000000008660 UNION ALL
    SELECT 1850000000000091095, 'Phạm Hồng Hương', '0707039557', 'Quảng Ninh', 'TP. Hạ Long', 'Phường Hồng Hải', 'Số 82 Đường Nguyễn Văn Cừ', 1, 1850000000000008661 UNION ALL
    SELECT 1850000000000091096, 'Phạm Hồng Hương', '0707039557', 'Hà Nội', 'Quận Hoàn Kiếm', 'Phường Hàng Bài', 'Số 145 Phố Lý Thường Kiệt', 0, 1850000000000008661 UNION ALL
    SELECT 1850000000000091097, 'Nguyễn Minh Phúc', '0908735110', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng Hậu', 'Số 46 Đường Xuân Thủy', 0, 1850000000000008661 UNION ALL
    SELECT 1850000000000091098, 'Đinh Anh Khang', '0777048694', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 347 Đường Võ Nguyên Giáp', 1, 1850000000000008662 UNION ALL
    SELECT 1850000000000091099, 'Đinh Anh Khang', '0777048694', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Xuân Khánh', 'Số 226 Đường 3 Tháng 2', 0, 1850000000000008662 UNION ALL
    SELECT 1850000000000091100, 'Đặng Thị Châu', '0358861814', 'Đà Nẵng', 'Quận Sơn Trà', 'Phường An Hải Bắc', 'Số 341 Đường Phạm Văn Đồng', 0, 1850000000000008662
)
SELECT p.id, p.full_name, p.phone, p.province, p.district, p.ward, p.specific_address, p.is_default, p.user_id
FROM planned AS p
WHERE NOT EXISTS (
    SELECT 1 FROM addresses AS a
    WHERE a.id = p.id
      AND a.user_id = p.user_id
      AND a.is_default = p.is_default
);

COMMIT;

-- Kiểm tra tổng số địa chỉ và số địa chỉ có người nhận khác tên chủ tài khoản (kỳ vọng 1.100 dòng).
SELECT COUNT(*) AS total_addresses,
       SUM(CASE WHEN BINARY a.full_name <> BINARY u.full_name THEN 1 ELSE 0 END) AS different_recipient_count
FROM addresses AS a
JOIN users AS u ON u.id = a.user_id
WHERE a.id BETWEEN 1850000000000090001 AND 1850000000000091100;

-- Kiểm tra phân bổ số khách hàng theo số lượng địa chỉ đã lưu (1, 2, 3 địa chỉ).
SELECT addr_count, COUNT(*) AS customer_count
FROM (
    SELECT user_id, COUNT(*) AS addr_count
    FROM addresses
    WHERE id BETWEEN 1850000000000090001 AND 1850000000000091100
    GROUP BY user_id
) AS t
GROUP BY addr_count
ORDER BY addr_count;

-- Kiểm tra bất biến mỗi sổ địa chỉ chỉ có đúng 1 địa chỉ mặc định (kỳ vọng 0 dòng).
SELECT user_id, SUM(is_default) AS default_count
FROM addresses
WHERE id BETWEEN 1850000000000090001 AND 1850000000000091100
GROUP BY user_id
HAVING SUM(is_default) <> 1;

-- Kiểm tra định dạng số điện thoại nhận hàng (kỳ vọng 0 dòng).
SELECT id, user_id, full_name, phone
FROM addresses
WHERE id BETWEEN 1850000000000090001 AND 1850000000000091100
  AND phone NOT REGEXP '^0[0-9]{9}$';
