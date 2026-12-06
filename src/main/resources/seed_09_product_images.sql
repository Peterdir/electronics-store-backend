-- Nhóm 09. Thư viện ảnh sản phẩm và biến thể (MySQL 8+, schema demo do Hibernate tạo).
-- Phụ thuộc: seed_07_products.sql (180 sản phẩm), seed_08_product_variants.sql (540 SKU).
-- Tổng 1.080 bản ghi (dải ID 1850000000000050001..1850000000000051080):
--   - 540 ảnh cấp sản phẩm (product_variant_id IS NULL): 3 ảnh thật duy nhất cho mỗi mẫu (display_order 0, 1, 2; đúng 1 is_primary = 1).
--   - 540 ảnh cấp SKU (product_variant_id IS NOT NULL): 1 ảnh đại diện khớp từng biến thể.
-- Toàn bộ 540 URL đều là ảnh thật theo đúng model đã kiểm chứng HTTP 200, KHÔNG trùng lặp giữa bất kỳ sản phẩm nào.
-- Sử dụng ON DUPLICATE KEY UPDATE để chạy lại vẫn cập nhật đè toàn bộ ảnh cũ trong DB.

SET NAMES utf8mb4;

START TRANSACTION;

-- Đợt 1: Ảnh cấp sản phẩm (1850000000000050001..1850000000000050090) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050001, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/121032-iphone-16-pro-max.png', 0, 1, 1850000000000003001, CAST(NULL AS UNSIGNED) UNION ALL
    SELECT 1850000000000050002, 'https://store.storeimages.cdn-apple.com/4668/as-images.apple.com/is/iphone-16-pro-finish-select-202409-6-9inch-naturaltitanium?wid=1200&hei=630&fmt=jpeg&qlt=95&.v=1724805596123', 1, 0, 1850000000000003001, NULL UNION ALL
    SELECT 1850000000000050003, 'https://www.apple.com/newsroom/images/2024/09/apple-debuts-iphone-16-pro-and-iphone-16-pro-max/article/Apple-iPhone-16-Pro-Apple-Intelligence-personal-context-02-240909_inline.jpg.large_2x.jpg', 2, 0, 1850000000000003001, NULL UNION ALL
    SELECT 1850000000000050004, 'https://www.apple.com/newsroom/images/2024/09/apple-debuts-iphone-16-pro-and-iphone-16-pro-max/article/Apple-iPhone-16-Pro-finish-lineup-240909_big.jpg.large.jpg', 0, 1, 1850000000000003002, NULL UNION ALL
    SELECT 1850000000000050005, 'https://www.apple.com/newsroom/images/2024/09/apple-debuts-iphone-16-pro-and-iphone-16-pro-max/article/Apple-iPhone-16-Pro-hero-geo-240909_inline.jpg.large_2x.jpg', 1, 0, 1850000000000003002, NULL UNION ALL
    SELECT 1850000000000050006, 'https://media.api-redirect.com/2026/09/04032216/iPhone-16-Pro-1-1024x1024.jpg', 2, 0, 1850000000000003002, NULL UNION ALL
    SELECT 1850000000000050007, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/geo/Apple-iPhone-16-finish-lineup-geo-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003003, NULL UNION ALL
    SELECT 1850000000000050008, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/geo/Apple-iPhone-16-hero-geo-240909_inline.jpg.large_2x.jpg', 1, 0, 1850000000000003003, NULL UNION ALL
    SELECT 1850000000000050009, 'https://www.apple.com/v/iphone/compare/ah/images/meta/compare__b5xf30djrsia_og.png?202412111328', 2, 0, 1850000000000003003, NULL UNION ALL
    SELECT 1850000000000050010, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/geo/Apple-iPhone-16-lineup-geo-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003004, NULL UNION ALL
    SELECT 1850000000000050011, 'https://www.apple.com/v/iphone/compare/ai/images/meta/compare__0kr7oqqwknma_og.png?202502271945', 1, 0, 1850000000000003004, NULL UNION ALL
    SELECT 1850000000000050012, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/Apple-iPhone-16-Apple-Intelligence-240909_big.jpg.large_2x.jpg', 2, 0, 1850000000000003004, NULL UNION ALL
    SELECT 1850000000000050013, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-iphone-15-pro-and-iphone-15-pro-max/article/Apple-iPhone-15-Pro-lineup-hero-230912_Full-Bleed-Image.jpg.large_2x.jpg', 0, 1, 1850000000000003005, NULL UNION ALL
    SELECT 1850000000000050014, 'https://www.apple.com/newsroom/images/2023/09/apple-debuts-iphone-15-and-iphone-15-plus/article/Apple-iPhone-15-Pro-lineup-design-230912_big.jpg.large_2x.jpg', 1, 0, 1850000000000003005, NULL UNION ALL
    SELECT 1850000000000050015, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-iphone-15-pro-and-iphone-15-pro-max/article/Apple-iPhone-15-Pro-lineup-camera-system-230912_big.jpg.large_2x.jpg', 2, 0, 1850000000000003005, NULL UNION ALL
    SELECT 1850000000000050016, 'https://www.apple.com/newsroom/images/2023/09/apple-debuts-iphone-15-and-iphone-15-plus/article/Apple-iPhone-15-lineup-hero-geo-230912_inline.jpg.large.jpg', 0, 1, 1850000000000003006, NULL UNION ALL
    SELECT 1850000000000050017, 'https://www.apple.com/newsroom/images/2023/09/apple-offers-more-ways-to-order-the-new-lineups/geo/Apple-iPhone-15-lineup-pink-geo_inline.jpg.large_2x.jpg', 1, 0, 1850000000000003006, NULL UNION ALL
    SELECT 1850000000000050018, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-iphone-15-pro-and-iphone-15-pro-max/article/Apple-iPhone-15-Pro-lineup-color-lineup-geo-230912_big.jpg.large_2x.jpg', 2, 0, 1850000000000003006, NULL UNION ALL
    SELECT 1850000000000050019, 'https://www.apple.com/newsroom/images/product/iphone/geo/Apple-iPhone-14-iPhone-14-Plus-2up-blue-220907-geo_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003007, NULL UNION ALL
    SELECT 1850000000000050020, 'https://www.apple.com/newsroom/images/product/iphone/geo/Apple-iPhone-14-iPhone-14-Plus-2up-starlight-220907-geo_inline.jpg.large_2x.jpg', 1, 0, 1850000000000003007, NULL UNION ALL
    SELECT 1850000000000050021, 'https://www.apple.com/newsroom/images/product/iphone/geo/Apple-iPhone-14-iPhone-14-Plus-2up-purple-220907-geo_inline.jpg.large_2x.jpg', 2, 0, 1850000000000003007, NULL UNION ALL
    SELECT 1850000000000050022, 'https://image-us.samsung.com/us/smartphones/galaxy-s24/all-gallery/01_E3_OnlineExclusive_TitaniumBlue_Lockup_1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003008, NULL UNION ALL
    SELECT 1850000000000050023, 'https://images.samsung.com/is/image/samsung/assets/global/mkt/smartphones/galaxy-s24-ultra/kv/01_S24Ultra-Group-KV_PC.jpg?imbypass=true', 1, 0, 1850000000000003008, NULL UNION ALL
    SELECT 1850000000000050024, 'https://image-us.samsung.com/us/smartphones/galaxy-s24/all-gallery/01_E3_TitaniumBlack_Lockup_1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 2, 0, 1850000000000003008, NULL UNION ALL
    SELECT 1850000000000050025, 'https://m.media-amazon.com/images/I/81vxWpPpgNL.jpg', 0, 1, 1850000000000003009, NULL UNION ALL
    SELECT 1850000000000050026, 'https://mirgadget.bd/uploads/products/img-8260-1792314503-RAPwZ.webp', 1, 0, 1850000000000003009, NULL UNION ALL
    SELECT 1850000000000050027, 'https://media.hifi.lu/sys-master/products/9337917800478/1440x1440.51006303_001.webp', 2, 0, 1850000000000003009, NULL UNION ALL
    SELECT 1850000000000050028, 'https://images.samsung.com/is/image/samsung/assets/ph/smartphones/galaxy-s24/buy/04_S24Series-GalaxyAI-KV_PC_0527_final.jpg?imbypass=true', 0, 1, 1850000000000003010, NULL UNION ALL
    SELECT 1850000000000050029, 'https://img.global.news.samsung.com/my/wp-content/uploads/2024/01/Samsung-Galaxy-S24-Series-Pre-Order-KV.jpg', 1, 0, 1850000000000003010, NULL UNION ALL
    SELECT 1850000000000050030, 'https://m.media-amazon.com/images/I/71ZoDT7a2wL._AC_SL1500_.jpg', 2, 0, 1850000000000003010, NULL UNION ALL
    SELECT 1850000000000050031, 'https://image-us.samsung.com/us/smartphones/galaxy-z-fold6/gallery/01-Q6-Black-1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003011, NULL UNION ALL
    SELECT 1850000000000050032, 'https://images.samsung.com/in/smartphones/galaxy-z-fold6/buy/kv_exclusive5_PC.jpg?imbypass=true', 1, 0, 1850000000000003011, NULL UNION ALL
    SELECT 1850000000000050033, 'https://cdn.tgdd.vn/News/1567853/SSGalaxyZFold6H22-1280x720.jpg', 2, 0, 1850000000000003011, NULL UNION ALL
    SELECT 1850000000000050034, 'https://image-us.samsung.com/us/smartphones/galaxy-z-flip6/gallery/01-B6-Blue-1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003012, NULL UNION ALL
    SELECT 1850000000000050035, 'https://images.samsung.com/uk/smartphones/galaxy-z-flip6/images/galaxy-z-flip6-share-image.jpg', 1, 0, 1850000000000003012, NULL UNION ALL
    SELECT 1850000000000050036, 'https://images.samsung.com/ph/smartphones/galaxy-z-flip6/buy/product_color_blue_PC_v2.png?imbypass=true', 2, 0, 1850000000000003012, NULL UNION ALL
    SELECT 1850000000000050037, 'https://img.global.news.samsung.com/global/wp-content/uploads/2024/03/Galaxy-A55-5G-and-A35-5G_main2.jpg', 0, 1, 1850000000000003013, NULL UNION ALL
    SELECT 1850000000000050038, 'https://m.media-amazon.com/images/I/61Q6BzH+4vL._AC_.jpg', 1, 0, 1850000000000003013, NULL UNION ALL
    SELECT 1850000000000050039, 'https://m.media-amazon.com/images/I/61-toEpgv-L._AC_.jpg', 2, 0, 1850000000000003013, NULL UNION ALL
    SELECT 1850000000000050040, 'https://images.samsung.com/is/image/samsung/assets/in/smartphones/galaxy-a35/buy/720x720_A35_5G-3.jpg?imbypass=true', 0, 1, 1850000000000003014, NULL UNION ALL
    SELECT 1850000000000050041, 'https://img.global.news.samsung.com/my/wp-content/uploads/2024/03/Galaxy-A55-5G-A35-5G-KV.jpg', 1, 0, 1850000000000003014, NULL UNION ALL
    SELECT 1850000000000050042, 'https://images.samsung.com/is/image/samsung/assets/in/smartphones/galaxy-a35/buy/19321_A55_Infovisual_Feature_Battery_720X720.jpg?imbypass=true', 2, 0, 1850000000000003014, NULL UNION ALL
    SELECT 1850000000000050043, 'https://img.global.news.samsung.com/cl/wp-content/uploads/2023/10/Galaxy-FE-Series_dl1-1.jpg', 0, 1, 1850000000000003015, NULL UNION ALL
    SELECT 1850000000000050044, 'https://m.media-amazon.com/images/I/61-E0V81kBL.jpg', 1, 0, 1850000000000003015, NULL UNION ALL
    SELECT 1850000000000050045, 'https://cdn.shopify.com/s/files/1/0695/1737/7855/files/Frame_180_-_2024-11-25T185235.435.png?v=1794867349', 2, 0, 1850000000000003015, NULL UNION ALL
    SELECT 1850000000000050046, 'https://www.gizmochina.com/wp-content/uploads/2024/02/Xiaomi-14-Ultra-white-1-1024x1024.jpg', 0, 1, 1850000000000003016, NULL UNION ALL
    SELECT 1850000000000050047, 'https://www.notebookcheck.net/fileadmin/Notebooks/News/_nc4/Xiaomi-14-Ultra-official-photo.jpg', 1, 0, 1850000000000003016, NULL UNION ALL
    SELECT 1850000000000050048, 'https://gagadget.com/media/post_big/Xiaomi-14-Ultra-teaser.jpg', 2, 0, 1850000000000003016, NULL UNION ALL
    SELECT 1850000000000050049, 'https://www.androidauthority.com/wp-content/uploads/2023/10/Xiaomi-14.jpg', 0, 1, 1850000000000003017, NULL UNION ALL
    SELECT 1850000000000050050, 'https://www.thetechoutlook.com/wp-content/uploads/2023/10/Xiaomi-14.jpg', 1, 0, 1850000000000003017, NULL UNION ALL
    SELECT 1850000000000050051, 'https://www.techreviewer.de/wp-content/uploads/2024/03/xiaomi-14-series-hero-1280x720.jpg', 2, 0, 1850000000000003017, NULL UNION ALL
    SELECT 1850000000000050052, 'https://images.priceoye.pk/xiaomi-14t-pro-pakistan-priceoye-54h56.jpg', 0, 1, 1850000000000003018, NULL UNION ALL
    SELECT 1850000000000050053, 'https://cdn11.dienmaycholon.vn/filewebdmclnew/DMCL21/Picture/Apro/Apro_product_35323/xiaomi-14t-pro-12gb512gb-main-35323.png', 1, 0, 1850000000000003018, NULL UNION ALL
    SELECT 1850000000000050054, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-14t-pro/PC/new_slide1_bg2.jpg?f=webp', 2, 0, 1850000000000003018, NULL UNION ALL
    SELECT 1850000000000050055, 'https://image-cdn.ubuy.com/500_500_100/68903017f8a5bd71260c6390-xiaomi-redmi-note-13-pro-5g-6-67.jpg', 0, 1, 1850000000000003019, NULL UNION ALL
    SELECT 1850000000000050056, 'https://creative-it.ie/wp-content/uploads/2026/12/xiaomi-redmi-note-13-pro-plus-5g-.jpg', 1, 0, 1850000000000003019, NULL UNION ALL
    SELECT 1850000000000050057, 'https://media-cdn.bnn.in.th/363501/Xiaomi-Smartphone-Redmi-Note-13-Pro--Midnight-Black-5G---1-square_medium.jpg', 2, 0, 1850000000000003019, NULL UNION ALL
    SELECT 1850000000000050058, 'https://fdn2.gsmarena.com/vv/pics/xiaomi/xiaomi-redmi-note-13-1.jpg', 0, 1, 1850000000000003020, NULL UNION ALL
    SELECT 1850000000000050059, 'https://storage.irshad.az/products/91631/xiaomi-redmi-note-13-pro-13.png', 1, 0, 1850000000000003020, NULL UNION ALL
    SELECT 1850000000000050060, 'https://www.mobiledokan.com/media/xiaomi-redmi-note-14-green-official-image.webp', 2, 0, 1850000000000003020, NULL UNION ALL
    SELECT 1850000000000050061, 'https://in.store.asus.com/media/catalog/product/r/o/rog_phone_8_pro_1_.jpg', 0, 1, 1850000000000003021, NULL UNION ALL
    SELECT 1850000000000050062, 'https://rog.asus.com/media/1704440765261.jpg', 1, 0, 1850000000000003021, NULL UNION ALL
    SELECT 1850000000000050063, 'https://rog.asus.com/media/170444076426.jpg', 2, 0, 1850000000000003021, NULL UNION ALL
    SELECT 1850000000000050064, 'https://xiaomiui.net/wp-content/uploads/2024/03/Asus-Zenfone-11-Ultra-WPC-leak.jpg', 0, 1, 1850000000000003022, NULL UNION ALL
    SELECT 1850000000000050065, 'https://www.ytechb.com/wp-content/uploads/2024/03/Asus-ZenFone-11-Ultra-Official-Photos-and-specs-scaled.webp', 1, 0, 1850000000000003022, NULL UNION ALL
    SELECT 1850000000000050066, 'https://fdn.gsmarena.com/imgroot/reviews/24/asus-zenfone-11-ultra/lifestyle/-1024w2/gsmarena_005.jpg', 2, 0, 1850000000000003022, NULL UNION ALL
    SELECT 1850000000000050067, 'https://fdn.gsmarena.com/imgroot/reviews/24/sony-xperia-1-vi/lifestyle/-1024w2/gsmarena_038.jpg', 0, 1, 1850000000000003023, NULL UNION ALL
    SELECT 1850000000000050068, 'https://fdn2.gsmarena.com/vv/pics/sony/sony-xperia-1-vi-1.jpg', 1, 0, 1850000000000003023, NULL UNION ALL
    SELECT 1850000000000050069, 'https://promotion.sony.com.vn:5001/storage/2024/08/19/dien-thoai-xperia_1vi_01.png', 2, 0, 1850000000000003023, NULL UNION ALL
    SELECT 1850000000000050070, 'https://www.huaweicentral.com/wp-content/uploads/2024/04/Pura-70-ultra-sale-img1-724x1024.jpg', 0, 1, 1850000000000003024, NULL UNION ALL
    SELECT 1850000000000050071, 'https://c.ndtvimg.com/gws/ms/huawei-pura-70-ultra-launched/assets/1.jpeg?1713445048', 1, 0, 1850000000000003024, NULL UNION ALL
    SELECT 1850000000000050072, 'https://fdn2.gsmarena.com/vv/pics/huawei/huawei-pura70-ultra-1.jpg', 2, 0, 1850000000000003024, NULL UNION ALL
    SELECT 1850000000000050073, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/mbp14-m4-2024.png', 0, 1, 1850000000000003025, NULL UNION ALL
    SELECT 1850000000000050074, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-Magic-Keyboard-close-up_big.jpg.large_2x.jpg', 1, 0, 1850000000000003025, NULL UNION ALL
    SELECT 1850000000000050075, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-chip-series-3up_big.jpg.large_2x.jpg', 2, 0, 1850000000000003025, NULL UNION ALL
    SELECT 1850000000000050076, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-hero_big.jpg.large_2x.jpg', 0, 1, 1850000000000003026, NULL UNION ALL
    SELECT 1850000000000050077, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-connectivity_big.jpg.large_2x.jpg', 1, 0, 1850000000000003026, NULL UNION ALL
    SELECT 1850000000000050078, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/m/a/macbook_pro_16_inch_m4_pro_or_max_chip_silver_pdp_image_position_5__1_1_1_1_1.jpg', 2, 0, 1850000000000003026, NULL UNION ALL
    SELECT 1850000000000050079, 'https://www.apple.com/newsroom/images/2023/10/apple-unveils-new-macbook-pro-featuring-m3-chips/article/Apple-MacBook-Pro-2up-231030_Full-Bleed-Image.jpg.large_2x.jpg', 0, 1, 1850000000000003027, NULL UNION ALL
    SELECT 1850000000000050080, 'https://macfinder.co.uk/wp-content/uploads/2023/02/img-MacBook-Air-13-Inch-99681.jpg', 1, 0, 1850000000000003027, NULL UNION ALL
    SELECT 1850000000000050081, 'https://cdn.mos.cms.futurecdn.net/ixKqdmGocyjRo49a9Ti6kc.jpg', 2, 0, 1850000000000003027, NULL UNION ALL
    SELECT 1850000000000050082, 'https://www.apple.com/newsroom/images/2024/03/apple-unveils-the-new-13-and-15-inch-macbook-air-with-the-powerful-m3-chip/article/Apple-MacBook-Air-2-up-front-240304_big.jpg.large_2x.jpg', 0, 1, 1850000000000003028, NULL UNION ALL
    SELECT 1850000000000050083, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/macbook-air-og-202503?wid=1200&hei=630&fmt=jpeg&qlt=95&.v=1739216814915', 1, 0, 1850000000000003028, NULL UNION ALL
    SELECT 1850000000000050084, 'https://www.apple.com/newsroom/images/live-action/wwdc-2023/standard/macbook-air-15-in/Apple-WWDC23-MacBook-Air-15-in-hero-230605_big.jpg.large_2x.jpg', 2, 0, 1850000000000003028, NULL UNION ALL
    SELECT 1850000000000050085, 'https://www.apple.com/v/macbook-air-13-and-15-m2/a/images/overview/design/design-hero_endframe__olurqzgtbh6e_large.jpg', 0, 1, 1850000000000003029, NULL UNION ALL
    SELECT 1850000000000050086, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/b9eb0bcd-acea-48b9-bbda-8d089c88c638.jpg;maxHeight=1920;maxWidth=900?format=webp', 1, 0, 1850000000000003029, NULL UNION ALL
    SELECT 1850000000000050087, 'https://m.media-amazon.com/images/G/01/apple/MacBook_Air_M4_Product_Page_L__-US_07._CB549121584_.jpg', 2, 0, 1850000000000003029, NULL UNION ALL
    SELECT 1850000000000050088, 'https://cdn.tgdd.vn/Files/2023/03/01/1514230/dell-xps-15-9530-core-i9-13900h-020323-000329-800-resize.jpg', 0, 1, 1850000000000003030, NULL UNION ALL
    SELECT 1850000000000050089, 'https://m.media-amazon.com/images/I/81+ffHwF+8L._AC_.jpg', 1, 0, 1850000000000003030, NULL UNION ALL
    SELECT 1850000000000050090, 'https://product.hstatic.net/1000167396/product/z5678095965645_51f06e9254dda2262f48d6a4720ea3f9_c5d499b07e5c499a932e29ca2ec1f6c9_master.jpg', 2, 0, 1850000000000003030, NULL
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 2: Ảnh cấp sản phẩm (1850000000000050091..1850000000000050180) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050091, 'https://phongvu.vn/cong-nghe/wp-content/uploads/2024/11/dell-xps-13-9340-1.jpg', 0, 1, 1850000000000003031, CAST(NULL AS UNSIGNED) UNION ALL
    SELECT 1850000000000050092, 'https://product.hstatic.net/1000331874/product/dell_xps_9340_7a685588feee4b19ab00f60aacfb0dce.jpg', 1, 0, 1850000000000003031, NULL UNION ALL
    SELECT 1850000000000050093, 'https://product.hstatic.net/1000331874/product/dell_xps_9340_price_dc67a837f8f6474bad37f818958de304_1024x1024.jpg', 2, 0, 1850000000000003031, NULL UNION ALL
    SELECT 1850000000000050094, 'https://laptopdell.com.vn/wp-content/uploads/2024/09/48906_48653_laptop_dell_inspiron_14_5440_71034769__1_.jpg', 0, 1, 1850000000000003032, NULL UNION ALL
    SELECT 1850000000000050095, 'https://cdn2.fptshop.com.vn/unsafe/800x0/Dell_Inspiron_14_5440_10_c77a4bb648.png', 1, 0, 1850000000000003032, NULL UNION ALL
    SELECT 1850000000000050096, 'https://cdn2.fptshop.com.vn/unsafe/1920x0/filters:format(webp):quality(75)/Laptop_Dell_Inspiron_14_N5440_5_bec9111ae7.jpg', 2, 0, 1850000000000003032, NULL UNION ALL
    SELECT 1850000000000050097, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/c382410c-e677-44dd-8e1a-6d9ee657c813.png;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003033, NULL UNION ALL
    SELECT 1850000000000050098, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/19a99e80-1303-4db5-9cf5-0124cf1adedd.jpg;maxHeight=1920;maxWidth=900?format=webp', 1, 0, 1850000000000003033, NULL UNION ALL
    SELECT 1850000000000050099, 'https://m.media-amazon.com/images/I/61AE3cs8AvL.jpg', 2, 0, 1850000000000003033, NULL UNION ALL
    SELECT 1850000000000050100, 'https://bizweb.dktcdn.net/thumb/grande/100/487/147/products/w800-af553929-8ee2-4d70-a30d-79c8e930c639.png?v=1796114535087', 0, 1, 1850000000000003034, NULL UNION ALL
    SELECT 1850000000000050101, 'https://static.salidzini.lv/img/16/ad/360/95743464786/portativais_dators_asus_rog_zephyrus_.webp', 1, 0, 1850000000000003034, NULL UNION ALL
    SELECT 1850000000000050102, 'https://reimg-teknosa-cloud-prod.mncdn.com/mnresize/600/600/productimage/785440105/785440105_0_MC/3994039080254ef087ac57b5cd2de449.jpg', 2, 0, 1850000000000003034, NULL UNION ALL
    SELECT 1850000000000050103, 'https://www.asus.com/media/global/SKU/90NB14W1-M000F0/asf9ignnxfjb4kfu.jpg', 0, 1, 1850000000000003035, NULL UNION ALL
    SELECT 1850000000000050104, 'https://dlcdnwebimgs.asus.com/files/media/ea5bde46-a344-49d0-8bcc-befd7351d88b/v2/features/images/large/1x/kv/kv.jpg', 1, 0, 1850000000000003035, NULL UNION ALL
    SELECT 1850000000000050105, 'https://www.asus.com/media/odin/websites/US/News/ubytwsqbu0ce0upz/ux3405.jpg', 2, 0, 1850000000000003035, NULL UNION ALL
    SELECT 1850000000000050106, 'https://in.store.asus.com/media/catalog/product/a/s/asus_vivobook_s_15__s5507_vbs_product_photo_2s_cool_silver_05.jpg', 0, 1, 1850000000000003036, NULL UNION ALL
    SELECT 1850000000000050107, 'https://dlcdnwebimgs.asus.com/files/media/5ef14773-fa9d-4e4c-9085-434b7ec5f3ff/v1/features/images/large/1x/s1/kv_main.png', 1, 0, 1850000000000003036, NULL UNION ALL
    SELECT 1850000000000050108, 'https://dlcdnwebimgs.asus.com/gain/8670ce6a-5639-4e23-a283-02c6489dbc3b/', 2, 0, 1850000000000003036, NULL UNION ALL
    SELECT 1850000000000050109, 'https://d2ki7eiqd260sq.cloudfront.net/2023-TUF-Gaming-A16-Advantage-Edition_FA617_Product-Photos_Sandstorm_Lighting_02-1-1-8a35b847-ddbd-42be-a6b1-21b9a71ca623.jpg', 0, 1, 1850000000000003037, NULL UNION ALL
    SELECT 1850000000000050110, 'https://d25-a.sdn.cz/d_25/c_img_gY_CA/2zcsqG.jpeg', 1, 0, 1850000000000003037, NULL UNION ALL
    SELECT 1850000000000050111, 'https://www.metromatara.com/wp-content/uploads/2024/09/Asus-TUF-A15-FA507NVR-Gaming-Ryzen-7.jpg', 2, 0, 1850000000000003037, NULL UNION ALL
    SELECT 1850000000000050112, 'https://cdn.qeemat.com.pk/product/37978/conversions/lenovo-thinkpad-x1-carbon-gen-12-14-inch-laptop-hero.webp', 0, 1, 1850000000000003038, NULL UNION ALL
    SELECT 1850000000000050113, 'https://psrefstuff.lenovo.com/syspool/Sys/Image/ThinkPad/ThinkPad_X1_Carbon_Gen_12/ThinkPad_X1_Carbon_Gen_12_CT1_01.png', 1, 0, 1850000000000003038, NULL UNION ALL
    SELECT 1850000000000050114, 'https://psrefstuff.lenovo.com/syspool/Sys/Image/ThinkPad/ThinkPad_X1_Carbon_Gen_12/ThinkPad_X1_Carbon_Gen_12_CT2_05.png', 2, 0, 1850000000000003038, NULL UNION ALL
    SELECT 1850000000000050115, 'https://thesynap.com/wp-content/uploads/2026/01/lenovo-yoga-slim-7i-aura-edition-14-gen-11-1024x877.webp', 0, 1, 1850000000000003039, NULL UNION ALL
    SELECT 1850000000000050116, 'https://thesynap.com/wp-content/uploads/2026/01/lenovo-yoga-slim-7i-aura-edition-14-gen-11-4-1024x615.webp', 1, 0, 1850000000000003039, NULL UNION ALL
    SELECT 1850000000000050117, 'https://thesynap.com/wp-content/uploads/2026/01/lenovo-yoga-slim-7i-aura-edition-14-gen-11-3-1024x865.webp', 2, 0, 1850000000000003039, NULL UNION ALL
    SELECT 1850000000000050118, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/113/MTA-159853478/lenovo_lenovo_legion_pro_5_16irx9_core_i9-14900hx_32gb_1tb_rtx_4070_8gb_full21_fj5f4tfv.jpg', 0, 1, 1850000000000003040, NULL UNION ALL
    SELECT 1850000000000050119, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-159652798/lenovo_lenovo_legion_5_pro_16irx9_intel_i7-14650hx_16gb_ssd_1tb_rtx4060_16-_wqxga_full01_pgqfbr56.jpg', 1, 0, 1850000000000003040, NULL UNION ALL
    SELECT 1850000000000050120, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-159781026/lenovo_llenovo_legion_pro_5_16irx9_3lid_-intel_i7-14650hx-_16gb-_1tb-_rtx4060_8gb-_wqxga_-win11-ohs-_full01_sq2dz89w.jpg', 2, 0, 1850000000000003040, NULL UNION ALL
    SELECT 1850000000000050121, 'https://product.hstatic.net/1000233206/product/lenovo-ideapad-slim-5-14imh9-83da0020vn_02a297cec6054d25b44e9fafa7acd264.png', 0, 1, 1850000000000003041, NULL UNION ALL
    SELECT 1850000000000050122, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/110/MTA-166555964/brd-44261_lenovo-ideapad-slim-5-14imh9-ultra-5-125h-16gb-512gb-14-wuxga-oled_full01-1dfb5559.jpg', 1, 0, 1850000000000003041, NULL UNION ALL
    SELECT 1850000000000050123, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/114/MTA-156966873/lenovo_lenovo_ideapad_slim_5_14imh9_core_ultra_7_155h_16gb_512gb_w11_ohs_full01_fbv8reib.jpg', 2, 0, 1850000000000003041, NULL UNION ALL
    SELECT 1850000000000050124, 'https://www.lg.com/content/dam/channel/wcms/fr/2024/products/computing/laptops/gram-2024/16z90s-g-aa78f/gallery/gram-16z90s-b-gallery-08-2010.jpg/jcr:content/renditions/thum-1600x1062.jpeg', 0, 1, 1850000000000003042, NULL UNION ALL
    SELECT 1850000000000050125, 'https://www.lg.com/content/dam/channel/wcms/fr/2024/products/computing/laptops/gram-2024/16z90s-g-ad7cf/gallery/gallery/gram-16z90s-b-galley-15-mobile.jpg', 1, 0, 1850000000000003042, NULL UNION ALL
    SELECT 1850000000000050126, 'https://www.lg.com/content/dam/channel/wcms/uk/images/laptops/lg-com_16z90s-charcoal_lg-gram_pc_20241/gallery/03-zoom/gram-16z90s-g-mobilezoom-09.jpg', 2, 0, 1850000000000003042, NULL UNION ALL
    SELECT 1850000000000050127, 'https://www.lg.com/content/dam/channel/wcms/uk/lg-gram/17z90sp-e-aa78a1/gallery/mobilezoom/gram-pro-17z90sp-b-mobilezoom-01.jpg', 0, 1, 1850000000000003043, NULL UNION ALL
    SELECT 1850000000000050128, 'https://www.lg.com/content/dam/channel/wcms/es/images/ordenadores/17z90sp-e_ad75z_eees_es_c/gallery/17Z90SP-E-AD75Z-1044x1334.jpg', 1, 0, 1850000000000003043, NULL UNION ALL
    SELECT 1850000000000050129, 'https://www.lg.com/content/dam/channel/wcms/ca_en/images/laptops/gram/17z90sp-g-aa75a9/MZ-08.jpg', 2, 0, 1850000000000003043, NULL UNION ALL
    SELECT 1850000000000050130, 'https://lapvip.vn/upload/products/thumb_630x0/razer-blade-14-2024-1710487813.jpg', 0, 1, 1850000000000003044, NULL UNION ALL
    SELECT 1850000000000050131, 'https://www.notebookcheck.com/fileadmin/Notebooks/News/_nc4/Razer_Blade_14_2024_Verkauf.jpg', 1, 0, 1850000000000003044, NULL UNION ALL
    SELECT 1850000000000050132, 'https://thegadgetflow.com/wp-content/uploads/2024/01/Razer-Blade-14-2024-Gaming-Laptop-06-1200x900.jpg', 2, 0, 1850000000000003044, NULL UNION ALL
    SELECT 1850000000000050133, 'https://images.samsung.com/is/image/samsung/p6pim/fr/np940xgk-kg1fr/gallery/fr-galaxy-book4-pro-14-inch-np940-np940xgk-kg1fr-thumb-540836027', 0, 1, 1850000000000003045, NULL UNION ALL
    SELECT 1850000000000050134, 'https://shop.samsung.com/ie/images/products/29576/31031/2000x2000/NP960XGK-KG1UK.png', 1, 0, 1850000000000003045, NULL UNION ALL
    SELECT 1850000000000050135, 'https://m.media-amazon.com/images/I/41L0XZfKz-L._SL500_.jpg', 2, 0, 1850000000000003045, NULL UNION ALL
    SELECT 1850000000000050136, 'https://www.notebookcheck.com/fileadmin/Notebooks/Huawei/MateBook_X_Pro_2024/AKA00461.jpg', 0, 1, 1850000000000003046, NULL UNION ALL
    SELECT 1850000000000050137, 'https://www.notebookcheck.biz/fileadmin/Notebooks/Huawei/MateBook_X_Pro_2024/AKA00508.jpg', 1, 0, 1850000000000003046, NULL UNION ALL
    SELECT 1850000000000050138, 'https://images.fonearena.com/blog/wp-content/uploads/2024/05/HUAWEI-MateBook-X-Pro-2024-features.jpg', 2, 0, 1850000000000003046, NULL UNION ALL
    SELECT 1850000000000050139, 'https://www.apple.com/newsroom/images/2024/05/apple-introduces-m4-chip/article/Apple-M4-chip-iPad-Pro-silver-and-space-black-240507_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003047, NULL UNION ALL
    SELECT 1850000000000050140, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-camera-close-up-240507_big.jpg.large_2x.jpg', 1, 0, 1850000000000003047, NULL UNION ALL
    SELECT 1850000000000050141, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-Ultra-Retina-XDR-display-2-up-240507_inline.jpg.large_2x.jpg', 2, 0, 1850000000000003047, NULL UNION ALL
    SELECT 1850000000000050142, 'https://cdsassets.apple.com/live/SZLF0YNV/images/sp/111841_ipad-pro-4gen-mainimage.png', 0, 1, 1850000000000003048, NULL UNION ALL
    SELECT 1850000000000050143, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-space-black-2-up-240507_big.jpg.large_2x.jpg', 1, 0, 1850000000000003048, NULL UNION ALL
    SELECT 1850000000000050144, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-hero-240507_big.jpg.large_2x.jpg', 2, 0, 1850000000000003048, NULL UNION ALL
    SELECT 1850000000000050145, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-hero-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003049, NULL UNION ALL
    SELECT 1850000000000050146, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-color-lineup-240507_photogrid.jpg.large_2x.jpg', 1, 0, 1850000000000003049, NULL UNION ALL
    SELECT 1850000000000050147, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-and-Magic-Keyboard-01-240507_big.jpg.large_2x.jpg', 2, 0, 1850000000000003049, NULL UNION ALL
    SELECT 1850000000000050148, 'https://store.storeimages.cdn-apple.com/4668/as-images.apple.com/is/ipad-air-finish-select-gallery-202405-13inch-starlight-wifi?wid=1200&hei=630&fmt=jpeg&qlt=95&.v=1713820141470', 0, 1, 1850000000000003050, NULL UNION ALL
    SELECT 1850000000000050149, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-Lock-Screen-240507_big.jpg.large_2x.jpg', 1, 0, 1850000000000003050, NULL UNION ALL
    SELECT 1850000000000050150, 'https://www.apple.com/newsroom/images/2025/03/apple-introduces-ipad-air-with-powerful-m3-chip-and-new-magic-keyboard/article/Apple-iPad-Air-hero-250304_big.jpg.large_2x.jpg', 2, 0, 1850000000000003050, NULL UNION ALL
    SELECT 1850000000000050151, 'https://cdsassets.apple.com/live/SZLF0YNV/images/sp/111840_sp884-ipad-10gen-960.png', 0, 1, 1850000000000003051, NULL UNION ALL
    SELECT 1850000000000050152, 'https://www.apple.com/newsroom/images/product/ipad/standard/Apple-iPad-10th-gen-silver-2up-221018_big.jpg.large.jpg', 1, 0, 1850000000000003051, NULL UNION ALL
    SELECT 1850000000000050153, 'https://cellphones.com.vn/sforum/wp-content/uploads/2022/11/iPad-gen-10-sforum-1.jpg', 2, 0, 1850000000000003051, NULL UNION ALL
    SELECT 1850000000000050154, 'https://images.samsung.com/is/image/samsung/assets/uk/tablets/galaxy-tab-s10/buy/image-gallery/S10_Combo_KV_PC_1600x864.jpg?imbypass=true', 0, 1, 1850000000000003052, NULL UNION ALL
    SELECT 1850000000000050155, 'https://images.samsung.com/is/image/samsung/assets/se/tablets/galaxy-tab-s10/buy/02-image-gallery/S10_Size_KV_PC_1600x864.jpg?imbypass=true', 1, 0, 1850000000000003052, NULL UNION ALL
    SELECT 1850000000000050156, 'https://cdn2.fptshop.com.vn/unsafe/1920x0/filters:format(webp):quality(75)/samsung_galaxy_tab_s10_ultra_5g_2_9f8e9d49ec.jpg', 2, 0, 1850000000000003052, NULL UNION ALL
    SELECT 1850000000000050157, 'https://images.samsung.com/is/image/samsung/assets/nz/tablets/galaxy-tab-s10/buy/S10_APS_KV_PC_1600x864.jpg?imbypass=true', 0, 1, 1850000000000003053, NULL UNION ALL
    SELECT 1850000000000050158, 'https://images.samsung.com/is/image/samsung/assets/ca/tablets/galaxy-tab-s10/buy/Ultra_Color-Selection_Moonstone-Gray_PC_1600x864.png?imbypass=true', 1, 0, 1850000000000003053, NULL UNION ALL
    SELECT 1850000000000050159, 'https://m.media-amazon.com/images/I/61LVFxbwEPL._AC_.jpg', 2, 0, 1850000000000003053, NULL UNION ALL
    SELECT 1850000000000050160, 'https://images.samsung.com/is/image/samsung/assets/id/tablets/galaxy-tab-s9-fe/TabS9FE-FE_KV_MO_720x720.jpg', 0, 1, 1850000000000003054, NULL UNION ALL
    SELECT 1850000000000050161, 'https://image-us.samsung.com/SamsungUS/home/mobile/tablets/all-tablets/092923/s9-fe/gray/1.jpg', 1, 0, 1850000000000003054, NULL UNION ALL
    SELECT 1850000000000050162, 'https://gadgetmtech.com/wp-content/uploads/2023/10/Samsung-Galaxy-Tab-S9-FE-and-S9-FE-Plus.jpg', 2, 0, 1850000000000003054, NULL UNION ALL
    SELECT 1850000000000050163, 'https://images.gizbot.com/img/2023/04/xiaomi-pad-62-1681811262.jpg', 0, 1, 1850000000000003055, NULL UNION ALL
    SELECT 1850000000000050164, 'https://gadget.jagatreview.com/wp-content/uploads/2023/08/Xiaomi-Pad-6-Hadir-di-Indonesia-Tablet-Produktivitas-dan-Hiburan-Terbaik-Seharga-Rp-4999000-1.png', 1, 0, 1850000000000003055, NULL UNION ALL
    SELECT 1850000000000050165, 'https://fdn.gsmarena.com/imgroot/reviews/23/xiaomi-pad-6/lifestyle/-1024w2/gsmarena_009.jpg', 2, 0, 1850000000000003055, NULL UNION ALL
    SELECT 1850000000000050166, 'https://www.unbox.id/wp-content/uploads/2024/05/Xiaomi-Pad-6s-Pro-12.4_1a.jpg', 0, 1, 1850000000000003056, NULL UNION ALL
    SELECT 1850000000000050167, 'https://fdn.gsmarena.com/imgroot/reviews/24/xiaomi-pad-6s-pro-12-4/lifestyle/-1200w5/gsmarena_015.jpg', 1, 0, 1850000000000003056, NULL UNION ALL
    SELECT 1850000000000050168, 'https://cdn.mobilecity.vn/mobilecity-vn/images/2024/02/xiaomi-pad-6s-pro-001.jpg.webp', 2, 0, 1850000000000003056, NULL UNION ALL
    SELECT 1850000000000050169, 'https://www.bigbuy.eu/5327290/tablet-lenovo-tab-p12-12-7-octa-core-mediatek-dimensity-7050-8-gb-ram-256-gb-grey_1042926.jpg', 0, 1, 1850000000000003057, NULL UNION ALL
    SELECT 1850000000000050170, 'https://fdn2.gsmarena.com/vv/pics/lenovo/tab-p12-1.jpg', 1, 0, 1850000000000003057, NULL UNION ALL
    SELECT 1850000000000050171, 'https://i.gadgets360cdn.com/large/Lenovo_Tab_P12_main_1690468332168.jpg', 2, 0, 1850000000000003057, NULL UNION ALL
    SELECT 1850000000000050172, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-152944006/huawei_huawei_matepad_pro_13-2-_tablet_-_2-8k_oled_-_144hz_-_touchpad_keyboar_full01_plx0jmor.jpg', 0, 1, 1850000000000003058, NULL UNION ALL
    SELECT 1850000000000050173, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-152787348/huawei_huawei_matepad_pro_13-2-inch_-_garansi_resmi_full01_fl9raq50.jpg', 1, 0, 1850000000000003058, NULL UNION ALL
    SELECT 1850000000000050174, 'https://consumer.huawei.com/content/dam/huawei-cbg-site/common/mkt/pdp/tablets/matepad-pro-13-2/img/hero/en-kv/huawei-matepad-pro-13-2-kv.jpg', 2, 0, 1850000000000003058, NULL UNION ALL
    SELECT 1850000000000050175, 'https://multimercadoec.com/wp-content/uploads/2026/11/Audifonos-diadema-Sony-WH-1000XM5.png', 0, 1, 1850000000000003059, NULL UNION ALL
    SELECT 1850000000000050176, 'https://d.newsweek.com/en/full/2032962/sony-wh-1000xm5.jpg', 1, 0, 1850000000000003059, NULL UNION ALL
    SELECT 1850000000000050177, 'https://dimensiva.com/wp-content/uploads/edd/2024/01/wh-1000xm5-headphones-by-sony-1024x1024.jpg', 2, 0, 1850000000000003059, NULL UNION ALL
    SELECT 1850000000000050178, 'https://www.androidauthority.com/wp-content/uploads/2023/06/Sony-WF-1000XM5-leaked-render.jpg', 0, 1, 1850000000000003060, NULL UNION ALL
    SELECT 1850000000000050179, 'https://fdn.gsmarena.com/imgroot/news/23/09/sony-wf-1000-xm5-review/gsmarena_100.jpg', 1, 0, 1850000000000003060, NULL UNION ALL
    SELECT 1850000000000050180, 'https://i5.walmartimages.com/seo/Sony-WF-1000XM5-The-Best-Truly-Wireless-Noise-Canceling-Earbuds-Black_099a3dba-4a0f-448a-aeb4-dce9d0f66248.f48b4c06c8a233dd30466389ab6d0ffc.jpeg?odnHeight=600&odnWidth=600&odnBg=FFFFFF', 2, 0, 1850000000000003060, NULL
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 3: Ảnh cấp sản phẩm (1850000000000050181..1850000000000050270) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050181, 'https://images.khmer24.co/25-08-21/sony-ult-wear-329891175576231550671291-b.jpg', 0, 1, 1850000000000003061, CAST(NULL AS UNSIGNED) UNION ALL
    SELECT 1850000000000050182, 'https://sony.scene7.com/is/image/sonyglobalsolutions/ult_wear_2-1?$originalDimensions$', 1, 0, 1850000000000003061, NULL UNION ALL
    SELECT 1850000000000050183, 'https://cdn.pokde.net/wp-content/uploads/2024/07/sony-ult-box.jpg', 2, 0, 1850000000000003061, NULL UNION ALL
    SELECT 1850000000000050184, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/airpods-pro-2.png', 0, 1, 1850000000000003062, NULL UNION ALL
    SELECT 1850000000000050185, 'https://www.apple.com/newsroom/images/2023/09/apple-introduces-new-airpods-pro-2nd-generation/article/Apple-AirPods-Pro-2nd-generation-USB-C-connection-demo-230912_big.jpg.large_2x.jpg', 1, 0, 1850000000000003062, NULL UNION ALL
    SELECT 1850000000000050186, 'https://cdn.tgdd.vn/Products/Images/54/315014/tai-nghe-bluetooth-airpods-pro-gen-2-magsafe-charge-usb-c-apple-mtjv3-4-1.jpg', 2, 0, 1850000000000003062, NULL UNION ALL
    SELECT 1850000000000050187, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/121204-airpods-4-anc.png', 0, 1, 1850000000000003063, NULL UNION ALL
    SELECT 1850000000000050188, 'https://www.apple.com/v/airpods-4/a/images/overview/welcome/hero__1z1ep1te3eq2_xlarge.jpg', 1, 0, 1850000000000003063, NULL UNION ALL
    SELECT 1850000000000050189, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-airpods-4/article/Apple-AirPods-hero-240909_big.jpg.large_2x.jpg', 2, 0, 1850000000000003063, NULL UNION ALL
    SELECT 1850000000000050190, 'https://www.apple.com/v/airpods-max/i/images/overview/welcome/max-loop_startframe__c0vn1ukmh7ma_xlarge.jpg', 0, 1, 1850000000000003064, NULL UNION ALL
    SELECT 1850000000000050191, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/be666bc6-464a-406d-a83e-e1458b995ea9.jpg;maxHeight=1920;maxWidth=900?format=webp', 1, 0, 1850000000000003064, NULL UNION ALL
    SELECT 1850000000000050192, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/701f9bd5-32f6-4fbb-ac3d-b977df167b74.jpg;maxHeight=1920;maxWidth=900?format=webp', 2, 0, 1850000000000003064, NULL UNION ALL
    SELECT 1850000000000050193, 'https://images.samsung.com/tr/galaxy-buds3-pro/feature/galaxy-buds3-pro-welcome-light-pc.jpg', 0, 1, 1850000000000003065, NULL UNION ALL
    SELECT 1850000000000050194, 'https://images.samsung.com/in/galaxy-buds3-pro/feature/galaxy-buds3-pro-new-design-colorchip-silver01-mo.jpg', 1, 0, 1850000000000003065, NULL UNION ALL
    SELECT 1850000000000050195, 'https://images.samsung.com/in/galaxy-buds3-pro/feature/galaxy-buds3-pro-highlight-slide01-endframe-mo.jpg', 2, 0, 1850000000000003065, NULL UNION ALL
    SELECT 1850000000000050196, 'https://districtm.vn/wp-content/uploads/2024/04/Marshall-Major-V-Black-7.jpg', 0, 1, 1850000000000003066, NULL UNION ALL
    SELECT 1850000000000050197, 'https://districtm.vn/wp-content/uploads/2024/04/Marshall-major-V.jpg', 1, 0, 1850000000000003066, NULL UNION ALL
    SELECT 1850000000000050198, 'https://lmt-web.mstatic.lv/eshop/32795/1-marshall-major-v.png', 2, 0, 1850000000000003066, NULL UNION ALL
    SELECT 1850000000000050199, 'https://images.ctfassets.net/javen7msabdh/6P79mhgkHSMfh5F98H7UhR/b8c6074d23e41e721f895e70746b5445/marshall-motif-anc-black.jpg', 0, 1, 1850000000000003067, NULL UNION ALL
    SELECT 1850000000000050200, 'https://www.penboxshop.com/wp-content/uploads/2024/01/marshall-motif-ii-anc-black-1.jpg', 1, 0, 1850000000000003067, NULL UNION ALL
    SELECT 1850000000000050201, 'https://cdn.tgdd.vn/Products/Images/54/325340/tai-nghe-bluetooth-tws-marshall-motif-ii-a-n-c-den-5.jpg', 2, 0, 1850000000000003067, NULL UNION ALL
    SELECT 1850000000000050202, 'https://inbox.ph/wp-content/uploads/2024/01/MARSHALL-MONITOR-II-A.N.C.-1-850x850.jpg', 0, 1, 1850000000000003068, NULL UNION ALL
    SELECT 1850000000000050203, 'https://inbox.ph/wp-content/uploads/2024/01/MARSHALL-MONITOR-II-A.N.C.-2-850x850.jpg', 1, 0, 1850000000000003068, NULL UNION ALL
    SELECT 1850000000000050204, 'https://marshall-official.ru/wp-content/uploads/2024/02/MONITOR-II-A.N.C.jpg', 2, 0, 1850000000000003068, NULL UNION ALL
    SELECT 1850000000000050205, 'https://enjoyvideogames.com.co/wp-content/uploads/2026/12/logitech-g-pro-x-2-lightspeed-white-g5_square_full.jpg', 0, 1, 1850000000000003069, NULL UNION ALL
    SELECT 1850000000000050206, 'https://blog.bestbuy.ca/wp-content/uploads/2023/06/Logitech-G-Pro-X-2-Lightspeed-headset-review-Banner.jpg?is-pending-load=1', 1, 0, 1850000000000003069, NULL UNION ALL
    SELECT 1850000000000050207, 'https://enjoyvideogames.com.co/wp-content/uploads/2026/12/logitech-g-pro-x-2-lightspeed-white-g4_square_full.jpg', 2, 0, 1850000000000003069, NULL UNION ALL
    SELECT 1850000000000050208, 'https://www.custompc.com/wp-content/sites/custompc/2023/04/Razer-Blackshark-V2-Pro-2023-01.jpg', 0, 1, 1850000000000003070, NULL UNION ALL
    SELECT 1850000000000050209, 'https://techaeris.com/wp-content/uploads/2023/07/Razer-BlackShark-V2-Pro-2023-review-03.jpg', 1, 0, 1850000000000003070, NULL UNION ALL
    SELECT 1850000000000050210, 'https://www.pcgamesn.com/wp-content/sites/pcgamesn/2023/04/razer-blackshark-v2-pro-2023-review-price-01.jpg', 2, 0, 1850000000000003070, NULL UNION ALL
    SELECT 1850000000000050211, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-buds-5/pc/img20.jpg', 0, 1, 1850000000000003071, NULL UNION ALL
    SELECT 1850000000000050212, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-buds-5/pc/img34.jpeg', 1, 0, 1850000000000003071, NULL UNION ALL
    SELECT 1850000000000050213, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-buds-5/pc/img14.jpg', 2, 0, 1850000000000003071, NULL UNION ALL
    SELECT 1850000000000050214, 'https://consumer.huawei.com/content/dam/huawei-cbg-site/common/mkt/pdp/admin-image/headphones/freebuds-pro-3/specs/specs.png', 0, 1, 1850000000000003072, NULL UNION ALL
    SELECT 1850000000000050215, 'https://www.vopmart.com/media/wysiwyg/Huawei/FreeBuds/huawei-freebuds-pro-3-review-2.jpg', 1, 0, 1850000000000003072, NULL UNION ALL
    SELECT 1850000000000050216, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/headphones/freebuds-pro-3/images/huawei-freebuds-pro-3-case.jpg', 2, 0, 1850000000000003072, NULL UNION ALL
    SELECT 1850000000000050217, 'https://marshall-official.ru/wp-content/uploads/2024/02/STANMORE-III-cream-700x715.jpg', 0, 1, 1850000000000003073, NULL UNION ALL
    SELECT 1850000000000050218, 'https://mediam.dotlife.store/media/catalog/product/cache/3b7e899159f673788675d87d1d929a98/m/a/marshall_stanmore_iii_cpw_.009.jpeg', 1, 0, 1850000000000003073, NULL UNION ALL
    SELECT 1850000000000050219, 'https://thumbnail.image.rakuten.co.jp/@0_mall/marshall-official/cabinet/home_speakers/stanmore3/imgrc0101554713.jpg', 2, 0, 1850000000000003073, NULL UNION ALL
    SELECT 1850000000000050220, 'https://youget.pt/324357-large_default/coluna-portatil-marshall-emberton-ii-20w-preto.jpg', 0, 1, 1850000000000003074, NULL UNION ALL
    SELECT 1850000000000050221, 'https://audiodream-shop.me/wp-content/uploads/2023/05/marshall-emberton-ii-1.jpg', 1, 0, 1850000000000003074, NULL UNION ALL
    SELECT 1850000000000050222, 'https://image.anhducdigital.vn/di-dong/loa-di-dong/loa-marshall/marshall-emberton-ii/marshall-emberton-ii-06.jpg', 2, 0, 1850000000000003074, NULL UNION ALL
    SELECT 1850000000000050223, 'https://www.penboxshop.com/wp-content/uploads/2024/09/Marshall-acton-iii-brown-13.jpg', 0, 1, 1850000000000003075, NULL UNION ALL
    SELECT 1850000000000050224, 'https://marshall-official.ru/wp-content/uploads/2024/02/ACTON-III-black.jpg', 1, 0, 1850000000000003075, NULL UNION ALL
    SELECT 1850000000000050225, 'https://sm.pcmag.com/t/pcmag_au/review/m/marshall-a/marshall-acton-iii_w72q.3840.jpg', 2, 0, 1850000000000003075, NULL UNION ALL
    SELECT 1850000000000050226, 'https://www.marshallheadphones.com/dw/image/v2/BCQL_PRD/on/demandware.static/-/Sites-zs-master-catalog/default/dwf77539b0/images/marshall/speakers/kilburn-ii/black-brass/large/marshall-kilburn-ii-black-brass-02.png?sw=1120&sh=1120&sm=fit', 0, 1, 1850000000000003076, NULL UNION ALL
    SELECT 1850000000000050227, 'https://www.marshallheadphones.com/dw/image/v2/BCQL_PRD/on/demandware.static/-/Sites-zs-master-catalog/default/dwff98c465/images/marshall/speakers/kilburn-ii/black-brass/large/marshall-kilburn-ii-black-brass-04.png?sw=1120&sh=1120&sm=fit', 1, 0, 1850000000000003076, NULL UNION ALL
    SELECT 1850000000000050228, 'https://www.marshallheadphones.com/on/demandware.static/-/Sites-zs-master-catalog/default/dw1c415cf5/images/marshall/speakers/kilburn-ii/high-res/new-pos-marshall-kilburn-ii-black-02.png', 2, 0, 1850000000000003076, NULL UNION ALL
    SELECT 1850000000000050229, 'https://sm.pcmag.com/t/pcmag_me/review/s/sony-ult-f/sony-ult-field-1_t3bu.1920.jpg', 0, 1, 1850000000000003077, NULL UNION ALL
    SELECT 1850000000000050230, 'https://sony.scene7.com/is/image/sonyglobalsolutions/SRS-ULT10-Primary_image_black?$categorypdpnav$&fmt=png-alpha', 1, 0, 1850000000000003077, NULL UNION ALL
    SELECT 1850000000000050231, 'https://sony.scene7.com/is/image/sonyglobalsolutions/ult_field_1_2-1?$originalDimensions$&fmt=png-alpha', 2, 0, 1850000000000003077, NULL UNION ALL
    SELECT 1850000000000050232, 'https://sony.scene7.com/is/image/sonyglobalsolutions/Primary_image_1200-9?$categorypdpnav$&fmt=png-alpha', 0, 1, 1850000000000003078, NULL UNION ALL
    SELECT 1850000000000050233, 'https://api.priceinkenya.com/media/145460/conversions/SONY-SRS-XV800-original.webp', 1, 0, 1850000000000003078, NULL UNION ALL
    SELECT 1850000000000050234, 'https://fullspecs.net/images/products/5132_0_sony-srs-xv800-3d6550f3d2c8a39538483d5aaead9adb.jpg', 2, 0, 1850000000000003078, NULL UNION ALL
    SELECT 1850000000000050235, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-sound-outdoor/PC/super_high.png', 0, 1, 1850000000000003079, NULL UNION ALL
    SELECT 1850000000000050236, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-sound-outdoor/PC/4e8d114a8e83c049db128803d11ad9.jpg', 1, 0, 1850000000000003079, NULL UNION ALL
    SELECT 1850000000000050237, 'https://gadget.jagatreview.com/wp-content/uploads/2024/04/xiaomi-sound-outdoor.webp', 2, 0, 1850000000000003079, NULL UNION ALL
    SELECT 1850000000000050238, 'https://www.lg.com/content/dam/channel/wcms/pt/project_he/2024_audio_marketingcontent/2024-audio-marketing-comm--contents/xboom-go_xg7-digital-contents/feature/mobile/AV-XG7QBK-Mobile-01-KV.jpg', 0, 1, 1850000000000003080, NULL UNION ALL
    SELECT 1850000000000050239, 'https://www.lg.com/content/dam/channel/wcms/pt/project_he/2024_audio_marketingcontent/2024-audio-marketing-comm--contents/xboom-go_xg7-digital-contents/gallery/01-gallery/XG7QBK-Gallery-06.jpg/jcr:content/renditions/thum-1600x1062.jpeg', 1, 0, 1850000000000003080, NULL UNION ALL
    SELECT 1850000000000050240, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/l/g/lg_xboom_go_xg7qbk_2.png', 2, 0, 1850000000000003080, NULL UNION ALL
    SELECT 1850000000000050241, 'https://resource.logitech.com/w_1800,h_1800,c_limit,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/keyboards/mx-mechanical/split-update/mx-mechanical-keyboard-intro.jpg?v=1', 0, 1, 1850000000000003081, NULL UNION ALL
    SELECT 1850000000000050242, 'https://media.karousell.com/media/photos/products/2023/4/5/original_logitech_mx_mechanica_1680686736_c8197878', 1, 0, 1850000000000003081, NULL UNION ALL
    SELECT 1850000000000050243, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/MTA-52875933/logitech_logitech_mx_mechanical_mini_tactile_keyboard_wireless_bluetooth_backlit_full02_gnn1mkur.jpeg', 2, 0, 1850000000000003081, NULL UNION ALL
    SELECT 1850000000000050244, 'https://resource.logitech.com/w_1440,h_660,ar_24:11,c_fill,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/keyboards/mx-keys-s/logi-mx-keys-s-intro.jpg', 0, 1, 1850000000000003082, NULL UNION ALL
    SELECT 1850000000000050245, 'https://img.evetech.co.za/repository/ProductImages/logitech-mx-keys-s-wireless-keyboard-graphite-keyboards-1500px-v1.webp', 1, 0, 1850000000000003082, NULL UNION ALL
    SELECT 1850000000000050246, 'https://scale.coolshop-cdn.com/product-media.coolshop-cdn.com/23G4TB/748792cd9d63410890f8e159653e9d75.png/f/logitech-mx-keys-s-performance-combo-keyboard-and-mouse-set.png', 2, 0, 1850000000000003082, NULL UNION ALL
    SELECT 1850000000000050247, 'https://img.evetech.co.za/repository/ProductImages/logitech-g-pro-x-tkl-lightspeed-gaming-keyboard-1800px-v001.webp', 0, 1, 1850000000000003083, NULL UNION ALL
    SELECT 1850000000000050248, 'https://etrade.lt/cache/images/products/5/1991035/logitech-g-pro-x-tkl-lightspeed-tactile-nordisk-8-625x625_0.jpeg', 1, 0, 1850000000000003083, NULL UNION ALL
    SELECT 1850000000000050249, 'https://etrade.lt/cache/images/products/5/1991035/logitech-g-pro-x-tkl-lightspeed-tactile-nordisk-1-625x625_0.jpeg', 2, 0, 1850000000000003083, NULL UNION ALL
    SELECT 1850000000000050250, 'https://resource.logitech.com/content/dam/logitech/en/products/keyboards/pebble-keys-2-k380s/gallery/pebble-keys-2-k380s-top-tonal-graphite-gallery-us.png', 0, 1, 1850000000000003084, NULL UNION ALL
    SELECT 1850000000000050251, 'https://dimensiva.com/wp-content/uploads/edd/2024/04/pebble-keys-2-k380s-keyboard-by-logitech-1000x999.jpg', 1, 0, 1850000000000003084, NULL UNION ALL
    SELECT 1850000000000050252, 'https://nvs.tn-cdn.net/2023/09/ban-phim-logitech-pebble-keys-2-k380s.jpg', 2, 0, 1850000000000003084, NULL UNION ALL
    SELECT 1850000000000050253, 'https://h3v2h5f6.delivery.rocketcdn.me/wp-content/uploads/2024/08/test-razer-huntsman-v3-pro-tenkeyless-56-1536x1024.jpg', 0, 1, 1850000000000003085, NULL UNION ALL
    SELECT 1850000000000050254, 'https://assets2.razerzone.com/images/pnx.assets/f2ba430b48cc45a90075a905e0eac073/razer-huntsman-v3-pro-ogimage-1200x630-v2.webp', 1, 0, 1850000000000003085, NULL UNION ALL
    SELECT 1850000000000050255, 'https://www.notebookcheck-tr.com/fileadmin/_processed_/f/3/csm_RazerHuntsmanV3Pro8KHzPackaging50_be6e9f259d.jpg', 2, 0, 1850000000000003085, NULL UNION ALL
    SELECT 1850000000000050256, 'https://freshzofficial.com/wp-content/uploads/2023/08/Razer-BlackWidow-V4-75-1024x576.jpg', 0, 1, 1850000000000003086, NULL UNION ALL
    SELECT 1850000000000050257, 'https://azaudio.vn/wp-content/uploads/2025/02/razer-blackwidow-v4-75-phantom-green-edition-1.jpg', 1, 0, 1850000000000003086, NULL UNION ALL
    SELECT 1850000000000050258, 'https://product.hstatic.net/200000320233/product/75949_ban_phim_co_co_day_razer_blackwidow_v4_75_rgb_white_edition_3_b7ae097df5a942a6a5c891ed631b321a.jpg', 2, 0, 1850000000000003086, NULL UNION ALL
    SELECT 1850000000000050259, 'https://dlcdnwebimgs.asus.com/files/media/2C7F3DE4-F638-4ED3-8A25-83ABBBFF5F3F/v1/img/video/ROG-Azoth-Moonlight-White-Product-Video-thumbnail.jpg', 0, 1, 1850000000000003087, NULL UNION ALL
    SELECT 1850000000000050260, 'https://dlcdnwebimgs.asus.com/files/media/2C7F3DE4-F638-4ED3-8A25-83ABBBFF5F3F/v1/img/video/ROG-Azoth-product-video-thumbnail.jpg', 1, 0, 1850000000000003087, NULL UNION ALL
    SELECT 1850000000000050261, 'https://dlcdnwebimgs.asus.com/files/media/202605/e6c62112-0078-45c8-98d6-c8e4d6c4343e/v1/img/design/13.jpg', 2, 0, 1850000000000003087, NULL UNION ALL
    SELECT 1850000000000050262, 'https://dlcdnwebimgs.asus.com/files/media/3F98C626-65EF-4A7A-9EB4-8EFA04C0B6B3/v1/img/video/rog-strix-scope-ii-96-wireless-unboxing-video.jpg', 0, 1, 1850000000000003088, NULL UNION ALL
    SELECT 1850000000000050263, 'https://dlcdnwebimgs.asus.com/gain/9E1FA5D0-65AB-4188-84DE-A80058422939', 1, 0, 1850000000000003088, NULL UNION ALL
    SELECT 1850000000000050264, 'https://dlcdnwebimgs.asus.com/files/media/c7d69bcf-4b4a-46aa-8194-acf5919f55a0/v1/img/video/ROG-Scope-II-96-thumbnail.jpg', 2, 0, 1850000000000003088, NULL UNION ALL
    SELECT 1850000000000050265, 'https://down-my.img.susercontent.com/file/1e03ec3921693209a9d4c471f40ba0b9', 0, 1, 1850000000000003089, NULL UNION ALL
    SELECT 1850000000000050266, 'https://techwarehouse.co.th/media/d06c3b80456e2aaba1da8b26aa6fdb68.webp', 1, 0, 1850000000000003089, NULL UNION ALL
    SELECT 1850000000000050267, 'https://sm.pcmag.com/t/pcmag_gr/photo/default/hyper-x-alloy-origins-review_pe41.1920.jpg', 2, 0, 1850000000000003089, NULL UNION ALL
    SELECT 1850000000000050268, 'https://xiaomilaocai.vn/wp-content/uploads/2022/09/ban-phim-khong-day-MIIIW-Keyboard-Air-01.jpg', 0, 1, 1850000000000003090, NULL UNION ALL
    SELECT 1850000000000050269, 'https://portal.motionview.com.bd/ck_upload/414_Xiaomi_Jiuxun_60_in_1_Kit_Household_Hand_Toolbox_3.webp', 1, 0, 1850000000000003090, NULL UNION ALL
    SELECT 1850000000000050270, 'https://product.hstatic.net/200000547251/product/bo-dung-cu-sua-chua-gia-dung-da-nang-xiaomi-miiiw-2_d56f08efd89c41fa9ee6f97cd4be5634_master.jpg', 2, 0, 1850000000000003090, NULL
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 4: Ảnh cấp sản phẩm (1850000000000050271..1850000000000050360) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050271, 'https://resource.logitech.com/c_fill,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/mice/mx-master-3s/migration-assets-for-delorean-2025/gallery/mx-master-3s-top-view-graphite.png', 0, 1, 1850000000000003091, CAST(NULL AS UNSIGNED) UNION ALL
    SELECT 1850000000000050272, 'https://media.karousell.com/media/photos/products/2026/11/30/logitech_mx_master_3s_performa_1796049182_74ebd60c_progressive.jpg', 1, 0, 1850000000000003091, NULL UNION ALL
    SELECT 1850000000000050273, 'https://www.mld-service.eu/wp-content/uploads/2023/02/Logitech-MX-Master-3S-F02-1.jpg', 2, 0, 1850000000000003091, NULL UNION ALL
    SELECT 1850000000000050274, 'https://consumersave.co.nz/images/product/mouse-logitech-mx-anywhere-3s-graphite-bluetooth-pn910-006932.jpg', 0, 1, 1850000000000003092, NULL UNION ALL
    SELECT 1850000000000050275, 'https://content.jdc.co.th/api/media/public/28788eaf947b36a1edcab81e26a05c94/logitech-mx-anywhere-3s-for-business-910-006960.webp?v=640', 1, 0, 1850000000000003092, NULL UNION ALL
    SELECT 1850000000000050276, 'https://content.jdc.co.th/api/media/public/61da7b458fa32c6eec5fd7423b8557ec/logitech-mx-anywhere-3s-for-business-910-006960.webp', 2, 0, 1850000000000003092, NULL UNION ALL
    SELECT 1850000000000050277, 'https://techubme.com/wp-content/uploads/2024/07/logitech_Pro_X_Super_light_2.png', 0, 1, 1850000000000003093, NULL UNION ALL
    SELECT 1850000000000050278, 'https://resource.logitechg.com/d_transparent.gif/content/dam/gaming/en/products/pro-x-superlight-2/gallery-5-pro-x-superlight-2-gaming-mouse-magenta.png', 1, 0, 1850000000000003093, NULL UNION ALL
    SELECT 1850000000000050279, 'https://resource.logitechg.com/d_transparent.gif/content/dam/gaming/en/products/pro-x-superlight-2-dex/gallery/pro-x-superlight-2-dex-black-gallery-1.png', 2, 0, 1850000000000003093, NULL UNION ALL
    SELECT 1850000000000050280, 'https://content.jdc.co.th/api/media/public/e7afb02de092f4fe1a90c1f3617eb5b2/logitech-lift-for-business-910-006497.webp', 0, 1, 1850000000000003094, NULL UNION ALL
    SELECT 1850000000000050281, 'https://content.jdc.co.th/api/media/public/3381f5054f535d1e8ad3feed7c13fe1e/logitech-lift-for-business-910-006497.webp', 1, 0, 1850000000000003094, NULL UNION ALL
    SELECT 1850000000000050282, 'https://content.jdc.co.th/api/media/public/e9c9050da567318c94c6323953e73b44/logitech-lift-for-business-910-006497.webp', 2, 0, 1850000000000003094, NULL UNION ALL
    SELECT 1850000000000050283, 'https://www.overclockers.ua/peripheral/razer-viper-v3-pro/01-big-razer-viper-v3-pro.jpg', 0, 1, 1850000000000003095, NULL UNION ALL
    SELECT 1850000000000050284, 'https://tandoanh.vn/wp-content/uploads/2024/06/Razer-Viper-V3-Pro-H1.jpg', 1, 0, 1850000000000003095, NULL UNION ALL
    SELECT 1850000000000050285, 'https://www.overclockers.ua/peripheral/razer-viper-v3-pro/02-razer-viper-v3-pro.jpg', 2, 0, 1850000000000003095, NULL UNION ALL
    SELECT 1850000000000050286, 'https://uwbestekoop.nl/wp-content/uploads/2026/12/razer-deathadder-v3-pro-fortnite-edition-4773c01fdf-1024x701.jpg', 0, 1, 1850000000000003096, NULL UNION ALL
    SELECT 1850000000000050287, 'https://www.noxgaming.ca/wp-content/uploads/2026/12/razer-white-esports-keyboard-mouse-and-headset-bundle-huntsman-mini-deathadder-v3-pro-barracuda-x-03-600x600.webp', 1, 0, 1850000000000003096, NULL UNION ALL
    SELECT 1850000000000050288, 'https://i0.wp.com/tecsys.com.uy/wp-content/uploads/2026/11/Mouse_Razer_DeathAdder_V3_Ergon_mico_3.jpg?fit=1200%2C1200&ssl=1', 2, 0, 1850000000000003096, NULL UNION ALL
    SELECT 1850000000000050289, 'https://www.asus.com/media/global/SKU/90MP03K0-BRCA00/tu9sor24lx7vstgp.jpg', 0, 1, 1850000000000003097, NULL UNION ALL
    SELECT 1850000000000050290, 'https://dlcdnwebimgs.asus.com/files/media/E15AA0D3-A88E-4B0C-808E-480AF705AA2B/v1/img/more.jpg', 1, 0, 1850000000000003097, NULL UNION ALL
    SELECT 1850000000000050291, 'https://dlcdnwebimgs.asus.com/files/media/E15AA0D3-A88E-4B0C-808E-480AF705AA2B/v1/img/video/post-1.jpg', 2, 0, 1850000000000003097, NULL UNION ALL
    SELECT 1850000000000050292, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/a32d33da-ce56-4bda-aa7e-4feac910be40.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003098, NULL UNION ALL
    SELECT 1850000000000050293, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/538e0acf-b292-413c-afa4-22ee6c01035d.jpg;maxHeight=1920;maxWidth=900?format=webp', 1, 0, 1850000000000003098, NULL UNION ALL
    SELECT 1850000000000050294, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/e6082b16-d120-46f9-9e7c-09b564dce8c2.jpg;maxHeight=1920;maxWidth=900?format=webp', 2, 0, 1850000000000003098, NULL UNION ALL
    SELECT 1850000000000050295, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-dual-mode-wireless-mouse-2/pc/1919.jpg', 0, 1, 1850000000000003099, NULL UNION ALL
    SELECT 1850000000000050296, 'https://storage.irshad.az/products/94160/xiaomi-mi-dual-mode-wireless-mouse-silent-edition-white-3.jpg', 1, 0, 1850000000000003099, NULL UNION ALL
    SELECT 1850000000000050297, 'https://www.syntech.co.za/wp-content/uploads/2024/12/Xiaomi_BHR8849GL_wr_01a.jpg', 2, 0, 1850000000000003099, NULL UNION ALL
    SELECT 1850000000000050298, 'https://i.dell.com/sites/csimages/Video_Imagery/all/ms7421w-thumbnail.jpg', 0, 1, 1850000000000003100, NULL UNION ALL
    SELECT 1850000000000050299, 'https://i.dell.com/is/image/DellContent/content/dam/ss2/product-images/dell-client-products/peripherals/mouse/dell-premier-rechargable-ms7421-glacier-graphite/pdp/mouse-ms7421w-pdp-module-6.psd?qlt=95&fit=constrain%2c1&hei=400&wid=965&fmt=jpg', 1, 0, 1850000000000003100, NULL UNION ALL
    SELECT 1850000000000050300, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/_/c/_chuot-khong-day-bluetooth-dell-premier-rechargeable.png', 2, 0, 1850000000000003100, NULL UNION ALL
    SELECT 1850000000000050301, 'https://m.media-amazon.com/images/I/71Y+IhJ1vxL._AC_.jpg', 0, 1, 1850000000000003101, NULL UNION ALL
    SELECT 1850000000000050302, 'https://m.media-amazon.com/images/I/71n0KOE9zhL._AC_.jpg', 1, 0, 1850000000000003101, NULL UNION ALL
    SELECT 1850000000000050303, 'https://m.media-amazon.com/images/I/81yGt-oGTPL._AC_.jpg', 2, 0, 1850000000000003101, NULL UNION ALL
    SELECT 1850000000000050304, 'https://m.media-amazon.com/images/I/61ijE-prqQL._AC_SL1000_.jpg', 0, 1, 1850000000000003102, NULL UNION ALL
    SELECT 1850000000000050305, 'https://m.media-amazon.com/images/I/81tJzhSEJQL._AC_SL1500_.jpg', 1, 0, 1850000000000003102, NULL UNION ALL
    SELECT 1850000000000050306, 'https://m.media-amazon.com/images/I/815QEwCf2iL._AC_.jpg', 2, 0, 1850000000000003102, NULL UNION ALL
    SELECT 1850000000000050307, 'https://i.dell.com/sites/csimages/Video_Imagery/all/pseries-family-p2425h-video-thumb-update.png', 0, 1, 1850000000000003103, NULL UNION ALL
    SELECT 1850000000000050308, 'https://m.media-amazon.com/images/I/712npBXwO6L._AC_.jpg', 1, 0, 1850000000000003103, NULL UNION ALL
    SELECT 1850000000000050309, 'https://m.media-amazon.com/images/I/81r4H4+w+FL._SL1500_.jpg', 2, 0, 1850000000000003103, NULL UNION ALL
    SELECT 1850000000000050310, 'https://www.lg.com/content/dam/channel/wcms/mx/images/monitores/27gr95qe-b_awm_enms_mx_c/gallery/DZ-03.jpg', 0, 1, 1850000000000003104, NULL UNION ALL
    SELECT 1850000000000050311, 'https://www.lg.com/content/dam/channel/wcms/au/it-computing/ultragear-monitor/27gs95qe-feature-content/gallery/03-zoom/ultragear-27gs95qe-mobilezoom-09.jpg', 1, 0, 1850000000000003104, NULL UNION ALL
    SELECT 1850000000000050312, 'https://www.lg.com/content/dam/channel/wcms/au/it-computing/ultragear-monitor/27gs95qe-feature-content/gallery/03-zoom/ultragear-27gs95qe-mobilezoom-13.jpg', 2, 0, 1850000000000003104, NULL UNION ALL
    SELECT 1850000000000050313, 'https://product.hstatic.net/200000722513/product/lg_27up850k-w_gearvn_1d25f7eb3da4449595213189dc132899_master.jpg', 0, 1, 1850000000000003105, NULL UNION ALL
    SELECT 1850000000000050314, 'https://m.media-amazon.com/images/I/71Svha9Q81L._AC_.jpg', 1, 0, 1850000000000003105, NULL UNION ALL
    SELECT 1850000000000050315, 'https://m.media-amazon.com/images/I/714aVOYqLTL._AC_.jpg', 2, 0, 1850000000000003105, NULL UNION ALL
    SELECT 1850000000000050316, 'https://www.lg.com/content/dam/channel/wcms/br/images/monitores/34wr50qc-b_awzm_essp_br_c/34WR50QC-B-450.png', 0, 1, 1850000000000003106, NULL UNION ALL
    SELECT 1850000000000050317, 'https://www.lg.com/content/dam/channel/wcms/ca_en/images/monitors/34wr50qc-b_acc_enci_ca_en_c/450x450.jpg', 1, 0, 1850000000000003106, NULL UNION ALL
    SELECT 1850000000000050318, 'https://www.lg.com/content/dam/channel/wcms/in/monitors/ultrawide/34wr50qc/feature/ultrawide-34wr50qc-01-1-lg-ultrawide-monitor-curved-m.jpg', 2, 0, 1850000000000003106, NULL UNION ALL
    SELECT 1850000000000050319, 'https://dlcdnwebimgs.asus.com/files/media/96710c2a-7b6c-4994-a06a-47a4004df9c6/v1/img/spec/pd.png', 0, 1, 1850000000000003107, NULL UNION ALL
    SELECT 1850000000000050320, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/a7d772a4-3329-427c-aae2-a237fb7f6852.jpg;maxHeight=1920;maxWidth=900?format=webp', 1, 0, 1850000000000003107, NULL UNION ALL
    SELECT 1850000000000050321, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/b76c38b9-4441-4bed-a8b3-fe37f4af5f57.jpg;maxHeight=1920;maxWidth=900?format=webp', 2, 0, 1850000000000003107, NULL UNION ALL
    SELECT 1850000000000050322, 'https://dlcdnwebimgs.asus.com/gain/B8E7BBCF-30FF-49BE-AD29-7ED62B901E0A/w1000/h732', 0, 1, 1850000000000003108, NULL UNION ALL
    SELECT 1850000000000050323, 'https://dlcdnwebimgs.asus.com/files/media/48C96C7A-FC27-43E1-B6AC-5A52611F8BDC/v2/images/design-4-copy.webp', 1, 0, 1850000000000003108, NULL UNION ALL
    SELECT 1850000000000050324, 'https://dlcdnwebimgs.asus.com/files/media/48C96C7A-FC27-43E1-B6AC-5A52611F8BDC/v2/images/Seamless-Speed-and-Precision-p-2000.jpg', 2, 0, 1850000000000003108, NULL UNION ALL
    SELECT 1850000000000050325, 'https://img.global.news.samsung.com/au/wp-content/uploads/2023/02/OLED-G8_DL_1.png.jpg', 0, 1, 1850000000000003109, NULL UNION ALL
    SELECT 1850000000000050326, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/9cd745b3-5944-41a8-b1a4-94982fb74334.jpg;maxHeight=1920;maxWidth=900?format=webp', 1, 0, 1850000000000003109, NULL UNION ALL
    SELECT 1850000000000050327, 'https://m.media-amazon.com/images/I/71snTcxaQRL._AC_.jpg', 2, 0, 1850000000000003109, NULL UNION ALL
    SELECT 1850000000000050328, 'https://image-us.samsung.com/SamsungUS/home/computing/monitors/smart-monitors/06072024/ls32dm702unxgo/3_M70D_32inch_Product_03.jpg?$product-details-jpg$', 0, 1, 1850000000000003110, NULL UNION ALL
    SELECT 1850000000000050329, 'https://image-us.samsung.com/SamsungUS/home/computing/monitors/smart-monitors/06072024/ls32dm702unxgo/6_M70D_32inch_Feature_01.jpg?$product-details-jpg$', 1, 0, 1850000000000003110, NULL UNION ALL
    SELECT 1850000000000050330, 'https://cdn.tgdd.vn/Products/Images/5697/322517/Slider/vi-vn-samsung-m7-ls32bm700uexxv-32-inch-4k-slider-1.jpg', 2, 0, 1850000000000003110, NULL UNION ALL
    SELECT 1850000000000050331, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/108/MTA-179368128/xiaomi_monitor-xiaomi-27-g27qi-2k-gaming-qhd-180hz-1ms_full01.jpg', 0, 1, 1850000000000003111, NULL UNION ALL
    SELECT 1850000000000050332, 'https://mivietnam.vn/wp-content/uploads/2025/09/mivietnam-man-hinh-xiaomi-gaming-G27QI-27-inch-00-1.jpg', 1, 0, 1850000000000003111, NULL UNION ALL
    SELECT 1850000000000050333, 'https://www.syntech.co.za/wp-content/uploads/2026/03/ELA6556EU_Xiaomi-G27Qi-27″-2K-QHD-200Hz-Fast-IPS-Gaming-Monitor_01.jpeg', 2, 0, 1850000000000003111, NULL UNION ALL
    SELECT 1850000000000050334, 'https://media.karousell.com/media/photos/products/2023/7/9/lenovo_27_inch_think_vision_p2_1688914362_ba2129a9_progressive.jpg', 0, 1, 1850000000000003112, NULL UNION ALL
    SELECT 1850000000000050335, 'https://catalog.cdn.bixoto.com/assets/fr/S55166965/images/0c485caa0b46/fd282c9e-b-grade-item-bgradeitem-lenovo-thinkvision-p27h-30-p27h30-led-monitor-ledmonitor-63a1gat1eu-oem-63a1gat1eu-ean-0196379715147-4.jpg?class=s700', 1, 0, 1850000000000003112, NULL UNION ALL
    SELECT 1850000000000050336, 'https://static.lenovo.com/mea/campaign/newmonitors/images/p-series/P27h-30/P27h-30-500-6.png', 2, 0, 1850000000000003112, NULL UNION ALL
    SELECT 1850000000000050337, 'https://www.apple.com/newsroom/images/2024/09/introducing-apple-watch-series-10/article/Apple-Watch-Series-10-lineup-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003113, NULL UNION ALL
    SELECT 1850000000000050338, 'https://www.apple.com/newsroom/images/2024/09/introducing-apple-watch-series-10/article/Apple-Watch-Series-10-aluminum-jet-black-240909_inline.jpg.large_2x.jpg', 1, 0, 1850000000000003113, NULL UNION ALL
    SELECT 1850000000000050339, 'https://www.apple.com/newsroom/images/2024/09/introducing-apple-watch-series-10/article/Apple-Watch-Series-10-titanium-gold-240909_inline.jpg.large_2x.jpg', 2, 0, 1850000000000003113, NULL UNION ALL
    SELECT 1850000000000050340, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-apple-watch-ultra-2/article/Apple-Watch-Ultra-2-Trail-Loop-orange-beige-230912_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003114, NULL UNION ALL
    SELECT 1850000000000050341, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-apple-watch-ultra-2/article/Apple-Watch-Ultra-2-hero-230912_Full-Bleed-Image.jpg.large_2x.jpg', 1, 0, 1850000000000003114, NULL UNION ALL
    SELECT 1850000000000050342, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-apple-watch-ultra-2/article/Apple-Watch-Ultra-2-Modular-Ultra-watch-face-230912_inline.jpg.large_2x.jpg', 2, 0, 1850000000000003114, NULL UNION ALL
    SELECT 1850000000000050343, 'https://cdsassets.apple.com/live/SZLF0YNV/images/sp/111853_apple-watch-se-2nd-gen.png', 0, 1, 1850000000000003115, NULL UNION ALL
    SELECT 1850000000000050344, 'https://www.apple.com/newsroom/images/product/watch/standard/Apple-Watch-SE-back-aluminum-stardust-220907_inline.jpg.large_2x.jpg', 1, 0, 1850000000000003115, NULL UNION ALL
    SELECT 1850000000000050345, 'https://www.apple.com/newsroom/images/product/watch/lifestyle/Apple-Watch-SE-aluminum-midnight-220907_inline.jpg.large_2x.jpg', 2, 0, 1850000000000003115, NULL UNION ALL
    SELECT 1850000000000050346, 'https://image-us.samsung.com/us/galaxy-watch7/gallery/SCOMB6Q6-59-SM-L310_002_Front2_Green-1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003116, NULL UNION ALL
    SELECT 1850000000000050347, 'https://image-us.samsung.com/us/galaxy-watch7/gallery/07022024/SCOMB6Q6-481-Galaxy-Watch7_Product-KV_2P_RGB-800x600.jpg?$product-details-jpg$', 1, 0, 1850000000000003116, NULL UNION ALL
    SELECT 1850000000000050348, 'https://support-cn.samsung.com.cn/campaign/event/psg/2024/preorder/q6b6/images/pc/product-watch7-pc.jpg', 2, 0, 1850000000000003116, NULL UNION ALL
    SELECT 1850000000000050349, 'https://image-us.samsung.com/us/galaxy-watch-ultra/buy-spa/gallery-images/Galaxy-Watch-Ultra_Main-Product-KV_2P-Gallery-800x600.jpg?$product-details-jpg$', 0, 1, 1850000000000003117, NULL UNION ALL
    SELECT 1850000000000050350, 'https://images.samsung.com/uk/galaxy-watch-ultra/feature/galaxy-watch-ultra-catch-the-highlights-battery-endframe-pc.jpg', 1, 0, 1850000000000003117, NULL UNION ALL
    SELECT 1850000000000050351, 'https://images.samsung.com/uk/galaxy-watch-ultra/feature/galaxy-watch-ultra-kv-pc.jpg', 2, 0, 1850000000000003117, NULL UNION ALL
    SELECT 1850000000000050352, 'https://sukoharjonews.com/wp-content/uploads/2024/02/27-xiaomi-watch-s3.jpg', 0, 1, 1850000000000003118, NULL UNION ALL
    SELECT 1850000000000050353, 'https://phandroid.com/wp-content/uploads/2024/02/xiaomi-watch-s3-1600x800.png', 1, 0, 1850000000000003118, NULL UNION ALL
    SELECT 1850000000000050354, 'https://media.karousell.com/media/photos/products/2026/11/29/xiaomi_watch_s3_1795956719_0c1b842b_progressive.jpg', 2, 0, 1850000000000003118, NULL UNION ALL
    SELECT 1850000000000050355, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-watch-2/PC/xiaomi-watch2-loukong.png', 0, 1, 1850000000000003119, NULL UNION ALL
    SELECT 1850000000000050356, 'https://cdn11.dienmaycholon.vn/filewebdmclnew/DMCL21/Picture/Apro/Apro_product_34314/xiaomi-watch-2_main_961.png', 1, 0, 1850000000000003119, NULL UNION ALL
    SELECT 1850000000000050357, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-watch-2/PC/wearOs_pc.png', 2, 0, 1850000000000003119, NULL UNION ALL
    SELECT 1850000000000050358, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/admin-image/wearables/watch-gt5-pro/list/list-46mm-black.png', 0, 1, 1850000000000003120, NULL UNION ALL
    SELECT 1850000000000050359, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/wearables/watch-gt5-pro/images/switch/huawei-watch-gt-5-pro-42mm-classic-edition-front-3-2x.png', 1, 0, 1850000000000003120, NULL UNION ALL
    SELECT 1850000000000050360, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/wearables/watch-gt5-pro/img-0910/switch/huawei-watch-gt-5-pro-42mm-sports-edition-front-2-2x.jpg', 2, 0, 1850000000000003120, NULL
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 5: Ảnh cấp sản phẩm (1850000000000050361..1850000000000050450) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050361, 'https://africagaming.ma/wp-content/uploads/2026/05/webcam-logitech-mx-brio-4k-ultra-hd-960-001559.webp', 0, 1, 1850000000000003121, CAST(NULL AS UNSIGNED) UNION ALL
    SELECT 1850000000000050362, 'https://logitech.onlinesalestore.pk/cdn/shop/files/mx-brio-3qtr-front-left-close-graphite-gallery.png?v=1721989778', 1, 0, 1850000000000003121, NULL UNION ALL
    SELECT 1850000000000050363, 'https://resource.logitech.com/e_trim/w_544,h_544,ar_1,c_fill,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/webcams/mx-brio/buy/migration-assets-for-delorean-2025/gallery/close-up-mx-brio-mount-on-monitor-graphite.png', 2, 0, 1850000000000003121, NULL UNION ALL
    SELECT 1850000000000050364, 'https://s3-ap-southeast-2.amazonaws.com/wc-prod-pim/JPEG_1000x1000/LOBRIO500G_F_logitech_brio_500_webcam_grey.jpg', 0, 1, 1850000000000003122, NULL UNION ALL
    SELECT 1850000000000050365, 'https://content.jdc.co.th/api/media/public/92a8f5751a0632a7b17681e85314ad20/logitech.webp', 1, 0, 1850000000000003122, NULL UNION ALL
    SELECT 1850000000000050366, 'https://s3-ap-southeast-2.amazonaws.com/wc-prod-pim/JPEG_1000x1000/LOBRIO500G_C_logitech_brio_500_webcam_grey.jpg', 2, 0, 1850000000000003122, NULL UNION ALL
    SELECT 1850000000000050367, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/108/MTA-53569278/logitech_logitech_webcam_c922_pro_stream_full01_d6ywzjnv.jpg', 0, 1, 1850000000000003123, NULL UNION ALL
    SELECT 1850000000000050368, 'https://resource.logitech.com/w_900,h_900,c_limit,q_auto,f_auto,dpr_1.0/content/dam/logitech/en/products/webcams/c922/gallery/c922-gallery-2.png?v=1', 1, 0, 1850000000000003123, NULL UNION ALL
    SELECT 1850000000000050369, 'https://5.imimg.com/data5/SELLER/Default/2023/5/307238858/MT/GG/JQ/186011026/logitech-c922-pro-stream-full-1627107174-6790c32a-1000x1000.jpg', 2, 0, 1850000000000003123, NULL UNION ALL
    SELECT 1850000000000050370, 'https://assets2.razerzone.com/images/pnx.assets/4e201a3d1c57d7a7e403fcb587349276/razer-kiyo-pro-ultra-ogimage_1200x630.jpg', 0, 1, 1850000000000003124, NULL UNION ALL
    SELECT 1850000000000050371, 'https://fariareviews.com/wp-content/uploads/2026/05/razer-kiyo-pro-ultra-faria-card-2026-ca17e3f4-f9b9-4fa4-ae33-1bd635bb0240-faria-webp-q82.webp', 1, 0, 1850000000000003124, NULL UNION ALL
    SELECT 1850000000000050372, 'https://www.smartworld.it/images/2023/05/23/razer-kiyo-pro-ultra-foto---4_w1200.jpg', 2, 0, 1850000000000003124, NULL UNION ALL
    SELECT 1850000000000050373, 'https://assets2.razerzone.com/images/og-image/razer-kiyo-x-og-image.png', 0, 1, 1850000000000003125, NULL UNION ALL
    SELECT 1850000000000050374, 'https://techarc.pk/wp-content/uploads/2024/05/Razer-Kiyo-X-Full-HD-Streaming-Webcam-1.webp', 1, 0, 1850000000000003125, NULL UNION ALL
    SELECT 1850000000000050375, 'https://media.karousell.com/media/photos/products/2023/11/17/razer_kiyo_x_usb_full_hd_strea_1700194493_73cd101e_progressive.jpg', 2, 0, 1850000000000003125, NULL UNION ALL
    SELECT 1850000000000050376, 'https://bizweb.dktcdn.net/100/329/122/products/webcam-may-tinh-dell-ultrasharp-4k-wb7022-1.jpg?v=1669023330800', 0, 1, 1850000000000003126, NULL UNION ALL
    SELECT 1850000000000050377, 'https://bizweb.dktcdn.net/thumb/1024x1024/100/329/122/products/webcam-may-tinh-dell-ultrasharp-4k-wb7022-5be3f5f2-1105-4b18-9362-70ff76904ec9.jpg?v=1669023330800', 1, 0, 1850000000000003126, NULL UNION ALL
    SELECT 1850000000000050378, 'https://bizweb.dktcdn.net/100/329/122/files/webcam-may-tinh-dell-ultrasharp-4k-wb7022-5-nd.jpg?v=1669017235439', 2, 0, 1850000000000003126, NULL UNION ALL
    SELECT 1850000000000050379, 'https://pecsipc.hu/files/uploads/2025/02/logitech-yeti-gx-rgb-gaming-microphone-black_1.jpg', 0, 1, 1850000000000003127, NULL UNION ALL
    SELECT 1850000000000050380, 'https://neutrino.ba/wp-content/uploads/2026/08/41117-Logitech-Mikrofon-Yeti-Orb-RGB-White-2.webp', 1, 0, 1850000000000003127, NULL UNION ALL
    SELECT 1850000000000050381, 'https://www.logitech-mexico.com/wp-content/uploads/2024/05/YETI-GX.png', 2, 0, 1850000000000003127, NULL UNION ALL
    SELECT 1850000000000050382, 'https://resource.logitechg.com/d_transparent.gif/content/dam/gaming/en/products/streaming-gear/yeti-premium-usb-microphone/gallery/yeti-microphones-front-view-midnight-blue.png', 0, 1, 1850000000000003128, NULL UNION ALL
    SELECT 1850000000000050383, 'https://logitech.uz/_next/image?url=https%3A%2F%2Fapi.logitech.uz%2Fmedia%2Fproducts%2Ff3daf340-07bf-475f-832d-29f7aa630f0e.webp&w=750&q=75', 1, 0, 1850000000000003128, NULL UNION ALL
    SELECT 1850000000000050384, 'https://images.ctfassets.net/74ch1hskxran/1qLslewaAsMvplvXWPMerx/ec390d746ed4c8df97c7d5d8b9514d41/Logitech_Blue_Yeti_USB_Microphone__2_.jpg', 2, 0, 1850000000000003128, NULL UNION ALL
    SELECT 1850000000000050385, 'https://m.media-amazon.com/images/I/61dQJkzRopL.jpg', 0, 1, 1850000000000003129, NULL UNION ALL
    SELECT 1850000000000050386, 'https://hyperx.pk/wp-content/uploads/2023/02/hyperx_quadcast_s_1_front-800x800.jpg', 1, 0, 1850000000000003129, NULL UNION ALL
    SELECT 1850000000000050387, 'https://mygear.io.vn/media/product/445-thi---t-b----thu---m-hp-hyperx-quadcast-s-rgb.jpg', 2, 0, 1850000000000003129, NULL UNION ALL
    SELECT 1850000000000050388, 'https://ecommerce.datablitz.com.ph/cdn/shop/files/Template_b7881f30-6997-4a4c-b4a9-4460af0b7db8_1024x.jpg?v=1796002503', 0, 1, 1850000000000003130, NULL UNION ALL
    SELECT 1850000000000050389, 'https://ecommerce.datablitz.com.ph/cdn/shop/files/kf-4-hyperx-solocast-2-pro-gaming-usb-condenser-microphone_f9236a4a-c0b7-41a7-8655-644fbd7603a1_1024x.jpg?v=1796002503', 1, 0, 1850000000000003130, NULL UNION ALL
    SELECT 1850000000000050390, 'https://ecommerce.datablitz.com.ph/cdn/shop/files/kf-7-hyperx-solocast-2-pro-gaming-usb-condenser-microphone_18852aa3-d578-465d-975a-a5ea9a4e75a0_1024x.jpg?v=1796002503', 2, 0, 1850000000000003130, NULL UNION ALL
    SELECT 1850000000000050391, 'https://gamer.com.uy/uploads/images/auto/microfono-razer-seiren-v3-chroma-rgb-usb-blanco-3-1e86e2b971.webp', 0, 1, 1850000000000003131, NULL UNION ALL
    SELECT 1850000000000050392, 'https://gamer.com.uy/uploads/images/auto/microfono-razer-seiren-v3-chroma-32-bit-dsp-rgb-usb-2-d08c144a3c.webp', 1, 0, 1850000000000003131, NULL UNION ALL
    SELECT 1850000000000050393, 'https://gamer.com.uy/uploads/images/auto/microfono-razer-seiren-v3-chroma-rgb-usb-blanco-1-f990d55b9b.webp', 2, 0, 1850000000000003131, NULL UNION ALL
    SELECT 1850000000000050394, 'https://xn--p9j1ayd.net/wp-content/uploads/2016/10/SONY-PCV80U-ECM-PCV80U-top-min.jpg', 0, 1, 1850000000000003132, NULL UNION ALL
    SELECT 1850000000000050395, 'https://resvg.frievea.workers.dev/?n=Sony+ECM-PCV80U&t=p&r=3.5,0.3,0.8,0.8,0.7,0.9&l=en', 1, 0, 1850000000000003132, NULL UNION ALL
    SELECT 1850000000000050396, 'https://www.sony.jp/products/picture/ECM-PCV80U.jpg', 2, 0, 1850000000000003132, NULL UNION ALL
    SELECT 1850000000000050397, 'https://img.global.news.samsung.com/vn/wp-content/uploads/2024/01/T7-Shield_main2_F-1000x556.jpg', 0, 1, 1850000000000003133, NULL UNION ALL
    SELECT 1850000000000050398, 'https://dongknows.com/wp-content/uploads/Samsung-T7-Shield-4TB-Box.jpg', 1, 0, 1850000000000003133, NULL UNION ALL
    SELECT 1850000000000050399, 'https://smart1ech.com/wp-content/uploads/2023/10/1x1_1200x1200_highres-samsung-t7-shield-4tb-ssd.jpg', 2, 0, 1850000000000003133, NULL UNION ALL
    SELECT 1850000000000050400, 'https://m.media-amazon.com/images/I/71EESd1deTL._AC_SL1500_.jpg', 0, 1, 1850000000000003134, NULL UNION ALL
    SELECT 1850000000000050401, 'https://www.servethehome.com/wp-content/uploads/2025/05/Samsung-T9-3-800x450.jpg', 1, 0, 1850000000000003134, NULL UNION ALL
    SELECT 1850000000000050402, 'https://techaeris.com/wp-content/uploads/2023/10/Samsung-T9-portable-SSD-whats-in-the-box.jpg', 2, 0, 1850000000000003134, NULL UNION ALL
    SELECT 1850000000000050403, 'https://img.global.news.samsung.com/in/wp-content/uploads/2020/01/PSSD_T7_KV_LR.jpg', 0, 1, 1850000000000003135, NULL UNION ALL
    SELECT 1850000000000050404, 'https://m.media-amazon.com/images/I/91eUq8LtTDL._AC_.jpg', 1, 0, 1850000000000003135, NULL UNION ALL
    SELECT 1850000000000050405, 'https://product.hstatic.net/200000320233/product/upload_6637d7d33111423db6e0538cf5bbacbb_1024x1024.jpg', 2, 0, 1850000000000003135, NULL UNION ALL
    SELECT 1850000000000050406, 'https://basic-tutorials.com/wp-content/uploads/2021/06/SanDisk-Extreme-Portable-SSD-V2-Titelbild.jpg', 0, 1, 1850000000000003136, NULL UNION ALL
    SELECT 1850000000000050407, 'https://cdn.idealo.com/folder/Product/201030/1/201030165/s1_produktbild_gross/sandisk-extreme-portable-ssd-v2.jpg', 1, 0, 1850000000000003136, NULL UNION ALL
    SELECT 1850000000000050408, 'https://cdn.idealo.com/folder/Product/200712/1/200712160/s1_produktbild_gross/sandisk-extreme-portable-ssd-v2-1tb-g25-schwarz.jpg', 2, 0, 1850000000000003136, NULL UNION ALL
    SELECT 1850000000000050409, 'https://phototrend.fr/wp-content/uploads/2021/05/test-phototrend-sandisk-extreme-pro-portable-ssd-v2_10.jpg', 0, 1, 1850000000000003137, NULL UNION ALL
    SELECT 1850000000000050410, 'https://www.hwcooling.net/wp-content/uploads/2021/05/sandisk-extreme-pro-portable-ssd-2020-0.jpg', 1, 0, 1850000000000003137, NULL UNION ALL
    SELECT 1850000000000050411, 'https://cdn.thepcenthusiast.com/wp-content/uploads/2021/03/sandisk-extreme-pro-and-non-pro-portable-ssd-v2-review.jpg', 2, 0, 1850000000000003137, NULL UNION ALL
    SELECT 1850000000000050412, 'https://basic-tutorials.de/wp-content/uploads/2023/08/Kingston-XS1000-Titelbild.jpg', 0, 1, 1850000000000003138, NULL UNION ALL
    SELECT 1850000000000050413, 'https://tpucdn.com/review/kingston-xs1000/images/title.jpg', 1, 0, 1850000000000003138, NULL UNION ALL
    SELECT 1850000000000050414, 'https://product.hstatic.net/200000420363/product/ssd-kingston-xs1000-kingstonvietnam.vn-4_89f51c4406cf4b2abe27b3260d4b4b19_master.jpeg', 2, 0, 1850000000000003138, NULL UNION ALL
    SELECT 1850000000000050415, 'https://nvs.tn-cdn.net/2025/05/ssd-di-dong-kingston-xs2000-4tb-2.jpg', 0, 1, 1850000000000003139, NULL UNION ALL
    SELECT 1850000000000050416, 'https://img.datacomp.sk/kingston-xs2000-1tb-obrazok-3-big_ies14077597.jpg', 1, 0, 1850000000000003139, NULL UNION ALL
    SELECT 1850000000000050417, 'https://lagihitech.vn/wp-content/uploads/2024/04/o-cung-di-dong-ssd-kingston-xs2000-4tb-SXS20004000G-USB-3.2-GEN-2X2-2000MBs-h3.png', 2, 0, 1850000000000003139, NULL UNION ALL
    SELECT 1850000000000050418, 'https://dlcdnwebimgs.asus.com/files/media/e440bee6-d4a6-401f-8f6c-70e062fac3df/V1/img/kv-main.png', 0, 1, 1850000000000003140, NULL UNION ALL
    SELECT 1850000000000050419, 'https://press.asus.com/assets/w_1200,h_630/99ead9ef-d382-4d59-a298-0fcaaf6aa121/20230608104842222_s.jpg', 1, 0, 1850000000000003140, NULL UNION ALL
    SELECT 1850000000000050420, 'https://dlcdnwebimgs.asus.com/files/media/e440bee6-d4a6-401f-8f6c-70e062fac3df/V1/img/compatibility-main.jpg', 2, 0, 1850000000000003140, NULL UNION ALL
    SELECT 1850000000000050421, 'https://vasilperu.com/wp-content/uploads/2026/11/Sandisk-MicroSDXC-1TB.jpg', 0, 1, 1850000000000003141, NULL UNION ALL
    SELECT 1850000000000050422, 'https://www.imediastores.com/wp-content/uploads/2022/11/SanDisk-Extreme-PRO-256GB-microSDXC-UHS-I-Card-With-Adapter-17090MBs-56.jpg', 1, 0, 1850000000000003141, NULL UNION ALL
    SELECT 1850000000000050423, 'https://inspire.com.cy/wp-content/uploads/2022/08/sandisk-microsdxc-extreme-pro-v30-a2-u3-4k-200mb-or-s-128gb-sdsqxcd-128g-2.jpg', 2, 0, 1850000000000003141, NULL UNION ALL
    SELECT 1850000000000050424, 'https://cdn.idealo.com/folder/Product/202042/5/202042539/s1_produktbild_gross/sandisk-extreme-pro-uhs-i-v30-200-mb-s-sdxc-256gb.jpg', 0, 1, 1850000000000003142, NULL UNION ALL
    SELECT 1850000000000050425, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/t/h/the-nho-sdxc-sandisk-128gb-extreme-pro-uhs-ii-v90-fifa-world-cup-2026_3_.png', 1, 0, 1850000000000003142, NULL UNION ALL
    SELECT 1850000000000050426, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/t/h/the-nho-sdxc-sandisk-128gb-extreme-pro-uhs-ii-v90-fifa-world-cup-2026_5_.png', 2, 0, 1850000000000003142, NULL UNION ALL
    SELECT 1850000000000050427, 'https://m.media-amazon.com/images/I/61UjpumuDYL.jpg', 0, 1, 1850000000000003143, NULL UNION ALL
    SELECT 1850000000000050428, 'https://bizweb.dktcdn.net/100/329/122/products/the-nho-microsdxc-samsung-pro-plus-u3-a2-256gb-160mb-s-mb-md256ka-04.jpg?v=1735232639340', 1, 0, 1850000000000003143, NULL UNION ALL
    SELECT 1850000000000050429, 'https://bizweb.dktcdn.net/thumb/1024x1024/100/011/713/products/ntc-289b4b7e-766e-4e8e-a040-05378a05a64e.jpg?v=1662633561823', 2, 0, 1850000000000003143, NULL UNION ALL
    SELECT 1850000000000050430, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/t/h/the-nho-sd-samsung-pro-ultimate-full-size-sdxc-64gb_3_.png', 0, 1, 1850000000000003144, NULL UNION ALL
    SELECT 1850000000000050431, 'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:0/q:100/plain/https://cellphones.com.vn/media/wysiwyg/phu-kien/the-nho/512GB/Samsung/the-nho-sd-samsung-pro-ultimate-full-size-sdxc-512gb-1.jpg', 1, 0, 1850000000000003144, NULL UNION ALL
    SELECT 1850000000000050432, 'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:0/q:100/plain/https://cellphones.com.vn/media/wysiwyg/phu-kien/the-nho/64GB/Samsung/the-nho-sd-samsung-pro-ultimate-full-size-sdxc-64gb-2.png', 2, 0, 1850000000000003144, NULL UNION ALL
    SELECT 1850000000000050433, 'https://m.media-amazon.com/images/I/71meAGmOcYL._AC_.jpg', 0, 1, 1850000000000003145, NULL UNION ALL
    SELECT 1850000000000050434, 'https://m.media-amazon.com/images/I/81p6yWkG7WL._AC_.jpg', 1, 0, 1850000000000003145, NULL UNION ALL
    SELECT 1850000000000050435, 'https://m.media-amazon.com/images/S/aplus-media-library-service-media/c34e39ce-b52b-42bc-aa1a-174394cb61d2.__CR0,0,970,600_PT0_SX970_V1___.jpg', 2, 0, 1850000000000003145, NULL UNION ALL
    SELECT 1850000000000050436, 'https://s3-ap-southeast-1.amazonaws.com/media.cameralk.com/7300/Sony-64GB-SF-G-Tough-Series-UHS-II-SDXC-Memory-Card5.jpg', 0, 1, 1850000000000003146, NULL UNION ALL
    SELECT 1850000000000050437, 'https://images.price.tools/images/sony-128gb-sf-g-tough-series-l-vqSRLXAP1.jpg', 1, 0, 1850000000000003146, NULL UNION ALL
    SELECT 1850000000000050438, 'https://cdn.vjshop.vn/phu-kien-nhiep-anh/the-nho/the-sd/the-nho-sony-sdxc-128gb-sf-g-series-tough-uhs-ii/sony-sdxc-128gb-sf-g-series-tough-uhs-ii-3.jpg', 2, 0, 1850000000000003146, NULL UNION ALL
    SELECT 1850000000000050439, 'https://www.nexus.com.bd/images/detailed/35/TP-Link_Archer_BE550_BE9300_Tri-Band_WiFi_7_Router.jpg', 0, 1, 1850000000000003147, NULL UNION ALL
    SELECT 1850000000000050440, 'https://static.tp-link.com/upload/image-line/Archer_BE550_US_2.0_09_normal_20241202064315e.jpg', 1, 0, 1850000000000003147, NULL UNION ALL
    SELECT 1850000000000050441, 'https://static.tp-link.com/upload/image-line/02_large_20230719055450r.jpg', 2, 0, 1850000000000003147, NULL UNION ALL
    SELECT 1850000000000050442, 'https://static.tp-link.com/Archer_AX73(US)1.0_B_RGB_normal_1598425230023y.jpg', 0, 1, 1850000000000003148, NULL UNION ALL
    SELECT 1850000000000050443, 'https://static.tp-link.com/product_02_large_1605581295125i.jpg', 1, 0, 1850000000000003148, NULL UNION ALL
    SELECT 1850000000000050444, 'https://images.khmer24.co/24-03-23/76763-tp-link-archer-ax73-ax5400-dual-band-gigabit-wi-fi-6-router-1711163101-62597563-m.jpg', 2, 0, 1850000000000003148, NULL UNION ALL
    SELECT 1850000000000050445, 'https://static.tp-link.com/upload/image-line/Overview_Archer_AX55_06_large_20210816012711l.jpg', 0, 1, 1850000000000003149, NULL UNION ALL
    SELECT 1850000000000050446, 'https://static.tp-link.com/Archer-AX50_08_large_1616740714607o.jpg', 1, 0, 1850000000000003149, NULL UNION ALL
    SELECT 1850000000000050447, 'https://static.tp-link.com/upload/image-line/Overview_Archer_AX55_04_normal_20210816012639r.jpg', 2, 0, 1850000000000003149, NULL UNION ALL
    SELECT 1850000000000050448, 'https://dlcdnwebimgs.asus.com/files/media/4fba8a09-2cfa-430f-a4ba-3078b8322fd9/V2/img/pc/2-router.png', 0, 1, 1850000000000003150, NULL UNION ALL
    SELECT 1850000000000050449, 'https://uk.store.asus.com/media/catalog/product/r/t/rt-ax86u_pro.jpg?width=265&height=265&store=en_UK&image-type=image', 1, 0, 1850000000000003150, NULL UNION ALL
    SELECT 1850000000000050450, 'https://dlcdnwebimgs.asus.com/files/media/4fba8a09-2cfa-430f-a4ba-3078b8322fd9/V2/img/pc/BG-1.jpg', 2, 0, 1850000000000003150, NULL
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 6: Ảnh cấp sản phẩm (1850000000000050451..1850000000000050540) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050451, 'https://press.asus.com/assets/w_1920,h_1080/0e730a58-3f92-4f40-b319-efdb20555765/BE88U_TwoSide_0001.png', 0, 1, 1850000000000003151, CAST(NULL AS UNSIGNED) UNION ALL
    SELECT 1850000000000050452, 'https://dlcdnwebimgs.asus.com/files/media/ab3defc4-6c6d-424c-b939-ee832ba6aa8e/v1/img/performance/rt-be88u.png', 1, 0, 1850000000000003151, NULL UNION ALL
    SELECT 1850000000000050453, 'https://dlcdnwebimgs.asus.com/files/media/ab3defc4-6c6d-424c-b939-ee832ba6aa8e/v1/img/wifi7/rt-be88u.png', 2, 0, 1850000000000003151, NULL UNION ALL
    SELECT 1850000000000050454, 'https://owp.klarna.com/product/640x640/3136243728/Netgear-Nighthawk-RS300-BE9300.jpg', 0, 1, 1850000000000003152, NULL UNION ALL
    SELECT 1850000000000050455, 'https://dongknows.com/wp-content/uploads/The-Netgear-Nighthawk-RS300-comes-in-a-small-packaging.jpg', 1, 0, 1850000000000003152, NULL UNION ALL
    SELECT 1850000000000050456, 'https://www.netgear.com/hub/wp-content/uploads/2025/02/rs300-router-featured-new.jpg', 2, 0, 1850000000000003152, NULL UNION ALL
    SELECT 1850000000000050457, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-158220832/netgear_nighthawk_rax50_ax5400_6-stream_dual-band_wifi_6_router_full01_fx981sia.jpg', 0, 1, 1850000000000003153, NULL UNION ALL
    SELECT 1850000000000050458, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-158220832/netgear_nighthawk_rax50_ax5400_6-stream_dual-band_wifi_6_router_full03_sr2u0fg3.jpg', 1, 0, 1850000000000003153, NULL UNION ALL
    SELECT 1850000000000050459, 'https://www.computervillage.com.bd/image/cache/catalog/uploads/products/photos/item_Netgear-Nighthawk-RAX50-AX5400-Wi-Fi-6-Router-BD-price-__1651904804-550x550.jpeg', 2, 0, 1850000000000003153, NULL UNION ALL
    SELECT 1850000000000050460, 'https://media-cdn.bnn.in.th/402866/xiaomi-router-ax3000t-white-1.jpg', 0, 1, 1850000000000003154, NULL UNION ALL
    SELECT 1850000000000050461, 'https://www.vopmart.com/media/wysiwyg/Xiaomi/xiaomi-router-ax3000t-reviews-03.jpg', 1, 0, 1850000000000003154, NULL UNION ALL
    SELECT 1850000000000050462, 'https://www.vopmart.com/media/wysiwyg/Xiaomi/xiaomi-router-ax3000t-reviews-01.jpg', 2, 0, 1850000000000003154, NULL UNION ALL
    SELECT 1850000000000050463, 'https://rxtx.com.au/wp-content/uploads/2024/04/Tp-Link-Deco-XE75-Pro.png', 0, 1, 1850000000000003155, NULL UNION ALL
    SELECT 1850000000000050464, 'https://www.discomp.cz/tp-link-deco-xe75-pro-3-pack-mesh-wi-fi-6e-system-3-pack-big_ies4374488.jpg', 1, 0, 1850000000000003155, NULL UNION ALL
    SELECT 1850000000000050465, 'https://cdn.techpulse.be/2026/11/TP-Link-Deco-XE75-Pro-1280x720.png.webp', 2, 0, 1850000000000003155, NULL UNION ALL
    SELECT 1850000000000050466, 'https://static.tp-link.com/upload/image-line/Deco_X50(1-pack)_Overview_08_normal_20211225113628e.jpg', 0, 1, 1850000000000003156, NULL UNION ALL
    SELECT 1850000000000050467, 'https://www.4gltemall.com/media/catalog/product/cache/1/image/650x650/9df78eab33525d08d6e5fb8d27136e95/t/p/tp-link_deco_x50-5g_7_.jpg', 1, 0, 1850000000000003156, NULL UNION ALL
    SELECT 1850000000000050468, 'https://itn.com.pk/wp-content/uploads/2026/11/tp-link-deco-x50-3-pack-mesh-wifi-6.jpg', 2, 0, 1850000000000003156, NULL UNION ALL
    SELECT 1850000000000050469, 'https://static.tp-link.com/upload/image-line/02_large_20230417090208v.jpg', 0, 1, 1850000000000003157, NULL UNION ALL
    SELECT 1850000000000050470, 'https://static.tp-link.com/upload/image-line/06_normal_20240524080154p.jpg', 1, 0, 1850000000000003157, NULL UNION ALL
    SELECT 1850000000000050471, 'https://static.tp-link.com/upload/image-line/01_3-pack_normal_20230530030622y.jpg', 2, 0, 1850000000000003157, NULL UNION ALL
    SELECT 1850000000000050472, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/6530/6530182ld.jpg', 0, 1, 1850000000000003158, NULL UNION ALL
    SELECT 1850000000000050473, 'https://m.media-amazon.com/images/I/81ahYdW373L.jpg', 1, 0, 1850000000000003158, NULL UNION ALL
    SELECT 1850000000000050474, 'https://m.media-amazon.com/images/I/81pxIFA7UUL._AC_SL1500_.jpg', 2, 0, 1850000000000003158, NULL UNION ALL
    SELECT 1850000000000050475, 'https://assets.msy.com.au/newsite/images/202406/source_img/Routers-Netgear-Orbi-RBK763S-WiFi-6-Mesh-System-3-Pack-RBK763S-100APS-3.jpg', 0, 1, 1850000000000003159, NULL UNION ALL
    SELECT 1850000000000050476, 'https://www.alternate.nl/p/600x600/3/1/Netgear_ORBI_RBK763s_Tri_band_Mesh_WiFi_6_Systeem_mesh_router@@1868813_2.jpg', 1, 0, 1850000000000003159, NULL UNION ALL
    SELECT 1850000000000050477, 'https://www.bolha.com/image-xlsize/dostopne-tocke/netgear-orbi-wifi-6-mesh-wlan-system-rbk763s-3-kosi-slika-54780896.jpg', 2, 0, 1850000000000003159, NULL UNION ALL
    SELECT 1850000000000050478, 'https://gds.jo/image/cache/catalog/HUAWEI/Mesh-Sys/Mesh3-WS8100/HUAWEI-WiFi-Mesh-3-AX3000-WS8100---1-1200x630.jpg', 0, 1, 1850000000000003160, NULL UNION ALL
    SELECT 1850000000000050479, 'https://img.ricardostatic.ch/images/44d478c2-e4ca-4454-9b64-0722455a123f/t_1000x750/huawei-wifi-mesh-3-ax3000-3er-pack', 1, 0, 1850000000000003160, NULL UNION ALL
    SELECT 1850000000000050480, 'https://consumer.huawei.com/content/dam/huawei-cbg-site/common/mkt/pdp/routers/wifi-mesh3/imgs/homesec/huawei-wifi-mesh-3-design-2.jpg', 2, 0, 1850000000000003160, NULL UNION ALL
    SELECT 1850000000000050481, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/MWVV3?wid=1144&hei=1144&fmt=jpeg&qlt=90&.v=Z0NhK081OTZRcVdjS2kxLys5ZGpDUWtuVHYzMERCZURia3c5SzJFOTlPaUxZRW05UENvR2I1ditwQTlTUkJwZHVBYVpQODZ2VDA1a1lBSm83UHYrTWc', 0, 1, 1850000000000003161, NULL UNION ALL
    SELECT 1850000000000050482, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/MU862?wid=1144&hei=1144&fmt=jpeg&qlt=90&.v=TW5CMlpNTHdsSEdLRHozc0had29Rd2tuVHYzMERCZURia3c5SzJFOTlPaEN5ZXN1c0pWaks4V0dwcWhpZzM2TTRNekFVbGdyOTZBK3ZzeTdPQTVQN1E', 1, 0, 1850000000000003161, NULL UNION ALL
    SELECT 1850000000000050483, 'https://d4n0y8dshd77z.cloudfront.net/listings/81716560/lg/img-1795854577-68016a8347f0.jpg', 2, 0, 1850000000000003161, NULL UNION ALL
    SELECT 1850000000000050484, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/MW2H3?wid=1144&hei=1144&fmt=jpeg&qlt=90&.v=ajZlVmVsa3hRaEdXSkhCdmpsZEY1d2tuVHYzMERCZURia3c5SzJFOTlPaDBpYTU5MTRmTXNvZjlHZDhhSEpTMy80TnNnWi9hNmZjN2pQdWp3NWxCRVE', 0, 1, 1850000000000003162, NULL UNION ALL
    SELECT 1850000000000050485, 'https://cdsassets.apple.com/live/7WUAS350/images/macbook-pro/35w-dual-usb-c-port-power-adapter.png', 1, 0, 1850000000000003162, NULL UNION ALL
    SELECT 1850000000000050486, 'https://store.storeimages.cdn-apple.com/4982/as-images.apple.com/is/MNWP3?wid=2616&hei=2100&fmt=jpeg&qlt=95&.v=1696021359982', 2, 0, 1850000000000003162, NULL UNION ALL
    SELECT 1850000000000050487, 'https://images.samsung.com/is/image/samsung/p6pim/us/ep-t4511xbegus/gallery/us-45w-power-adapter-ep-t4511-ep-t4511xbegus-549253730?$product-details-jpg$', 0, 1, 1850000000000003163, NULL UNION ALL
    SELECT 1850000000000050488, 'https://images.samsung.com/is/image/samsung/p6pim/us/ep-t4511nbegus/gallery/us-45w-power-adapter-ep-t4511-571307-ep-t4511nbegus-550095684?$product-details-thumbnail-jpg$', 1, 0, 1850000000000003163, NULL UNION ALL
    SELECT 1850000000000050489, 'https://i.ebayimg.com/images/g/3H8AAOSwJ55jNWxZ/s-l1600.jpg', 2, 0, 1850000000000003163, NULL UNION ALL
    SELECT 1850000000000050490, 'https://images.samsung.com/is/image/samsung/p6pim/ca/ep-t6530nbegca/gallery/ca-65w-power-adapter-trio-ep-t6530-ep-t6530nbegca-thumb-531309309', 0, 1, 1850000000000003164, NULL UNION ALL
    SELECT 1850000000000050491, 'https://images.samsung.com/is/image/samsung/p6pim/au/feature/163888638/au-feature-65w-power-adapter-trio-ep-t6530-531062474?$FB_TYPE_A_JPG$', 1, 0, 1850000000000003164, NULL UNION ALL
    SELECT 1850000000000050492, 'https://media.hifi.lu/sys-master/products/9182701879326/2160x2160.61006034_03.webp', 2, 0, 1850000000000003164, NULL UNION ALL
    SELECT 1850000000000050493, 'https://www.xiaomistore.pk/xiaomi_images/product/images/202401/overview_img/65978a5873b00_1704430168.webp', 0, 1, 1850000000000003165, NULL UNION ALL
    SELECT 1850000000000050494, 'https://www.xiaomistore.pk/xiaomi_images/product/images/202401/overview_img/65978a5facdca_1704430175.webp', 1, 0, 1850000000000003165, NULL UNION ALL
    SELECT 1850000000000050495, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-67w-gan-charger-2c1a-us/PC/backgroundFirstMap.png', 2, 0, 1850000000000003165, NULL UNION ALL
    SELECT 1850000000000050496, 'https://media.karousell.com/media/photos/products/2026/1/14/xiaomi_120w_hypercharge_combo__1768380367_b538c26c_progressive.jpg', 0, 1, 1850000000000003166, NULL UNION ALL
    SELECT 1850000000000050497, 'https://www.powerplanetonline.com/cdnassets/products/85659/xiaomi-120w-hypercharge-combo-usb-tipo-a-blanco-4_ad_l.jpg', 1, 0, 1850000000000003166, NULL UNION ALL
    SELECT 1850000000000050498, 'https://smartmobile.bg/image/cache/catalog/Xiaomi/xiaomi-120w-hypercharge-combo-type-a-type-c-cable-1-1080x1440.jpg', 2, 0, 1850000000000003166, NULL UNION ALL
    SELECT 1850000000000050499, 'https://dlcdnwebimgs.asus.com/files/media/d718ba2a-1277-4d19-babe-597a8e7bd5fe/v1/images/medium/1x/pic_140w_charger_move.jpg', 0, 1, 1850000000000003167, NULL UNION ALL
    SELECT 1850000000000050500, 'https://id.store.asus.com/media/catalog/product/r/o/rog_140w_charger_01.jpg?width=800&height=800&store=id_ID&image-type=image', 1, 0, 1850000000000003167, NULL UNION ALL
    SELECT 1850000000000050501, 'https://store.asus.com/jp/media/catalog/product/_/f/_fkuscylnzft9zefl.png?quality=100&bg-color=255', 2, 0, 1850000000000003167, NULL UNION ALL
    SELECT 1850000000000050502, 'https://www.notebookcheck.net/fileadmin/Notebooks/News/_nc4/Lenovo-ThinkPlus-65W-GaN.jpg', 0, 1, 1850000000000003168, NULL UNION ALL
    SELECT 1850000000000050503, 'https://trainghiemso.vn/wp-content/uploads/2024/05/lenovo-thunkplus-65w-featured.webp', 1, 0, 1850000000000003168, NULL UNION ALL
    SELECT 1850000000000050504, 'https://down-ph.img.susercontent.com/file/ph-11134207-81ztn-mff899wzrmz3f1', 2, 0, 1850000000000003168, NULL UNION ALL
    SELECT 1850000000000050505, 'https://m.media-amazon.com/images/I/61Qj4i7NQaL._SL1500_.jpg', 0, 1, 1850000000000003169, NULL UNION ALL
    SELECT 1850000000000050506, 'https://m.media-amazon.com/images/I/71rK+D+tQ8L._SL1500_.jpg', 1, 0, 1850000000000003169, NULL UNION ALL
    SELECT 1850000000000050507, 'https://m.media-amazon.com/images/I/81GPe5+0OuL._SL1500_.jpg', 2, 0, 1850000000000003169, NULL UNION ALL
    SELECT 1850000000000050508, 'https://m.media-amazon.com/images/I/81H4ObqkeAL._AC_SL1500_.jpg', 0, 1, 1850000000000003170, NULL UNION ALL
    SELECT 1850000000000050509, 'https://cdn11.bigcommerce.com/s-d9i7h6tt0z/images/stencil/1280x1280/products/931/9648/01__16802.1705247245.1280.1280__06349.1733748268.jpg?c=1', 1, 0, 1850000000000003170, NULL UNION ALL
    SELECT 1850000000000050510, 'https://i.ebayimg.com/images/g/tYgAAOSwJjJlNKQ7/s-l1600.jpg', 2, 0, 1850000000000003170, NULL UNION ALL
    SELECT 1850000000000050511, 'https://image.made-in-china.com/2f0j00nkHovfEaHDcS/100W-5A-Super-Fast-Charger-USB-C-Cable-Phone-Accessories-Type-C-Cable-Usbc-to-Typec-Cable-Super-Charger-C-Cable-USB-Type-C-Cable-for-Samsung-Xiaomi-Huawei.jpg', 0, 1, 1850000000000003171, NULL UNION ALL
    SELECT 1850000000000050512, 'https://m.media-amazon.com/images/I/716E0kUK47L.jpg', 1, 0, 1850000000000003171, NULL UNION ALL
    SELECT 1850000000000050513, 'https://m.media-amazon.com/images/I/61-wVgQ5s3L._SL1500_.jpg', 2, 0, 1850000000000003171, NULL UNION ALL
    SELECT 1850000000000050514, 'https://m.media-amazon.com/images/I/71elPZM6OdL.jpg', 0, 1, 1850000000000003172, NULL UNION ALL
    SELECT 1850000000000050515, 'https://m.media-amazon.com/images/I/711JW1WrSML._AC_.jpg', 1, 0, 1850000000000003172, NULL UNION ALL
    SELECT 1850000000000050516, 'https://m.media-amazon.com/images/I/51QZbJ68DjL.jpg', 2, 0, 1850000000000003172, NULL UNION ALL
    SELECT 1850000000000050517, 'https://blackbud.com.bd/wp-content/uploads/2024/01/xiaomi-6a-usb-a-to-usb-c-cable.jpg', 0, 1, 1850000000000003173, NULL UNION ALL
    SELECT 1850000000000050518, 'https://gadgetnmusic.com/wp-content/uploads/2023/11/Xiaomi-6A-Type-A-to-Type-C-Cable-2.png', 1, 0, 1850000000000003173, NULL UNION ALL
    SELECT 1850000000000050519, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/101/MTA-184362158/xiaomi_xiaomi_6a_type_a_to_type_c_cable_-__6a_braided_usb-c_to_usb_-_c_cable_-_1m-_-___6a_braided_usb-c_to_usb_-_c_cable_-_2m-_full03_npi75g3s.webp', 2, 0, 1850000000000003173, NULL UNION ALL
    SELECT 1850000000000050520, 'https://content.jdc.co.th/api/media/public/c8f092655b7f706fcb8d52d4b489592e/logitech-strong-usb-25m-939-001802.webp?v=640', 0, 1, 1850000000000003174, NULL UNION ALL
    SELECT 1850000000000050521, 'https://content.jdc.co.th/api/media/public/a5c9da496a36bbbe0c97eaa438006e31/logitech-strong-usb-25m-939-001802.webp?v=1280', 1, 0, 1850000000000003174, NULL UNION ALL
    SELECT 1850000000000050522, 'https://geon.com.my/wp-content/uploads/2020/12/LOGITECH-48.png', 2, 0, 1850000000000003174, NULL UNION ALL
    SELECT 1850000000000050523, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-power-bank-10000mah-22w-lite/pc/245f88d1d18ce6220ed35f8e4a78ddb3.png', 0, 1, 1850000000000003175, NULL UNION ALL
    SELECT 1850000000000050524, 'https://www.xiaomistore.tn/wp-content/uploads/2023/08/Xiaomi-22.5W-Power-Bank-10000mAh.png', 1, 0, 1850000000000003175, NULL UNION ALL
    SELECT 1850000000000050525, 'https://www.syntech.co.za/wp-content/uploads/2024/11/Xiaomi_BHR9350GL_wr_01a.jpg', 2, 0, 1850000000000003175, NULL UNION ALL
    SELECT 1850000000000050526, 'https://phonefinity.net/wp-content/uploads/Xiaomi-33W-Power-Bank-20000mAh-Integrated-Cable.jpg', 0, 1, 1850000000000003176, NULL UNION ALL
    SELECT 1850000000000050527, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-33w-power-bank-20000mah-integrated-cable/pc/493a576c548900636785c5bf3f7def5f.jpg', 1, 0, 1850000000000003176, NULL UNION ALL
    SELECT 1850000000000050528, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-33w-power-bank-20000mah-integrated-cable/pc/75a05682a10d331fd1f08f1de19c0747.jpg', 2, 0, 1850000000000003176, NULL UNION ALL
    SELECT 1850000000000050529, 'https://gagadget.com/media/uploads/csmmain-highlights-of-xiaomi-25000-212w-power-banka3c358fa31.jpg', 0, 1, 1850000000000003177, NULL UNION ALL
    SELECT 1850000000000050530, 'https://static.salidzini.lv/img/27/b4/360/95802273981/xiaomi_212_w_hypercharge_powerbank_25.webp', 1, 0, 1850000000000003177, NULL UNION ALL
    SELECT 1850000000000050531, 'https://www.xiaomistore.pk/xiaomi_images/product_custom_files/themes/xiaomi/images/xiaomi-212w-hypercharge-power-bank-25000/xiaomi-212w-hypercharge-power-bank-25000-12.webp', 2, 0, 1850000000000003177, NULL UNION ALL
    SELECT 1850000000000050532, 'https://down-id.img.susercontent.com/file/24dd790ae0bcd6a8939236202c7f137c', 0, 1, 1850000000000003178, NULL UNION ALL
    SELECT 1850000000000050533, 'https://images.frandroid.com/wp-content/uploads/2023/11/samsung-10000mah-usbc25w-black-friday.jpg', 1, 0, 1850000000000003178, NULL UNION ALL
    SELECT 1850000000000050534, 'https://www.mobigear.co.ke/wp-content/uploads/2020/08/unnamed.jpg', 2, 0, 1850000000000003178, NULL UNION ALL
    SELECT 1850000000000050535, 'https://m.media-amazon.com/images/S/aplus-media-library-service-media/6eed1fc5-0371-4f59-b0df-22af3fcaa564.__CR0,0,1464,600_PT0_SX1464_V1___.jpg', 0, 1, 1850000000000003179, NULL UNION ALL
    SELECT 1850000000000050536, 'https://m.media-amazon.com/images/I/610SrBqOqLL._AC_SL1500_.jpg', 1, 0, 1850000000000003179, NULL UNION ALL
    SELECT 1850000000000050537, 'https://m.media-amazon.com/images/S/aplus-media-library-service-media/3a66ac82-2d0c-42e1-a6a2-bc2a3f449bf1.__CR0,0,1464,600_PT0_SX1464_V1___.jpg', 2, 0, 1850000000000003179, NULL UNION ALL
    SELECT 1850000000000050538, 'https://down-tw.img.susercontent.com/file/tw-11134207-7r98x-lynwbo9xmsym1d', 0, 1, 1850000000000003180, NULL UNION ALL
    SELECT 1850000000000050539, 'https://down-my.img.susercontent.com/file/9f3d11b299ca1fb9f95fa14d1fb9da86', 1, 0, 1850000000000003180, NULL UNION ALL
    SELECT 1850000000000050540, 'https://www.liva.tw/wp-content/uploads/2019/11/zenpower-duo-金-粉.jpg', 2, 0, 1850000000000003180, NULL
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 7: Ảnh cấp biến thể (SKU) (1850000000000050541..1850000000000050630) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050541, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/121032-iphone-16-pro-max.png', 0, 1, 1850000000000003001, 1850000000000004001 UNION ALL
    SELECT 1850000000000050542, 'https://store.storeimages.cdn-apple.com/4668/as-images.apple.com/is/iphone-16-pro-finish-select-202409-6-9inch-naturaltitanium?wid=1200&hei=630&fmt=jpeg&qlt=95&.v=1724805596123', 0, 1, 1850000000000003001, 1850000000000004002 UNION ALL
    SELECT 1850000000000050543, 'https://www.apple.com/newsroom/images/2024/09/apple-debuts-iphone-16-pro-and-iphone-16-pro-max/article/Apple-iPhone-16-Pro-Apple-Intelligence-personal-context-02-240909_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003001, 1850000000000004003 UNION ALL
    SELECT 1850000000000050544, 'https://www.apple.com/newsroom/images/2024/09/apple-debuts-iphone-16-pro-and-iphone-16-pro-max/article/Apple-iPhone-16-Pro-finish-lineup-240909_big.jpg.large.jpg', 0, 1, 1850000000000003002, 1850000000000004004 UNION ALL
    SELECT 1850000000000050545, 'https://www.apple.com/newsroom/images/2024/09/apple-debuts-iphone-16-pro-and-iphone-16-pro-max/article/Apple-iPhone-16-Pro-hero-geo-240909_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003002, 1850000000000004005 UNION ALL
    SELECT 1850000000000050546, 'https://media.api-redirect.com/2026/09/04032216/iPhone-16-Pro-1-1024x1024.jpg', 0, 1, 1850000000000003002, 1850000000000004006 UNION ALL
    SELECT 1850000000000050547, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/geo/Apple-iPhone-16-finish-lineup-geo-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003003, 1850000000000004007 UNION ALL
    SELECT 1850000000000050548, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/geo/Apple-iPhone-16-hero-geo-240909_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003003, 1850000000000004008 UNION ALL
    SELECT 1850000000000050549, 'https://www.apple.com/v/iphone/compare/ah/images/meta/compare__b5xf30djrsia_og.png?202412111328', 0, 1, 1850000000000003003, 1850000000000004009 UNION ALL
    SELECT 1850000000000050550, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/geo/Apple-iPhone-16-lineup-geo-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003004, 1850000000000004010 UNION ALL
    SELECT 1850000000000050551, 'https://www.apple.com/v/iphone/compare/ai/images/meta/compare__0kr7oqqwknma_og.png?202502271945', 0, 1, 1850000000000003004, 1850000000000004011 UNION ALL
    SELECT 1850000000000050552, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-iphone-16-and-iphone-16-plus/article/Apple-iPhone-16-Apple-Intelligence-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003004, 1850000000000004012 UNION ALL
    SELECT 1850000000000050553, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-iphone-15-pro-and-iphone-15-pro-max/article/Apple-iPhone-15-Pro-lineup-hero-230912_Full-Bleed-Image.jpg.large_2x.jpg', 0, 1, 1850000000000003005, 1850000000000004013 UNION ALL
    SELECT 1850000000000050554, 'https://www.apple.com/newsroom/images/2023/09/apple-debuts-iphone-15-and-iphone-15-plus/article/Apple-iPhone-15-Pro-lineup-design-230912_big.jpg.large_2x.jpg', 0, 1, 1850000000000003005, 1850000000000004014 UNION ALL
    SELECT 1850000000000050555, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-iphone-15-pro-and-iphone-15-pro-max/article/Apple-iPhone-15-Pro-lineup-camera-system-230912_big.jpg.large_2x.jpg', 0, 1, 1850000000000003005, 1850000000000004015 UNION ALL
    SELECT 1850000000000050556, 'https://www.apple.com/newsroom/images/2023/09/apple-debuts-iphone-15-and-iphone-15-plus/article/Apple-iPhone-15-lineup-hero-geo-230912_inline.jpg.large.jpg', 0, 1, 1850000000000003006, 1850000000000004016 UNION ALL
    SELECT 1850000000000050557, 'https://www.apple.com/newsroom/images/2023/09/apple-offers-more-ways-to-order-the-new-lineups/geo/Apple-iPhone-15-lineup-pink-geo_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003006, 1850000000000004017 UNION ALL
    SELECT 1850000000000050558, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-iphone-15-pro-and-iphone-15-pro-max/article/Apple-iPhone-15-Pro-lineup-color-lineup-geo-230912_big.jpg.large_2x.jpg', 0, 1, 1850000000000003006, 1850000000000004018 UNION ALL
    SELECT 1850000000000050559, 'https://www.apple.com/newsroom/images/product/iphone/geo/Apple-iPhone-14-iPhone-14-Plus-2up-blue-220907-geo_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003007, 1850000000000004019 UNION ALL
    SELECT 1850000000000050560, 'https://www.apple.com/newsroom/images/product/iphone/geo/Apple-iPhone-14-iPhone-14-Plus-2up-starlight-220907-geo_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003007, 1850000000000004020 UNION ALL
    SELECT 1850000000000050561, 'https://www.apple.com/newsroom/images/product/iphone/geo/Apple-iPhone-14-iPhone-14-Plus-2up-purple-220907-geo_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003007, 1850000000000004021 UNION ALL
    SELECT 1850000000000050562, 'https://image-us.samsung.com/us/smartphones/galaxy-s24/all-gallery/01_E3_OnlineExclusive_TitaniumBlue_Lockup_1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003008, 1850000000000004022 UNION ALL
    SELECT 1850000000000050563, 'https://images.samsung.com/is/image/samsung/assets/global/mkt/smartphones/galaxy-s24-ultra/kv/01_S24Ultra-Group-KV_PC.jpg?imbypass=true', 0, 1, 1850000000000003008, 1850000000000004023 UNION ALL
    SELECT 1850000000000050564, 'https://image-us.samsung.com/us/smartphones/galaxy-s24/all-gallery/01_E3_TitaniumBlack_Lockup_1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003008, 1850000000000004024 UNION ALL
    SELECT 1850000000000050565, 'https://m.media-amazon.com/images/I/81vxWpPpgNL.jpg', 0, 1, 1850000000000003009, 1850000000000004025 UNION ALL
    SELECT 1850000000000050566, 'https://mirgadget.bd/uploads/products/img-8260-1792314503-RAPwZ.webp', 0, 1, 1850000000000003009, 1850000000000004026 UNION ALL
    SELECT 1850000000000050567, 'https://media.hifi.lu/sys-master/products/9337917800478/1440x1440.51006303_001.webp', 0, 1, 1850000000000003009, 1850000000000004027 UNION ALL
    SELECT 1850000000000050568, 'https://images.samsung.com/is/image/samsung/assets/ph/smartphones/galaxy-s24/buy/04_S24Series-GalaxyAI-KV_PC_0527_final.jpg?imbypass=true', 0, 1, 1850000000000003010, 1850000000000004028 UNION ALL
    SELECT 1850000000000050569, 'https://img.global.news.samsung.com/my/wp-content/uploads/2024/01/Samsung-Galaxy-S24-Series-Pre-Order-KV.jpg', 0, 1, 1850000000000003010, 1850000000000004029 UNION ALL
    SELECT 1850000000000050570, 'https://m.media-amazon.com/images/I/71ZoDT7a2wL._AC_SL1500_.jpg', 0, 1, 1850000000000003010, 1850000000000004030 UNION ALL
    SELECT 1850000000000050571, 'https://image-us.samsung.com/us/smartphones/galaxy-z-fold6/gallery/01-Q6-Black-1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003011, 1850000000000004031 UNION ALL
    SELECT 1850000000000050572, 'https://images.samsung.com/in/smartphones/galaxy-z-fold6/buy/kv_exclusive5_PC.jpg?imbypass=true', 0, 1, 1850000000000003011, 1850000000000004032 UNION ALL
    SELECT 1850000000000050573, 'https://cdn.tgdd.vn/News/1567853/SSGalaxyZFold6H22-1280x720.jpg', 0, 1, 1850000000000003011, 1850000000000004033 UNION ALL
    SELECT 1850000000000050574, 'https://image-us.samsung.com/us/smartphones/galaxy-z-flip6/gallery/01-B6-Blue-1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003012, 1850000000000004034 UNION ALL
    SELECT 1850000000000050575, 'https://images.samsung.com/uk/smartphones/galaxy-z-flip6/images/galaxy-z-flip6-share-image.jpg', 0, 1, 1850000000000003012, 1850000000000004035 UNION ALL
    SELECT 1850000000000050576, 'https://images.samsung.com/ph/smartphones/galaxy-z-flip6/buy/product_color_blue_PC_v2.png?imbypass=true', 0, 1, 1850000000000003012, 1850000000000004036 UNION ALL
    SELECT 1850000000000050577, 'https://img.global.news.samsung.com/global/wp-content/uploads/2024/03/Galaxy-A55-5G-and-A35-5G_main2.jpg', 0, 1, 1850000000000003013, 1850000000000004037 UNION ALL
    SELECT 1850000000000050578, 'https://m.media-amazon.com/images/I/61Q6BzH+4vL._AC_.jpg', 0, 1, 1850000000000003013, 1850000000000004038 UNION ALL
    SELECT 1850000000000050579, 'https://m.media-amazon.com/images/I/61-toEpgv-L._AC_.jpg', 0, 1, 1850000000000003013, 1850000000000004039 UNION ALL
    SELECT 1850000000000050580, 'https://images.samsung.com/is/image/samsung/assets/in/smartphones/galaxy-a35/buy/720x720_A35_5G-3.jpg?imbypass=true', 0, 1, 1850000000000003014, 1850000000000004040 UNION ALL
    SELECT 1850000000000050581, 'https://img.global.news.samsung.com/my/wp-content/uploads/2024/03/Galaxy-A55-5G-A35-5G-KV.jpg', 0, 1, 1850000000000003014, 1850000000000004041 UNION ALL
    SELECT 1850000000000050582, 'https://images.samsung.com/is/image/samsung/assets/in/smartphones/galaxy-a35/buy/19321_A55_Infovisual_Feature_Battery_720X720.jpg?imbypass=true', 0, 1, 1850000000000003014, 1850000000000004042 UNION ALL
    SELECT 1850000000000050583, 'https://img.global.news.samsung.com/cl/wp-content/uploads/2023/10/Galaxy-FE-Series_dl1-1.jpg', 0, 1, 1850000000000003015, 1850000000000004043 UNION ALL
    SELECT 1850000000000050584, 'https://m.media-amazon.com/images/I/61-E0V81kBL.jpg', 0, 1, 1850000000000003015, 1850000000000004044 UNION ALL
    SELECT 1850000000000050585, 'https://cdn.shopify.com/s/files/1/0695/1737/7855/files/Frame_180_-_2024-11-25T185235.435.png?v=1794867349', 0, 1, 1850000000000003015, 1850000000000004045 UNION ALL
    SELECT 1850000000000050586, 'https://www.gizmochina.com/wp-content/uploads/2024/02/Xiaomi-14-Ultra-white-1-1024x1024.jpg', 0, 1, 1850000000000003016, 1850000000000004046 UNION ALL
    SELECT 1850000000000050587, 'https://www.notebookcheck.net/fileadmin/Notebooks/News/_nc4/Xiaomi-14-Ultra-official-photo.jpg', 0, 1, 1850000000000003016, 1850000000000004047 UNION ALL
    SELECT 1850000000000050588, 'https://gagadget.com/media/post_big/Xiaomi-14-Ultra-teaser.jpg', 0, 1, 1850000000000003016, 1850000000000004048 UNION ALL
    SELECT 1850000000000050589, 'https://www.androidauthority.com/wp-content/uploads/2023/10/Xiaomi-14.jpg', 0, 1, 1850000000000003017, 1850000000000004049 UNION ALL
    SELECT 1850000000000050590, 'https://www.thetechoutlook.com/wp-content/uploads/2023/10/Xiaomi-14.jpg', 0, 1, 1850000000000003017, 1850000000000004050 UNION ALL
    SELECT 1850000000000050591, 'https://www.techreviewer.de/wp-content/uploads/2024/03/xiaomi-14-series-hero-1280x720.jpg', 0, 1, 1850000000000003017, 1850000000000004051 UNION ALL
    SELECT 1850000000000050592, 'https://images.priceoye.pk/xiaomi-14t-pro-pakistan-priceoye-54h56.jpg', 0, 1, 1850000000000003018, 1850000000000004052 UNION ALL
    SELECT 1850000000000050593, 'https://cdn11.dienmaycholon.vn/filewebdmclnew/DMCL21/Picture/Apro/Apro_product_35323/xiaomi-14t-pro-12gb512gb-main-35323.png', 0, 1, 1850000000000003018, 1850000000000004053 UNION ALL
    SELECT 1850000000000050594, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-14t-pro/PC/new_slide1_bg2.jpg?f=webp', 0, 1, 1850000000000003018, 1850000000000004054 UNION ALL
    SELECT 1850000000000050595, 'https://image-cdn.ubuy.com/500_500_100/68903017f8a5bd71260c6390-xiaomi-redmi-note-13-pro-5g-6-67.jpg', 0, 1, 1850000000000003019, 1850000000000004055 UNION ALL
    SELECT 1850000000000050596, 'https://creative-it.ie/wp-content/uploads/2026/12/xiaomi-redmi-note-13-pro-plus-5g-.jpg', 0, 1, 1850000000000003019, 1850000000000004056 UNION ALL
    SELECT 1850000000000050597, 'https://media-cdn.bnn.in.th/363501/Xiaomi-Smartphone-Redmi-Note-13-Pro--Midnight-Black-5G---1-square_medium.jpg', 0, 1, 1850000000000003019, 1850000000000004057 UNION ALL
    SELECT 1850000000000050598, 'https://fdn2.gsmarena.com/vv/pics/xiaomi/xiaomi-redmi-note-13-1.jpg', 0, 1, 1850000000000003020, 1850000000000004058 UNION ALL
    SELECT 1850000000000050599, 'https://storage.irshad.az/products/91631/xiaomi-redmi-note-13-pro-13.png', 0, 1, 1850000000000003020, 1850000000000004059 UNION ALL
    SELECT 1850000000000050600, 'https://www.mobiledokan.com/media/xiaomi-redmi-note-14-green-official-image.webp', 0, 1, 1850000000000003020, 1850000000000004060 UNION ALL
    SELECT 1850000000000050601, 'https://in.store.asus.com/media/catalog/product/r/o/rog_phone_8_pro_1_.jpg', 0, 1, 1850000000000003021, 1850000000000004061 UNION ALL
    SELECT 1850000000000050602, 'https://rog.asus.com/media/1704440765261.jpg', 0, 1, 1850000000000003021, 1850000000000004062 UNION ALL
    SELECT 1850000000000050603, 'https://rog.asus.com/media/170444076426.jpg', 0, 1, 1850000000000003021, 1850000000000004063 UNION ALL
    SELECT 1850000000000050604, 'https://xiaomiui.net/wp-content/uploads/2024/03/Asus-Zenfone-11-Ultra-WPC-leak.jpg', 0, 1, 1850000000000003022, 1850000000000004064 UNION ALL
    SELECT 1850000000000050605, 'https://www.ytechb.com/wp-content/uploads/2024/03/Asus-ZenFone-11-Ultra-Official-Photos-and-specs-scaled.webp', 0, 1, 1850000000000003022, 1850000000000004065 UNION ALL
    SELECT 1850000000000050606, 'https://fdn.gsmarena.com/imgroot/reviews/24/asus-zenfone-11-ultra/lifestyle/-1024w2/gsmarena_005.jpg', 0, 1, 1850000000000003022, 1850000000000004066 UNION ALL
    SELECT 1850000000000050607, 'https://fdn.gsmarena.com/imgroot/reviews/24/sony-xperia-1-vi/lifestyle/-1024w2/gsmarena_038.jpg', 0, 1, 1850000000000003023, 1850000000000004067 UNION ALL
    SELECT 1850000000000050608, 'https://fdn2.gsmarena.com/vv/pics/sony/sony-xperia-1-vi-1.jpg', 0, 1, 1850000000000003023, 1850000000000004068 UNION ALL
    SELECT 1850000000000050609, 'https://promotion.sony.com.vn:5001/storage/2024/08/19/dien-thoai-xperia_1vi_01.png', 0, 1, 1850000000000003023, 1850000000000004069 UNION ALL
    SELECT 1850000000000050610, 'https://www.huaweicentral.com/wp-content/uploads/2024/04/Pura-70-ultra-sale-img1-724x1024.jpg', 0, 1, 1850000000000003024, 1850000000000004070 UNION ALL
    SELECT 1850000000000050611, 'https://c.ndtvimg.com/gws/ms/huawei-pura-70-ultra-launched/assets/1.jpeg?1713445048', 0, 1, 1850000000000003024, 1850000000000004071 UNION ALL
    SELECT 1850000000000050612, 'https://fdn2.gsmarena.com/vv/pics/huawei/huawei-pura70-ultra-1.jpg', 0, 1, 1850000000000003024, 1850000000000004072 UNION ALL
    SELECT 1850000000000050613, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/mbp14-m4-2024.png', 0, 1, 1850000000000003025, 1850000000000004073 UNION ALL
    SELECT 1850000000000050614, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-Magic-Keyboard-close-up_big.jpg.large_2x.jpg', 0, 1, 1850000000000003025, 1850000000000004074 UNION ALL
    SELECT 1850000000000050615, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-chip-series-3up_big.jpg.large_2x.jpg', 0, 1, 1850000000000003025, 1850000000000004075 UNION ALL
    SELECT 1850000000000050616, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-hero_big.jpg.large_2x.jpg', 0, 1, 1850000000000003026, 1850000000000004076 UNION ALL
    SELECT 1850000000000050617, 'https://www.apple.com/newsroom/images/2024/10/new-macbook-pro/article/Apple-MacBook-Pro-M4-connectivity_big.jpg.large_2x.jpg', 0, 1, 1850000000000003026, 1850000000000004077 UNION ALL
    SELECT 1850000000000050618, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/m/a/macbook_pro_16_inch_m4_pro_or_max_chip_silver_pdp_image_position_5__1_1_1_1_1.jpg', 0, 1, 1850000000000003026, 1850000000000004078 UNION ALL
    SELECT 1850000000000050619, 'https://www.apple.com/newsroom/images/2023/10/apple-unveils-new-macbook-pro-featuring-m3-chips/article/Apple-MacBook-Pro-2up-231030_Full-Bleed-Image.jpg.large_2x.jpg', 0, 1, 1850000000000003027, 1850000000000004079 UNION ALL
    SELECT 1850000000000050620, 'https://macfinder.co.uk/wp-content/uploads/2023/02/img-MacBook-Air-13-Inch-99681.jpg', 0, 1, 1850000000000003027, 1850000000000004080 UNION ALL
    SELECT 1850000000000050621, 'https://cdn.mos.cms.futurecdn.net/ixKqdmGocyjRo49a9Ti6kc.jpg', 0, 1, 1850000000000003027, 1850000000000004081 UNION ALL
    SELECT 1850000000000050622, 'https://www.apple.com/newsroom/images/2024/03/apple-unveils-the-new-13-and-15-inch-macbook-air-with-the-powerful-m3-chip/article/Apple-MacBook-Air-2-up-front-240304_big.jpg.large_2x.jpg', 0, 1, 1850000000000003028, 1850000000000004082 UNION ALL
    SELECT 1850000000000050623, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/macbook-air-og-202503?wid=1200&hei=630&fmt=jpeg&qlt=95&.v=1739216814915', 0, 1, 1850000000000003028, 1850000000000004083 UNION ALL
    SELECT 1850000000000050624, 'https://www.apple.com/newsroom/images/live-action/wwdc-2023/standard/macbook-air-15-in/Apple-WWDC23-MacBook-Air-15-in-hero-230605_big.jpg.large_2x.jpg', 0, 1, 1850000000000003028, 1850000000000004084 UNION ALL
    SELECT 1850000000000050625, 'https://www.apple.com/v/macbook-air-13-and-15-m2/a/images/overview/design/design-hero_endframe__olurqzgtbh6e_large.jpg', 0, 1, 1850000000000003029, 1850000000000004085 UNION ALL
    SELECT 1850000000000050626, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/b9eb0bcd-acea-48b9-bbda-8d089c88c638.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003029, 1850000000000004086 UNION ALL
    SELECT 1850000000000050627, 'https://m.media-amazon.com/images/G/01/apple/MacBook_Air_M4_Product_Page_L__-US_07._CB549121584_.jpg', 0, 1, 1850000000000003029, 1850000000000004087 UNION ALL
    SELECT 1850000000000050628, 'https://cdn.tgdd.vn/Files/2023/03/01/1514230/dell-xps-15-9530-core-i9-13900h-020323-000329-800-resize.jpg', 0, 1, 1850000000000003030, 1850000000000004088 UNION ALL
    SELECT 1850000000000050629, 'https://m.media-amazon.com/images/I/81+ffHwF+8L._AC_.jpg', 0, 1, 1850000000000003030, 1850000000000004089 UNION ALL
    SELECT 1850000000000050630, 'https://product.hstatic.net/1000167396/product/z5678095965645_51f06e9254dda2262f48d6a4720ea3f9_c5d499b07e5c499a932e29ca2ec1f6c9_master.jpg', 0, 1, 1850000000000003030, 1850000000000004090
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 8: Ảnh cấp biến thể (SKU) (1850000000000050631..1850000000000050720) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050631, 'https://phongvu.vn/cong-nghe/wp-content/uploads/2024/11/dell-xps-13-9340-1.jpg', 0, 1, 1850000000000003031, 1850000000000004091 UNION ALL
    SELECT 1850000000000050632, 'https://product.hstatic.net/1000331874/product/dell_xps_9340_7a685588feee4b19ab00f60aacfb0dce.jpg', 0, 1, 1850000000000003031, 1850000000000004092 UNION ALL
    SELECT 1850000000000050633, 'https://product.hstatic.net/1000331874/product/dell_xps_9340_price_dc67a837f8f6474bad37f818958de304_1024x1024.jpg', 0, 1, 1850000000000003031, 1850000000000004093 UNION ALL
    SELECT 1850000000000050634, 'https://laptopdell.com.vn/wp-content/uploads/2024/09/48906_48653_laptop_dell_inspiron_14_5440_71034769__1_.jpg', 0, 1, 1850000000000003032, 1850000000000004094 UNION ALL
    SELECT 1850000000000050635, 'https://cdn2.fptshop.com.vn/unsafe/800x0/Dell_Inspiron_14_5440_10_c77a4bb648.png', 0, 1, 1850000000000003032, 1850000000000004095 UNION ALL
    SELECT 1850000000000050636, 'https://cdn2.fptshop.com.vn/unsafe/1920x0/filters:format(webp):quality(75)/Laptop_Dell_Inspiron_14_N5440_5_bec9111ae7.jpg', 0, 1, 1850000000000003032, 1850000000000004096 UNION ALL
    SELECT 1850000000000050637, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/c382410c-e677-44dd-8e1a-6d9ee657c813.png;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003033, 1850000000000004097 UNION ALL
    SELECT 1850000000000050638, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/19a99e80-1303-4db5-9cf5-0124cf1adedd.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003033, 1850000000000004098 UNION ALL
    SELECT 1850000000000050639, 'https://m.media-amazon.com/images/I/61AE3cs8AvL.jpg', 0, 1, 1850000000000003033, 1850000000000004099 UNION ALL
    SELECT 1850000000000050640, 'https://bizweb.dktcdn.net/thumb/grande/100/487/147/products/w800-af553929-8ee2-4d70-a30d-79c8e930c639.png?v=1796114535087', 0, 1, 1850000000000003034, 1850000000000004100 UNION ALL
    SELECT 1850000000000050641, 'https://static.salidzini.lv/img/16/ad/360/95743464786/portativais_dators_asus_rog_zephyrus_.webp', 0, 1, 1850000000000003034, 1850000000000004101 UNION ALL
    SELECT 1850000000000050642, 'https://reimg-teknosa-cloud-prod.mncdn.com/mnresize/600/600/productimage/785440105/785440105_0_MC/3994039080254ef087ac57b5cd2de449.jpg', 0, 1, 1850000000000003034, 1850000000000004102 UNION ALL
    SELECT 1850000000000050643, 'https://www.asus.com/media/global/SKU/90NB14W1-M000F0/asf9ignnxfjb4kfu.jpg', 0, 1, 1850000000000003035, 1850000000000004103 UNION ALL
    SELECT 1850000000000050644, 'https://dlcdnwebimgs.asus.com/files/media/ea5bde46-a344-49d0-8bcc-befd7351d88b/v2/features/images/large/1x/kv/kv.jpg', 0, 1, 1850000000000003035, 1850000000000004104 UNION ALL
    SELECT 1850000000000050645, 'https://www.asus.com/media/odin/websites/US/News/ubytwsqbu0ce0upz/ux3405.jpg', 0, 1, 1850000000000003035, 1850000000000004105 UNION ALL
    SELECT 1850000000000050646, 'https://in.store.asus.com/media/catalog/product/a/s/asus_vivobook_s_15__s5507_vbs_product_photo_2s_cool_silver_05.jpg', 0, 1, 1850000000000003036, 1850000000000004106 UNION ALL
    SELECT 1850000000000050647, 'https://dlcdnwebimgs.asus.com/files/media/5ef14773-fa9d-4e4c-9085-434b7ec5f3ff/v1/features/images/large/1x/s1/kv_main.png', 0, 1, 1850000000000003036, 1850000000000004107 UNION ALL
    SELECT 1850000000000050648, 'https://dlcdnwebimgs.asus.com/gain/8670ce6a-5639-4e23-a283-02c6489dbc3b/', 0, 1, 1850000000000003036, 1850000000000004108 UNION ALL
    SELECT 1850000000000050649, 'https://d2ki7eiqd260sq.cloudfront.net/2023-TUF-Gaming-A16-Advantage-Edition_FA617_Product-Photos_Sandstorm_Lighting_02-1-1-8a35b847-ddbd-42be-a6b1-21b9a71ca623.jpg', 0, 1, 1850000000000003037, 1850000000000004109 UNION ALL
    SELECT 1850000000000050650, 'https://d25-a.sdn.cz/d_25/c_img_gY_CA/2zcsqG.jpeg', 0, 1, 1850000000000003037, 1850000000000004110 UNION ALL
    SELECT 1850000000000050651, 'https://www.metromatara.com/wp-content/uploads/2024/09/Asus-TUF-A15-FA507NVR-Gaming-Ryzen-7.jpg', 0, 1, 1850000000000003037, 1850000000000004111 UNION ALL
    SELECT 1850000000000050652, 'https://cdn.qeemat.com.pk/product/37978/conversions/lenovo-thinkpad-x1-carbon-gen-12-14-inch-laptop-hero.webp', 0, 1, 1850000000000003038, 1850000000000004112 UNION ALL
    SELECT 1850000000000050653, 'https://psrefstuff.lenovo.com/syspool/Sys/Image/ThinkPad/ThinkPad_X1_Carbon_Gen_12/ThinkPad_X1_Carbon_Gen_12_CT1_01.png', 0, 1, 1850000000000003038, 1850000000000004113 UNION ALL
    SELECT 1850000000000050654, 'https://psrefstuff.lenovo.com/syspool/Sys/Image/ThinkPad/ThinkPad_X1_Carbon_Gen_12/ThinkPad_X1_Carbon_Gen_12_CT2_05.png', 0, 1, 1850000000000003038, 1850000000000004114 UNION ALL
    SELECT 1850000000000050655, 'https://thesynap.com/wp-content/uploads/2026/01/lenovo-yoga-slim-7i-aura-edition-14-gen-11-1024x877.webp', 0, 1, 1850000000000003039, 1850000000000004115 UNION ALL
    SELECT 1850000000000050656, 'https://thesynap.com/wp-content/uploads/2026/01/lenovo-yoga-slim-7i-aura-edition-14-gen-11-4-1024x615.webp', 0, 1, 1850000000000003039, 1850000000000004116 UNION ALL
    SELECT 1850000000000050657, 'https://thesynap.com/wp-content/uploads/2026/01/lenovo-yoga-slim-7i-aura-edition-14-gen-11-3-1024x865.webp', 0, 1, 1850000000000003039, 1850000000000004117 UNION ALL
    SELECT 1850000000000050658, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/113/MTA-159853478/lenovo_lenovo_legion_pro_5_16irx9_core_i9-14900hx_32gb_1tb_rtx_4070_8gb_full21_fj5f4tfv.jpg', 0, 1, 1850000000000003040, 1850000000000004118 UNION ALL
    SELECT 1850000000000050659, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-159652798/lenovo_lenovo_legion_5_pro_16irx9_intel_i7-14650hx_16gb_ssd_1tb_rtx4060_16-_wqxga_full01_pgqfbr56.jpg', 0, 1, 1850000000000003040, 1850000000000004119 UNION ALL
    SELECT 1850000000000050660, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-159781026/lenovo_llenovo_legion_pro_5_16irx9_3lid_-intel_i7-14650hx-_16gb-_1tb-_rtx4060_8gb-_wqxga_-win11-ohs-_full01_sq2dz89w.jpg', 0, 1, 1850000000000003040, 1850000000000004120 UNION ALL
    SELECT 1850000000000050661, 'https://product.hstatic.net/1000233206/product/lenovo-ideapad-slim-5-14imh9-83da0020vn_02a297cec6054d25b44e9fafa7acd264.png', 0, 1, 1850000000000003041, 1850000000000004121 UNION ALL
    SELECT 1850000000000050662, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/110/MTA-166555964/brd-44261_lenovo-ideapad-slim-5-14imh9-ultra-5-125h-16gb-512gb-14-wuxga-oled_full01-1dfb5559.jpg', 0, 1, 1850000000000003041, 1850000000000004122 UNION ALL
    SELECT 1850000000000050663, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/114/MTA-156966873/lenovo_lenovo_ideapad_slim_5_14imh9_core_ultra_7_155h_16gb_512gb_w11_ohs_full01_fbv8reib.jpg', 0, 1, 1850000000000003041, 1850000000000004123 UNION ALL
    SELECT 1850000000000050664, 'https://www.lg.com/content/dam/channel/wcms/fr/2024/products/computing/laptops/gram-2024/16z90s-g-aa78f/gallery/gram-16z90s-b-gallery-08-2010.jpg/jcr:content/renditions/thum-1600x1062.jpeg', 0, 1, 1850000000000003042, 1850000000000004124 UNION ALL
    SELECT 1850000000000050665, 'https://www.lg.com/content/dam/channel/wcms/fr/2024/products/computing/laptops/gram-2024/16z90s-g-ad7cf/gallery/gallery/gram-16z90s-b-galley-15-mobile.jpg', 0, 1, 1850000000000003042, 1850000000000004125 UNION ALL
    SELECT 1850000000000050666, 'https://www.lg.com/content/dam/channel/wcms/uk/images/laptops/lg-com_16z90s-charcoal_lg-gram_pc_20241/gallery/03-zoom/gram-16z90s-g-mobilezoom-09.jpg', 0, 1, 1850000000000003042, 1850000000000004126 UNION ALL
    SELECT 1850000000000050667, 'https://www.lg.com/content/dam/channel/wcms/uk/lg-gram/17z90sp-e-aa78a1/gallery/mobilezoom/gram-pro-17z90sp-b-mobilezoom-01.jpg', 0, 1, 1850000000000003043, 1850000000000004127 UNION ALL
    SELECT 1850000000000050668, 'https://www.lg.com/content/dam/channel/wcms/es/images/ordenadores/17z90sp-e_ad75z_eees_es_c/gallery/17Z90SP-E-AD75Z-1044x1334.jpg', 0, 1, 1850000000000003043, 1850000000000004128 UNION ALL
    SELECT 1850000000000050669, 'https://www.lg.com/content/dam/channel/wcms/ca_en/images/laptops/gram/17z90sp-g-aa75a9/MZ-08.jpg', 0, 1, 1850000000000003043, 1850000000000004129 UNION ALL
    SELECT 1850000000000050670, 'https://lapvip.vn/upload/products/thumb_630x0/razer-blade-14-2024-1710487813.jpg', 0, 1, 1850000000000003044, 1850000000000004130 UNION ALL
    SELECT 1850000000000050671, 'https://www.notebookcheck.com/fileadmin/Notebooks/News/_nc4/Razer_Blade_14_2024_Verkauf.jpg', 0, 1, 1850000000000003044, 1850000000000004131 UNION ALL
    SELECT 1850000000000050672, 'https://thegadgetflow.com/wp-content/uploads/2024/01/Razer-Blade-14-2024-Gaming-Laptop-06-1200x900.jpg', 0, 1, 1850000000000003044, 1850000000000004132 UNION ALL
    SELECT 1850000000000050673, 'https://images.samsung.com/is/image/samsung/p6pim/fr/np940xgk-kg1fr/gallery/fr-galaxy-book4-pro-14-inch-np940-np940xgk-kg1fr-thumb-540836027', 0, 1, 1850000000000003045, 1850000000000004133 UNION ALL
    SELECT 1850000000000050674, 'https://shop.samsung.com/ie/images/products/29576/31031/2000x2000/NP960XGK-KG1UK.png', 0, 1, 1850000000000003045, 1850000000000004134 UNION ALL
    SELECT 1850000000000050675, 'https://m.media-amazon.com/images/I/41L0XZfKz-L._SL500_.jpg', 0, 1, 1850000000000003045, 1850000000000004135 UNION ALL
    SELECT 1850000000000050676, 'https://www.notebookcheck.com/fileadmin/Notebooks/Huawei/MateBook_X_Pro_2024/AKA00461.jpg', 0, 1, 1850000000000003046, 1850000000000004136 UNION ALL
    SELECT 1850000000000050677, 'https://www.notebookcheck.biz/fileadmin/Notebooks/Huawei/MateBook_X_Pro_2024/AKA00508.jpg', 0, 1, 1850000000000003046, 1850000000000004137 UNION ALL
    SELECT 1850000000000050678, 'https://images.fonearena.com/blog/wp-content/uploads/2024/05/HUAWEI-MateBook-X-Pro-2024-features.jpg', 0, 1, 1850000000000003046, 1850000000000004138 UNION ALL
    SELECT 1850000000000050679, 'https://www.apple.com/newsroom/images/2024/05/apple-introduces-m4-chip/article/Apple-M4-chip-iPad-Pro-silver-and-space-black-240507_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003047, 1850000000000004139 UNION ALL
    SELECT 1850000000000050680, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-camera-close-up-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003047, 1850000000000004140 UNION ALL
    SELECT 1850000000000050681, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-Ultra-Retina-XDR-display-2-up-240507_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003047, 1850000000000004141 UNION ALL
    SELECT 1850000000000050682, 'https://cdsassets.apple.com/live/SZLF0YNV/images/sp/111841_ipad-pro-4gen-mainimage.png', 0, 1, 1850000000000003048, 1850000000000004142 UNION ALL
    SELECT 1850000000000050683, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-space-black-2-up-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003048, 1850000000000004143 UNION ALL
    SELECT 1850000000000050684, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-stunning-new-ipad-pro-with-m4-chip-and-apple-pencil-pro/article/Apple-iPad-Pro-hero-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003048, 1850000000000004144 UNION ALL
    SELECT 1850000000000050685, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-hero-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003049, 1850000000000004145 UNION ALL
    SELECT 1850000000000050686, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-color-lineup-240507_photogrid.jpg.large_2x.jpg', 0, 1, 1850000000000003049, 1850000000000004146 UNION ALL
    SELECT 1850000000000050687, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-and-Magic-Keyboard-01-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003049, 1850000000000004147 UNION ALL
    SELECT 1850000000000050688, 'https://store.storeimages.cdn-apple.com/4668/as-images.apple.com/is/ipad-air-finish-select-gallery-202405-13inch-starlight-wifi?wid=1200&hei=630&fmt=jpeg&qlt=95&.v=1713820141470', 0, 1, 1850000000000003050, 1850000000000004148 UNION ALL
    SELECT 1850000000000050689, 'https://www.apple.com/newsroom/images/2024/05/apple-unveils-the-redesigned-11-inch-and-all-new-13-inch-ipad-air-with-m2/article/Apple-iPad-Air-Lock-Screen-240507_big.jpg.large_2x.jpg', 0, 1, 1850000000000003050, 1850000000000004149 UNION ALL
    SELECT 1850000000000050690, 'https://www.apple.com/newsroom/images/2025/03/apple-introduces-ipad-air-with-powerful-m3-chip-and-new-magic-keyboard/article/Apple-iPad-Air-hero-250304_big.jpg.large_2x.jpg', 0, 1, 1850000000000003050, 1850000000000004150 UNION ALL
    SELECT 1850000000000050691, 'https://cdsassets.apple.com/live/SZLF0YNV/images/sp/111840_sp884-ipad-10gen-960.png', 0, 1, 1850000000000003051, 1850000000000004151 UNION ALL
    SELECT 1850000000000050692, 'https://www.apple.com/newsroom/images/product/ipad/standard/Apple-iPad-10th-gen-silver-2up-221018_big.jpg.large.jpg', 0, 1, 1850000000000003051, 1850000000000004152 UNION ALL
    SELECT 1850000000000050693, 'https://cellphones.com.vn/sforum/wp-content/uploads/2022/11/iPad-gen-10-sforum-1.jpg', 0, 1, 1850000000000003051, 1850000000000004153 UNION ALL
    SELECT 1850000000000050694, 'https://images.samsung.com/is/image/samsung/assets/uk/tablets/galaxy-tab-s10/buy/image-gallery/S10_Combo_KV_PC_1600x864.jpg?imbypass=true', 0, 1, 1850000000000003052, 1850000000000004154 UNION ALL
    SELECT 1850000000000050695, 'https://images.samsung.com/is/image/samsung/assets/se/tablets/galaxy-tab-s10/buy/02-image-gallery/S10_Size_KV_PC_1600x864.jpg?imbypass=true', 0, 1, 1850000000000003052, 1850000000000004155 UNION ALL
    SELECT 1850000000000050696, 'https://cdn2.fptshop.com.vn/unsafe/1920x0/filters:format(webp):quality(75)/samsung_galaxy_tab_s10_ultra_5g_2_9f8e9d49ec.jpg', 0, 1, 1850000000000003052, 1850000000000004156 UNION ALL
    SELECT 1850000000000050697, 'https://images.samsung.com/is/image/samsung/assets/nz/tablets/galaxy-tab-s10/buy/S10_APS_KV_PC_1600x864.jpg?imbypass=true', 0, 1, 1850000000000003053, 1850000000000004157 UNION ALL
    SELECT 1850000000000050698, 'https://images.samsung.com/is/image/samsung/assets/ca/tablets/galaxy-tab-s10/buy/Ultra_Color-Selection_Moonstone-Gray_PC_1600x864.png?imbypass=true', 0, 1, 1850000000000003053, 1850000000000004158 UNION ALL
    SELECT 1850000000000050699, 'https://m.media-amazon.com/images/I/61LVFxbwEPL._AC_.jpg', 0, 1, 1850000000000003053, 1850000000000004159 UNION ALL
    SELECT 1850000000000050700, 'https://images.samsung.com/is/image/samsung/assets/id/tablets/galaxy-tab-s9-fe/TabS9FE-FE_KV_MO_720x720.jpg', 0, 1, 1850000000000003054, 1850000000000004160 UNION ALL
    SELECT 1850000000000050701, 'https://image-us.samsung.com/SamsungUS/home/mobile/tablets/all-tablets/092923/s9-fe/gray/1.jpg', 0, 1, 1850000000000003054, 1850000000000004161 UNION ALL
    SELECT 1850000000000050702, 'https://gadgetmtech.com/wp-content/uploads/2023/10/Samsung-Galaxy-Tab-S9-FE-and-S9-FE-Plus.jpg', 0, 1, 1850000000000003054, 1850000000000004162 UNION ALL
    SELECT 1850000000000050703, 'https://images.gizbot.com/img/2023/04/xiaomi-pad-62-1681811262.jpg', 0, 1, 1850000000000003055, 1850000000000004163 UNION ALL
    SELECT 1850000000000050704, 'https://gadget.jagatreview.com/wp-content/uploads/2023/08/Xiaomi-Pad-6-Hadir-di-Indonesia-Tablet-Produktivitas-dan-Hiburan-Terbaik-Seharga-Rp-4999000-1.png', 0, 1, 1850000000000003055, 1850000000000004164 UNION ALL
    SELECT 1850000000000050705, 'https://fdn.gsmarena.com/imgroot/reviews/23/xiaomi-pad-6/lifestyle/-1024w2/gsmarena_009.jpg', 0, 1, 1850000000000003055, 1850000000000004165 UNION ALL
    SELECT 1850000000000050706, 'https://www.unbox.id/wp-content/uploads/2024/05/Xiaomi-Pad-6s-Pro-12.4_1a.jpg', 0, 1, 1850000000000003056, 1850000000000004166 UNION ALL
    SELECT 1850000000000050707, 'https://fdn.gsmarena.com/imgroot/reviews/24/xiaomi-pad-6s-pro-12-4/lifestyle/-1200w5/gsmarena_015.jpg', 0, 1, 1850000000000003056, 1850000000000004167 UNION ALL
    SELECT 1850000000000050708, 'https://cdn.mobilecity.vn/mobilecity-vn/images/2024/02/xiaomi-pad-6s-pro-001.jpg.webp', 0, 1, 1850000000000003056, 1850000000000004168 UNION ALL
    SELECT 1850000000000050709, 'https://www.bigbuy.eu/5327290/tablet-lenovo-tab-p12-12-7-octa-core-mediatek-dimensity-7050-8-gb-ram-256-gb-grey_1042926.jpg', 0, 1, 1850000000000003057, 1850000000000004169 UNION ALL
    SELECT 1850000000000050710, 'https://fdn2.gsmarena.com/vv/pics/lenovo/tab-p12-1.jpg', 0, 1, 1850000000000003057, 1850000000000004170 UNION ALL
    SELECT 1850000000000050711, 'https://i.gadgets360cdn.com/large/Lenovo_Tab_P12_main_1690468332168.jpg', 0, 1, 1850000000000003057, 1850000000000004171 UNION ALL
    SELECT 1850000000000050712, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-152944006/huawei_huawei_matepad_pro_13-2-_tablet_-_2-8k_oled_-_144hz_-_touchpad_keyboar_full01_plx0jmor.jpg', 0, 1, 1850000000000003058, 1850000000000004172 UNION ALL
    SELECT 1850000000000050713, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-152787348/huawei_huawei_matepad_pro_13-2-inch_-_garansi_resmi_full01_fl9raq50.jpg', 0, 1, 1850000000000003058, 1850000000000004173 UNION ALL
    SELECT 1850000000000050714, 'https://consumer.huawei.com/content/dam/huawei-cbg-site/common/mkt/pdp/tablets/matepad-pro-13-2/img/hero/en-kv/huawei-matepad-pro-13-2-kv.jpg', 0, 1, 1850000000000003058, 1850000000000004174 UNION ALL
    SELECT 1850000000000050715, 'https://multimercadoec.com/wp-content/uploads/2026/11/Audifonos-diadema-Sony-WH-1000XM5.png', 0, 1, 1850000000000003059, 1850000000000004175 UNION ALL
    SELECT 1850000000000050716, 'https://d.newsweek.com/en/full/2032962/sony-wh-1000xm5.jpg', 0, 1, 1850000000000003059, 1850000000000004176 UNION ALL
    SELECT 1850000000000050717, 'https://dimensiva.com/wp-content/uploads/edd/2024/01/wh-1000xm5-headphones-by-sony-1024x1024.jpg', 0, 1, 1850000000000003059, 1850000000000004177 UNION ALL
    SELECT 1850000000000050718, 'https://www.androidauthority.com/wp-content/uploads/2023/06/Sony-WF-1000XM5-leaked-render.jpg', 0, 1, 1850000000000003060, 1850000000000004178 UNION ALL
    SELECT 1850000000000050719, 'https://fdn.gsmarena.com/imgroot/news/23/09/sony-wf-1000-xm5-review/gsmarena_100.jpg', 0, 1, 1850000000000003060, 1850000000000004179 UNION ALL
    SELECT 1850000000000050720, 'https://i5.walmartimages.com/seo/Sony-WF-1000XM5-The-Best-Truly-Wireless-Noise-Canceling-Earbuds-Black_099a3dba-4a0f-448a-aeb4-dce9d0f66248.f48b4c06c8a233dd30466389ab6d0ffc.jpeg?odnHeight=600&odnWidth=600&odnBg=FFFFFF', 0, 1, 1850000000000003060, 1850000000000004180
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 9: Ảnh cấp biến thể (SKU) (1850000000000050721..1850000000000050810) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050721, 'https://images.khmer24.co/25-08-21/sony-ult-wear-329891175576231550671291-b.jpg', 0, 1, 1850000000000003061, 1850000000000004181 UNION ALL
    SELECT 1850000000000050722, 'https://sony.scene7.com/is/image/sonyglobalsolutions/ult_wear_2-1?$originalDimensions$', 0, 1, 1850000000000003061, 1850000000000004182 UNION ALL
    SELECT 1850000000000050723, 'https://cdn.pokde.net/wp-content/uploads/2024/07/sony-ult-box.jpg', 0, 1, 1850000000000003061, 1850000000000004183 UNION ALL
    SELECT 1850000000000050724, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/airpods-pro-2.png', 0, 1, 1850000000000003062, 1850000000000004184 UNION ALL
    SELECT 1850000000000050725, 'https://www.apple.com/newsroom/images/2023/09/apple-introduces-new-airpods-pro-2nd-generation/article/Apple-AirPods-Pro-2nd-generation-USB-C-connection-demo-230912_big.jpg.large_2x.jpg', 0, 1, 1850000000000003062, 1850000000000004185 UNION ALL
    SELECT 1850000000000050726, 'https://cdn.tgdd.vn/Products/Images/54/315014/tai-nghe-bluetooth-airpods-pro-gen-2-magsafe-charge-usb-c-apple-mtjv3-4-1.jpg', 0, 1, 1850000000000003062, 1850000000000004186 UNION ALL
    SELECT 1850000000000050727, 'https://cdsassets.apple.com/live/7WUAS350/images/tech-specs/121204-airpods-4-anc.png', 0, 1, 1850000000000003063, 1850000000000004187 UNION ALL
    SELECT 1850000000000050728, 'https://www.apple.com/v/airpods-4/a/images/overview/welcome/hero__1z1ep1te3eq2_xlarge.jpg', 0, 1, 1850000000000003063, 1850000000000004188 UNION ALL
    SELECT 1850000000000050729, 'https://www.apple.com/newsroom/images/2024/09/apple-introduces-airpods-4/article/Apple-AirPods-hero-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003063, 1850000000000004189 UNION ALL
    SELECT 1850000000000050730, 'https://www.apple.com/v/airpods-max/i/images/overview/welcome/max-loop_startframe__c0vn1ukmh7ma_xlarge.jpg', 0, 1, 1850000000000003064, 1850000000000004190 UNION ALL
    SELECT 1850000000000050731, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/be666bc6-464a-406d-a83e-e1458b995ea9.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003064, 1850000000000004191 UNION ALL
    SELECT 1850000000000050732, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/701f9bd5-32f6-4fbb-ac3d-b977df167b74.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003064, 1850000000000004192 UNION ALL
    SELECT 1850000000000050733, 'https://images.samsung.com/tr/galaxy-buds3-pro/feature/galaxy-buds3-pro-welcome-light-pc.jpg', 0, 1, 1850000000000003065, 1850000000000004193 UNION ALL
    SELECT 1850000000000050734, 'https://images.samsung.com/in/galaxy-buds3-pro/feature/galaxy-buds3-pro-new-design-colorchip-silver01-mo.jpg', 0, 1, 1850000000000003065, 1850000000000004194 UNION ALL
    SELECT 1850000000000050735, 'https://images.samsung.com/in/galaxy-buds3-pro/feature/galaxy-buds3-pro-highlight-slide01-endframe-mo.jpg', 0, 1, 1850000000000003065, 1850000000000004195 UNION ALL
    SELECT 1850000000000050736, 'https://districtm.vn/wp-content/uploads/2024/04/Marshall-Major-V-Black-7.jpg', 0, 1, 1850000000000003066, 1850000000000004196 UNION ALL
    SELECT 1850000000000050737, 'https://districtm.vn/wp-content/uploads/2024/04/Marshall-major-V.jpg', 0, 1, 1850000000000003066, 1850000000000004197 UNION ALL
    SELECT 1850000000000050738, 'https://lmt-web.mstatic.lv/eshop/32795/1-marshall-major-v.png', 0, 1, 1850000000000003066, 1850000000000004198 UNION ALL
    SELECT 1850000000000050739, 'https://images.ctfassets.net/javen7msabdh/6P79mhgkHSMfh5F98H7UhR/b8c6074d23e41e721f895e70746b5445/marshall-motif-anc-black.jpg', 0, 1, 1850000000000003067, 1850000000000004199 UNION ALL
    SELECT 1850000000000050740, 'https://www.penboxshop.com/wp-content/uploads/2024/01/marshall-motif-ii-anc-black-1.jpg', 0, 1, 1850000000000003067, 1850000000000004200 UNION ALL
    SELECT 1850000000000050741, 'https://cdn.tgdd.vn/Products/Images/54/325340/tai-nghe-bluetooth-tws-marshall-motif-ii-a-n-c-den-5.jpg', 0, 1, 1850000000000003067, 1850000000000004201 UNION ALL
    SELECT 1850000000000050742, 'https://inbox.ph/wp-content/uploads/2024/01/MARSHALL-MONITOR-II-A.N.C.-1-850x850.jpg', 0, 1, 1850000000000003068, 1850000000000004202 UNION ALL
    SELECT 1850000000000050743, 'https://inbox.ph/wp-content/uploads/2024/01/MARSHALL-MONITOR-II-A.N.C.-2-850x850.jpg', 0, 1, 1850000000000003068, 1850000000000004203 UNION ALL
    SELECT 1850000000000050744, 'https://marshall-official.ru/wp-content/uploads/2024/02/MONITOR-II-A.N.C.jpg', 0, 1, 1850000000000003068, 1850000000000004204 UNION ALL
    SELECT 1850000000000050745, 'https://enjoyvideogames.com.co/wp-content/uploads/2026/12/logitech-g-pro-x-2-lightspeed-white-g5_square_full.jpg', 0, 1, 1850000000000003069, 1850000000000004205 UNION ALL
    SELECT 1850000000000050746, 'https://blog.bestbuy.ca/wp-content/uploads/2023/06/Logitech-G-Pro-X-2-Lightspeed-headset-review-Banner.jpg?is-pending-load=1', 0, 1, 1850000000000003069, 1850000000000004206 UNION ALL
    SELECT 1850000000000050747, 'https://enjoyvideogames.com.co/wp-content/uploads/2026/12/logitech-g-pro-x-2-lightspeed-white-g4_square_full.jpg', 0, 1, 1850000000000003069, 1850000000000004207 UNION ALL
    SELECT 1850000000000050748, 'https://www.custompc.com/wp-content/sites/custompc/2023/04/Razer-Blackshark-V2-Pro-2023-01.jpg', 0, 1, 1850000000000003070, 1850000000000004208 UNION ALL
    SELECT 1850000000000050749, 'https://techaeris.com/wp-content/uploads/2023/07/Razer-BlackShark-V2-Pro-2023-review-03.jpg', 0, 1, 1850000000000003070, 1850000000000004209 UNION ALL
    SELECT 1850000000000050750, 'https://www.pcgamesn.com/wp-content/sites/pcgamesn/2023/04/razer-blackshark-v2-pro-2023-review-price-01.jpg', 0, 1, 1850000000000003070, 1850000000000004210 UNION ALL
    SELECT 1850000000000050751, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-buds-5/pc/img20.jpg', 0, 1, 1850000000000003071, 1850000000000004211 UNION ALL
    SELECT 1850000000000050752, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-buds-5/pc/img34.jpeg', 0, 1, 1850000000000003071, 1850000000000004212 UNION ALL
    SELECT 1850000000000050753, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-buds-5/pc/img14.jpg', 0, 1, 1850000000000003071, 1850000000000004213 UNION ALL
    SELECT 1850000000000050754, 'https://consumer.huawei.com/content/dam/huawei-cbg-site/common/mkt/pdp/admin-image/headphones/freebuds-pro-3/specs/specs.png', 0, 1, 1850000000000003072, 1850000000000004214 UNION ALL
    SELECT 1850000000000050755, 'https://www.vopmart.com/media/wysiwyg/Huawei/FreeBuds/huawei-freebuds-pro-3-review-2.jpg', 0, 1, 1850000000000003072, 1850000000000004215 UNION ALL
    SELECT 1850000000000050756, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/headphones/freebuds-pro-3/images/huawei-freebuds-pro-3-case.jpg', 0, 1, 1850000000000003072, 1850000000000004216 UNION ALL
    SELECT 1850000000000050757, 'https://marshall-official.ru/wp-content/uploads/2024/02/STANMORE-III-cream-700x715.jpg', 0, 1, 1850000000000003073, 1850000000000004217 UNION ALL
    SELECT 1850000000000050758, 'https://mediam.dotlife.store/media/catalog/product/cache/3b7e899159f673788675d87d1d929a98/m/a/marshall_stanmore_iii_cpw_.009.jpeg', 0, 1, 1850000000000003073, 1850000000000004218 UNION ALL
    SELECT 1850000000000050759, 'https://thumbnail.image.rakuten.co.jp/@0_mall/marshall-official/cabinet/home_speakers/stanmore3/imgrc0101554713.jpg', 0, 1, 1850000000000003073, 1850000000000004219 UNION ALL
    SELECT 1850000000000050760, 'https://youget.pt/324357-large_default/coluna-portatil-marshall-emberton-ii-20w-preto.jpg', 0, 1, 1850000000000003074, 1850000000000004220 UNION ALL
    SELECT 1850000000000050761, 'https://audiodream-shop.me/wp-content/uploads/2023/05/marshall-emberton-ii-1.jpg', 0, 1, 1850000000000003074, 1850000000000004221 UNION ALL
    SELECT 1850000000000050762, 'https://image.anhducdigital.vn/di-dong/loa-di-dong/loa-marshall/marshall-emberton-ii/marshall-emberton-ii-06.jpg', 0, 1, 1850000000000003074, 1850000000000004222 UNION ALL
    SELECT 1850000000000050763, 'https://www.penboxshop.com/wp-content/uploads/2024/09/Marshall-acton-iii-brown-13.jpg', 0, 1, 1850000000000003075, 1850000000000004223 UNION ALL
    SELECT 1850000000000050764, 'https://marshall-official.ru/wp-content/uploads/2024/02/ACTON-III-black.jpg', 0, 1, 1850000000000003075, 1850000000000004224 UNION ALL
    SELECT 1850000000000050765, 'https://sm.pcmag.com/t/pcmag_au/review/m/marshall-a/marshall-acton-iii_w72q.3840.jpg', 0, 1, 1850000000000003075, 1850000000000004225 UNION ALL
    SELECT 1850000000000050766, 'https://www.marshallheadphones.com/dw/image/v2/BCQL_PRD/on/demandware.static/-/Sites-zs-master-catalog/default/dwf77539b0/images/marshall/speakers/kilburn-ii/black-brass/large/marshall-kilburn-ii-black-brass-02.png?sw=1120&sh=1120&sm=fit', 0, 1, 1850000000000003076, 1850000000000004226 UNION ALL
    SELECT 1850000000000050767, 'https://www.marshallheadphones.com/dw/image/v2/BCQL_PRD/on/demandware.static/-/Sites-zs-master-catalog/default/dwff98c465/images/marshall/speakers/kilburn-ii/black-brass/large/marshall-kilburn-ii-black-brass-04.png?sw=1120&sh=1120&sm=fit', 0, 1, 1850000000000003076, 1850000000000004227 UNION ALL
    SELECT 1850000000000050768, 'https://www.marshallheadphones.com/on/demandware.static/-/Sites-zs-master-catalog/default/dw1c415cf5/images/marshall/speakers/kilburn-ii/high-res/new-pos-marshall-kilburn-ii-black-02.png', 0, 1, 1850000000000003076, 1850000000000004228 UNION ALL
    SELECT 1850000000000050769, 'https://sm.pcmag.com/t/pcmag_me/review/s/sony-ult-f/sony-ult-field-1_t3bu.1920.jpg', 0, 1, 1850000000000003077, 1850000000000004229 UNION ALL
    SELECT 1850000000000050770, 'https://sony.scene7.com/is/image/sonyglobalsolutions/SRS-ULT10-Primary_image_black?$categorypdpnav$&fmt=png-alpha', 0, 1, 1850000000000003077, 1850000000000004230 UNION ALL
    SELECT 1850000000000050771, 'https://sony.scene7.com/is/image/sonyglobalsolutions/ult_field_1_2-1?$originalDimensions$&fmt=png-alpha', 0, 1, 1850000000000003077, 1850000000000004231 UNION ALL
    SELECT 1850000000000050772, 'https://sony.scene7.com/is/image/sonyglobalsolutions/Primary_image_1200-9?$categorypdpnav$&fmt=png-alpha', 0, 1, 1850000000000003078, 1850000000000004232 UNION ALL
    SELECT 1850000000000050773, 'https://api.priceinkenya.com/media/145460/conversions/SONY-SRS-XV800-original.webp', 0, 1, 1850000000000003078, 1850000000000004233 UNION ALL
    SELECT 1850000000000050774, 'https://fullspecs.net/images/products/5132_0_sony-srs-xv800-3d6550f3d2c8a39538483d5aaead9adb.jpg', 0, 1, 1850000000000003078, 1850000000000004234 UNION ALL
    SELECT 1850000000000050775, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-sound-outdoor/PC/super_high.png', 0, 1, 1850000000000003079, 1850000000000004235 UNION ALL
    SELECT 1850000000000050776, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-sound-outdoor/PC/4e8d114a8e83c049db128803d11ad9.jpg', 0, 1, 1850000000000003079, 1850000000000004236 UNION ALL
    SELECT 1850000000000050777, 'https://gadget.jagatreview.com/wp-content/uploads/2024/04/xiaomi-sound-outdoor.webp', 0, 1, 1850000000000003079, 1850000000000004237 UNION ALL
    SELECT 1850000000000050778, 'https://www.lg.com/content/dam/channel/wcms/pt/project_he/2024_audio_marketingcontent/2024-audio-marketing-comm--contents/xboom-go_xg7-digital-contents/feature/mobile/AV-XG7QBK-Mobile-01-KV.jpg', 0, 1, 1850000000000003080, 1850000000000004238 UNION ALL
    SELECT 1850000000000050779, 'https://www.lg.com/content/dam/channel/wcms/pt/project_he/2024_audio_marketingcontent/2024-audio-marketing-comm--contents/xboom-go_xg7-digital-contents/gallery/01-gallery/XG7QBK-Gallery-06.jpg/jcr:content/renditions/thum-1600x1062.jpeg', 0, 1, 1850000000000003080, 1850000000000004239 UNION ALL
    SELECT 1850000000000050780, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/l/g/lg_xboom_go_xg7qbk_2.png', 0, 1, 1850000000000003080, 1850000000000004240 UNION ALL
    SELECT 1850000000000050781, 'https://resource.logitech.com/w_1800,h_1800,c_limit,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/keyboards/mx-mechanical/split-update/mx-mechanical-keyboard-intro.jpg?v=1', 0, 1, 1850000000000003081, 1850000000000004241 UNION ALL
    SELECT 1850000000000050782, 'https://media.karousell.com/media/photos/products/2023/4/5/original_logitech_mx_mechanica_1680686736_c8197878', 0, 1, 1850000000000003081, 1850000000000004242 UNION ALL
    SELECT 1850000000000050783, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/MTA-52875933/logitech_logitech_mx_mechanical_mini_tactile_keyboard_wireless_bluetooth_backlit_full02_gnn1mkur.jpeg', 0, 1, 1850000000000003081, 1850000000000004243 UNION ALL
    SELECT 1850000000000050784, 'https://resource.logitech.com/w_1440,h_660,ar_24:11,c_fill,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/keyboards/mx-keys-s/logi-mx-keys-s-intro.jpg', 0, 1, 1850000000000003082, 1850000000000004244 UNION ALL
    SELECT 1850000000000050785, 'https://img.evetech.co.za/repository/ProductImages/logitech-mx-keys-s-wireless-keyboard-graphite-keyboards-1500px-v1.webp', 0, 1, 1850000000000003082, 1850000000000004245 UNION ALL
    SELECT 1850000000000050786, 'https://scale.coolshop-cdn.com/product-media.coolshop-cdn.com/23G4TB/748792cd9d63410890f8e159653e9d75.png/f/logitech-mx-keys-s-performance-combo-keyboard-and-mouse-set.png', 0, 1, 1850000000000003082, 1850000000000004246 UNION ALL
    SELECT 1850000000000050787, 'https://img.evetech.co.za/repository/ProductImages/logitech-g-pro-x-tkl-lightspeed-gaming-keyboard-1800px-v001.webp', 0, 1, 1850000000000003083, 1850000000000004247 UNION ALL
    SELECT 1850000000000050788, 'https://etrade.lt/cache/images/products/5/1991035/logitech-g-pro-x-tkl-lightspeed-tactile-nordisk-8-625x625_0.jpeg', 0, 1, 1850000000000003083, 1850000000000004248 UNION ALL
    SELECT 1850000000000050789, 'https://etrade.lt/cache/images/products/5/1991035/logitech-g-pro-x-tkl-lightspeed-tactile-nordisk-1-625x625_0.jpeg', 0, 1, 1850000000000003083, 1850000000000004249 UNION ALL
    SELECT 1850000000000050790, 'https://resource.logitech.com/content/dam/logitech/en/products/keyboards/pebble-keys-2-k380s/gallery/pebble-keys-2-k380s-top-tonal-graphite-gallery-us.png', 0, 1, 1850000000000003084, 1850000000000004250 UNION ALL
    SELECT 1850000000000050791, 'https://dimensiva.com/wp-content/uploads/edd/2024/04/pebble-keys-2-k380s-keyboard-by-logitech-1000x999.jpg', 0, 1, 1850000000000003084, 1850000000000004251 UNION ALL
    SELECT 1850000000000050792, 'https://nvs.tn-cdn.net/2023/09/ban-phim-logitech-pebble-keys-2-k380s.jpg', 0, 1, 1850000000000003084, 1850000000000004252 UNION ALL
    SELECT 1850000000000050793, 'https://h3v2h5f6.delivery.rocketcdn.me/wp-content/uploads/2024/08/test-razer-huntsman-v3-pro-tenkeyless-56-1536x1024.jpg', 0, 1, 1850000000000003085, 1850000000000004253 UNION ALL
    SELECT 1850000000000050794, 'https://assets2.razerzone.com/images/pnx.assets/f2ba430b48cc45a90075a905e0eac073/razer-huntsman-v3-pro-ogimage-1200x630-v2.webp', 0, 1, 1850000000000003085, 1850000000000004254 UNION ALL
    SELECT 1850000000000050795, 'https://www.notebookcheck-tr.com/fileadmin/_processed_/f/3/csm_RazerHuntsmanV3Pro8KHzPackaging50_be6e9f259d.jpg', 0, 1, 1850000000000003085, 1850000000000004255 UNION ALL
    SELECT 1850000000000050796, 'https://freshzofficial.com/wp-content/uploads/2023/08/Razer-BlackWidow-V4-75-1024x576.jpg', 0, 1, 1850000000000003086, 1850000000000004256 UNION ALL
    SELECT 1850000000000050797, 'https://azaudio.vn/wp-content/uploads/2025/02/razer-blackwidow-v4-75-phantom-green-edition-1.jpg', 0, 1, 1850000000000003086, 1850000000000004257 UNION ALL
    SELECT 1850000000000050798, 'https://product.hstatic.net/200000320233/product/75949_ban_phim_co_co_day_razer_blackwidow_v4_75_rgb_white_edition_3_b7ae097df5a942a6a5c891ed631b321a.jpg', 0, 1, 1850000000000003086, 1850000000000004258 UNION ALL
    SELECT 1850000000000050799, 'https://dlcdnwebimgs.asus.com/files/media/2C7F3DE4-F638-4ED3-8A25-83ABBBFF5F3F/v1/img/video/ROG-Azoth-Moonlight-White-Product-Video-thumbnail.jpg', 0, 1, 1850000000000003087, 1850000000000004259 UNION ALL
    SELECT 1850000000000050800, 'https://dlcdnwebimgs.asus.com/files/media/2C7F3DE4-F638-4ED3-8A25-83ABBBFF5F3F/v1/img/video/ROG-Azoth-product-video-thumbnail.jpg', 0, 1, 1850000000000003087, 1850000000000004260 UNION ALL
    SELECT 1850000000000050801, 'https://dlcdnwebimgs.asus.com/files/media/202605/e6c62112-0078-45c8-98d6-c8e4d6c4343e/v1/img/design/13.jpg', 0, 1, 1850000000000003087, 1850000000000004261 UNION ALL
    SELECT 1850000000000050802, 'https://dlcdnwebimgs.asus.com/files/media/3F98C626-65EF-4A7A-9EB4-8EFA04C0B6B3/v1/img/video/rog-strix-scope-ii-96-wireless-unboxing-video.jpg', 0, 1, 1850000000000003088, 1850000000000004262 UNION ALL
    SELECT 1850000000000050803, 'https://dlcdnwebimgs.asus.com/gain/9E1FA5D0-65AB-4188-84DE-A80058422939', 0, 1, 1850000000000003088, 1850000000000004263 UNION ALL
    SELECT 1850000000000050804, 'https://dlcdnwebimgs.asus.com/files/media/c7d69bcf-4b4a-46aa-8194-acf5919f55a0/v1/img/video/ROG-Scope-II-96-thumbnail.jpg', 0, 1, 1850000000000003088, 1850000000000004264 UNION ALL
    SELECT 1850000000000050805, 'https://down-my.img.susercontent.com/file/1e03ec3921693209a9d4c471f40ba0b9', 0, 1, 1850000000000003089, 1850000000000004265 UNION ALL
    SELECT 1850000000000050806, 'https://techwarehouse.co.th/media/d06c3b80456e2aaba1da8b26aa6fdb68.webp', 0, 1, 1850000000000003089, 1850000000000004266 UNION ALL
    SELECT 1850000000000050807, 'https://sm.pcmag.com/t/pcmag_gr/photo/default/hyper-x-alloy-origins-review_pe41.1920.jpg', 0, 1, 1850000000000003089, 1850000000000004267 UNION ALL
    SELECT 1850000000000050808, 'https://xiaomilaocai.vn/wp-content/uploads/2022/09/ban-phim-khong-day-MIIIW-Keyboard-Air-01.jpg', 0, 1, 1850000000000003090, 1850000000000004268 UNION ALL
    SELECT 1850000000000050809, 'https://portal.motionview.com.bd/ck_upload/414_Xiaomi_Jiuxun_60_in_1_Kit_Household_Hand_Toolbox_3.webp', 0, 1, 1850000000000003090, 1850000000000004269 UNION ALL
    SELECT 1850000000000050810, 'https://product.hstatic.net/200000547251/product/bo-dung-cu-sua-chua-gia-dung-da-nang-xiaomi-miiiw-2_d56f08efd89c41fa9ee6f97cd4be5634_master.jpg', 0, 1, 1850000000000003090, 1850000000000004270
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 10: Ảnh cấp biến thể (SKU) (1850000000000050811..1850000000000050900) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050811, 'https://resource.logitech.com/c_fill,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/mice/mx-master-3s/migration-assets-for-delorean-2025/gallery/mx-master-3s-top-view-graphite.png', 0, 1, 1850000000000003091, 1850000000000004271 UNION ALL
    SELECT 1850000000000050812, 'https://media.karousell.com/media/photos/products/2026/11/30/logitech_mx_master_3s_performa_1796049182_74ebd60c_progressive.jpg', 0, 1, 1850000000000003091, 1850000000000004272 UNION ALL
    SELECT 1850000000000050813, 'https://www.mld-service.eu/wp-content/uploads/2023/02/Logitech-MX-Master-3S-F02-1.jpg', 0, 1, 1850000000000003091, 1850000000000004273 UNION ALL
    SELECT 1850000000000050814, 'https://consumersave.co.nz/images/product/mouse-logitech-mx-anywhere-3s-graphite-bluetooth-pn910-006932.jpg', 0, 1, 1850000000000003092, 1850000000000004274 UNION ALL
    SELECT 1850000000000050815, 'https://content.jdc.co.th/api/media/public/28788eaf947b36a1edcab81e26a05c94/logitech-mx-anywhere-3s-for-business-910-006960.webp?v=640', 0, 1, 1850000000000003092, 1850000000000004275 UNION ALL
    SELECT 1850000000000050816, 'https://content.jdc.co.th/api/media/public/61da7b458fa32c6eec5fd7423b8557ec/logitech-mx-anywhere-3s-for-business-910-006960.webp', 0, 1, 1850000000000003092, 1850000000000004276 UNION ALL
    SELECT 1850000000000050817, 'https://techubme.com/wp-content/uploads/2024/07/logitech_Pro_X_Super_light_2.png', 0, 1, 1850000000000003093, 1850000000000004277 UNION ALL
    SELECT 1850000000000050818, 'https://resource.logitechg.com/d_transparent.gif/content/dam/gaming/en/products/pro-x-superlight-2/gallery-5-pro-x-superlight-2-gaming-mouse-magenta.png', 0, 1, 1850000000000003093, 1850000000000004278 UNION ALL
    SELECT 1850000000000050819, 'https://resource.logitechg.com/d_transparent.gif/content/dam/gaming/en/products/pro-x-superlight-2-dex/gallery/pro-x-superlight-2-dex-black-gallery-1.png', 0, 1, 1850000000000003093, 1850000000000004279 UNION ALL
    SELECT 1850000000000050820, 'https://content.jdc.co.th/api/media/public/e7afb02de092f4fe1a90c1f3617eb5b2/logitech-lift-for-business-910-006497.webp', 0, 1, 1850000000000003094, 1850000000000004280 UNION ALL
    SELECT 1850000000000050821, 'https://content.jdc.co.th/api/media/public/3381f5054f535d1e8ad3feed7c13fe1e/logitech-lift-for-business-910-006497.webp', 0, 1, 1850000000000003094, 1850000000000004281 UNION ALL
    SELECT 1850000000000050822, 'https://content.jdc.co.th/api/media/public/e9c9050da567318c94c6323953e73b44/logitech-lift-for-business-910-006497.webp', 0, 1, 1850000000000003094, 1850000000000004282 UNION ALL
    SELECT 1850000000000050823, 'https://www.overclockers.ua/peripheral/razer-viper-v3-pro/01-big-razer-viper-v3-pro.jpg', 0, 1, 1850000000000003095, 1850000000000004283 UNION ALL
    SELECT 1850000000000050824, 'https://tandoanh.vn/wp-content/uploads/2024/06/Razer-Viper-V3-Pro-H1.jpg', 0, 1, 1850000000000003095, 1850000000000004284 UNION ALL
    SELECT 1850000000000050825, 'https://www.overclockers.ua/peripheral/razer-viper-v3-pro/02-razer-viper-v3-pro.jpg', 0, 1, 1850000000000003095, 1850000000000004285 UNION ALL
    SELECT 1850000000000050826, 'https://uwbestekoop.nl/wp-content/uploads/2026/12/razer-deathadder-v3-pro-fortnite-edition-4773c01fdf-1024x701.jpg', 0, 1, 1850000000000003096, 1850000000000004286 UNION ALL
    SELECT 1850000000000050827, 'https://www.noxgaming.ca/wp-content/uploads/2026/12/razer-white-esports-keyboard-mouse-and-headset-bundle-huntsman-mini-deathadder-v3-pro-barracuda-x-03-600x600.webp', 0, 1, 1850000000000003096, 1850000000000004287 UNION ALL
    SELECT 1850000000000050828, 'https://i0.wp.com/tecsys.com.uy/wp-content/uploads/2026/11/Mouse_Razer_DeathAdder_V3_Ergon_mico_3.jpg?fit=1200%2C1200&ssl=1', 0, 1, 1850000000000003096, 1850000000000004288 UNION ALL
    SELECT 1850000000000050829, 'https://www.asus.com/media/global/SKU/90MP03K0-BRCA00/tu9sor24lx7vstgp.jpg', 0, 1, 1850000000000003097, 1850000000000004289 UNION ALL
    SELECT 1850000000000050830, 'https://dlcdnwebimgs.asus.com/files/media/E15AA0D3-A88E-4B0C-808E-480AF705AA2B/v1/img/more.jpg', 0, 1, 1850000000000003097, 1850000000000004290 UNION ALL
    SELECT 1850000000000050831, 'https://dlcdnwebimgs.asus.com/files/media/E15AA0D3-A88E-4B0C-808E-480AF705AA2B/v1/img/video/post-1.jpg', 0, 1, 1850000000000003097, 1850000000000004291 UNION ALL
    SELECT 1850000000000050832, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/a32d33da-ce56-4bda-aa7e-4feac910be40.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003098, 1850000000000004292 UNION ALL
    SELECT 1850000000000050833, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/538e0acf-b292-413c-afa4-22ee6c01035d.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003098, 1850000000000004293 UNION ALL
    SELECT 1850000000000050834, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/e6082b16-d120-46f9-9e7c-09b564dce8c2.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003098, 1850000000000004294 UNION ALL
    SELECT 1850000000000050835, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-dual-mode-wireless-mouse-2/pc/1919.jpg', 0, 1, 1850000000000003099, 1850000000000004295 UNION ALL
    SELECT 1850000000000050836, 'https://storage.irshad.az/products/94160/xiaomi-mi-dual-mode-wireless-mouse-silent-edition-white-3.jpg', 0, 1, 1850000000000003099, 1850000000000004296 UNION ALL
    SELECT 1850000000000050837, 'https://www.syntech.co.za/wp-content/uploads/2024/12/Xiaomi_BHR8849GL_wr_01a.jpg', 0, 1, 1850000000000003099, 1850000000000004297 UNION ALL
    SELECT 1850000000000050838, 'https://i.dell.com/sites/csimages/Video_Imagery/all/ms7421w-thumbnail.jpg', 0, 1, 1850000000000003100, 1850000000000004298 UNION ALL
    SELECT 1850000000000050839, 'https://i.dell.com/is/image/DellContent/content/dam/ss2/product-images/dell-client-products/peripherals/mouse/dell-premier-rechargable-ms7421-glacier-graphite/pdp/mouse-ms7421w-pdp-module-6.psd?qlt=95&fit=constrain%2c1&hei=400&wid=965&fmt=jpg', 0, 1, 1850000000000003100, 1850000000000004299 UNION ALL
    SELECT 1850000000000050840, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/_/c/_chuot-khong-day-bluetooth-dell-premier-rechargeable.png', 0, 1, 1850000000000003100, 1850000000000004300 UNION ALL
    SELECT 1850000000000050841, 'https://m.media-amazon.com/images/I/71Y+IhJ1vxL._AC_.jpg', 0, 1, 1850000000000003101, 1850000000000004301 UNION ALL
    SELECT 1850000000000050842, 'https://m.media-amazon.com/images/I/71n0KOE9zhL._AC_.jpg', 0, 1, 1850000000000003101, 1850000000000004302 UNION ALL
    SELECT 1850000000000050843, 'https://m.media-amazon.com/images/I/81yGt-oGTPL._AC_.jpg', 0, 1, 1850000000000003101, 1850000000000004303 UNION ALL
    SELECT 1850000000000050844, 'https://m.media-amazon.com/images/I/61ijE-prqQL._AC_SL1000_.jpg', 0, 1, 1850000000000003102, 1850000000000004304 UNION ALL
    SELECT 1850000000000050845, 'https://m.media-amazon.com/images/I/81tJzhSEJQL._AC_SL1500_.jpg', 0, 1, 1850000000000003102, 1850000000000004305 UNION ALL
    SELECT 1850000000000050846, 'https://m.media-amazon.com/images/I/815QEwCf2iL._AC_.jpg', 0, 1, 1850000000000003102, 1850000000000004306 UNION ALL
    SELECT 1850000000000050847, 'https://i.dell.com/sites/csimages/Video_Imagery/all/pseries-family-p2425h-video-thumb-update.png', 0, 1, 1850000000000003103, 1850000000000004307 UNION ALL
    SELECT 1850000000000050848, 'https://m.media-amazon.com/images/I/712npBXwO6L._AC_.jpg', 0, 1, 1850000000000003103, 1850000000000004308 UNION ALL
    SELECT 1850000000000050849, 'https://m.media-amazon.com/images/I/81r4H4+w+FL._SL1500_.jpg', 0, 1, 1850000000000003103, 1850000000000004309 UNION ALL
    SELECT 1850000000000050850, 'https://www.lg.com/content/dam/channel/wcms/mx/images/monitores/27gr95qe-b_awm_enms_mx_c/gallery/DZ-03.jpg', 0, 1, 1850000000000003104, 1850000000000004310 UNION ALL
    SELECT 1850000000000050851, 'https://www.lg.com/content/dam/channel/wcms/au/it-computing/ultragear-monitor/27gs95qe-feature-content/gallery/03-zoom/ultragear-27gs95qe-mobilezoom-09.jpg', 0, 1, 1850000000000003104, 1850000000000004311 UNION ALL
    SELECT 1850000000000050852, 'https://www.lg.com/content/dam/channel/wcms/au/it-computing/ultragear-monitor/27gs95qe-feature-content/gallery/03-zoom/ultragear-27gs95qe-mobilezoom-13.jpg', 0, 1, 1850000000000003104, 1850000000000004312 UNION ALL
    SELECT 1850000000000050853, 'https://product.hstatic.net/200000722513/product/lg_27up850k-w_gearvn_1d25f7eb3da4449595213189dc132899_master.jpg', 0, 1, 1850000000000003105, 1850000000000004313 UNION ALL
    SELECT 1850000000000050854, 'https://m.media-amazon.com/images/I/71Svha9Q81L._AC_.jpg', 0, 1, 1850000000000003105, 1850000000000004314 UNION ALL
    SELECT 1850000000000050855, 'https://m.media-amazon.com/images/I/714aVOYqLTL._AC_.jpg', 0, 1, 1850000000000003105, 1850000000000004315 UNION ALL
    SELECT 1850000000000050856, 'https://www.lg.com/content/dam/channel/wcms/br/images/monitores/34wr50qc-b_awzm_essp_br_c/34WR50QC-B-450.png', 0, 1, 1850000000000003106, 1850000000000004316 UNION ALL
    SELECT 1850000000000050857, 'https://www.lg.com/content/dam/channel/wcms/ca_en/images/monitors/34wr50qc-b_acc_enci_ca_en_c/450x450.jpg', 0, 1, 1850000000000003106, 1850000000000004317 UNION ALL
    SELECT 1850000000000050858, 'https://www.lg.com/content/dam/channel/wcms/in/monitors/ultrawide/34wr50qc/feature/ultrawide-34wr50qc-01-1-lg-ultrawide-monitor-curved-m.jpg', 0, 1, 1850000000000003106, 1850000000000004318 UNION ALL
    SELECT 1850000000000050859, 'https://dlcdnwebimgs.asus.com/files/media/96710c2a-7b6c-4994-a06a-47a4004df9c6/v1/img/spec/pd.png', 0, 1, 1850000000000003107, 1850000000000004319 UNION ALL
    SELECT 1850000000000050860, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/a7d772a4-3329-427c-aae2-a237fb7f6852.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003107, 1850000000000004320 UNION ALL
    SELECT 1850000000000050861, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/b76c38b9-4441-4bed-a8b3-fe37f4af5f57.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003107, 1850000000000004321 UNION ALL
    SELECT 1850000000000050862, 'https://dlcdnwebimgs.asus.com/gain/B8E7BBCF-30FF-49BE-AD29-7ED62B901E0A/w1000/h732', 0, 1, 1850000000000003108, 1850000000000004322 UNION ALL
    SELECT 1850000000000050863, 'https://dlcdnwebimgs.asus.com/files/media/48C96C7A-FC27-43E1-B6AC-5A52611F8BDC/v2/images/design-4-copy.webp', 0, 1, 1850000000000003108, 1850000000000004323 UNION ALL
    SELECT 1850000000000050864, 'https://dlcdnwebimgs.asus.com/files/media/48C96C7A-FC27-43E1-B6AC-5A52611F8BDC/v2/images/Seamless-Speed-and-Precision-p-2000.jpg', 0, 1, 1850000000000003108, 1850000000000004324 UNION ALL
    SELECT 1850000000000050865, 'https://img.global.news.samsung.com/au/wp-content/uploads/2023/02/OLED-G8_DL_1.png.jpg', 0, 1, 1850000000000003109, 1850000000000004325 UNION ALL
    SELECT 1850000000000050866, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/9cd745b3-5944-41a8-b1a4-94982fb74334.jpg;maxHeight=1920;maxWidth=900?format=webp', 0, 1, 1850000000000003109, 1850000000000004326 UNION ALL
    SELECT 1850000000000050867, 'https://m.media-amazon.com/images/I/71snTcxaQRL._AC_.jpg', 0, 1, 1850000000000003109, 1850000000000004327 UNION ALL
    SELECT 1850000000000050868, 'https://image-us.samsung.com/SamsungUS/home/computing/monitors/smart-monitors/06072024/ls32dm702unxgo/3_M70D_32inch_Product_03.jpg?$product-details-jpg$', 0, 1, 1850000000000003110, 1850000000000004328 UNION ALL
    SELECT 1850000000000050869, 'https://image-us.samsung.com/SamsungUS/home/computing/monitors/smart-monitors/06072024/ls32dm702unxgo/6_M70D_32inch_Feature_01.jpg?$product-details-jpg$', 0, 1, 1850000000000003110, 1850000000000004329 UNION ALL
    SELECT 1850000000000050870, 'https://cdn.tgdd.vn/Products/Images/5697/322517/Slider/vi-vn-samsung-m7-ls32bm700uexxv-32-inch-4k-slider-1.jpg', 0, 1, 1850000000000003110, 1850000000000004330 UNION ALL
    SELECT 1850000000000050871, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/108/MTA-179368128/xiaomi_monitor-xiaomi-27-g27qi-2k-gaming-qhd-180hz-1ms_full01.jpg', 0, 1, 1850000000000003111, 1850000000000004331 UNION ALL
    SELECT 1850000000000050872, 'https://mivietnam.vn/wp-content/uploads/2025/09/mivietnam-man-hinh-xiaomi-gaming-G27QI-27-inch-00-1.jpg', 0, 1, 1850000000000003111, 1850000000000004332 UNION ALL
    SELECT 1850000000000050873, 'https://www.syntech.co.za/wp-content/uploads/2026/03/ELA6556EU_Xiaomi-G27Qi-27″-2K-QHD-200Hz-Fast-IPS-Gaming-Monitor_01.jpeg', 0, 1, 1850000000000003111, 1850000000000004333 UNION ALL
    SELECT 1850000000000050874, 'https://media.karousell.com/media/photos/products/2023/7/9/lenovo_27_inch_think_vision_p2_1688914362_ba2129a9_progressive.jpg', 0, 1, 1850000000000003112, 1850000000000004334 UNION ALL
    SELECT 1850000000000050875, 'https://catalog.cdn.bixoto.com/assets/fr/S55166965/images/0c485caa0b46/fd282c9e-b-grade-item-bgradeitem-lenovo-thinkvision-p27h-30-p27h30-led-monitor-ledmonitor-63a1gat1eu-oem-63a1gat1eu-ean-0196379715147-4.jpg?class=s700', 0, 1, 1850000000000003112, 1850000000000004335 UNION ALL
    SELECT 1850000000000050876, 'https://static.lenovo.com/mea/campaign/newmonitors/images/p-series/P27h-30/P27h-30-500-6.png', 0, 1, 1850000000000003112, 1850000000000004336 UNION ALL
    SELECT 1850000000000050877, 'https://www.apple.com/newsroom/images/2024/09/introducing-apple-watch-series-10/article/Apple-Watch-Series-10-lineup-240909_big.jpg.large_2x.jpg', 0, 1, 1850000000000003113, 1850000000000004337 UNION ALL
    SELECT 1850000000000050878, 'https://www.apple.com/newsroom/images/2024/09/introducing-apple-watch-series-10/article/Apple-Watch-Series-10-aluminum-jet-black-240909_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003113, 1850000000000004338 UNION ALL
    SELECT 1850000000000050879, 'https://www.apple.com/newsroom/images/2024/09/introducing-apple-watch-series-10/article/Apple-Watch-Series-10-titanium-gold-240909_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003113, 1850000000000004339 UNION ALL
    SELECT 1850000000000050880, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-apple-watch-ultra-2/article/Apple-Watch-Ultra-2-Trail-Loop-orange-beige-230912_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003114, 1850000000000004340 UNION ALL
    SELECT 1850000000000050881, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-apple-watch-ultra-2/article/Apple-Watch-Ultra-2-hero-230912_Full-Bleed-Image.jpg.large_2x.jpg', 0, 1, 1850000000000003114, 1850000000000004341 UNION ALL
    SELECT 1850000000000050882, 'https://www.apple.com/newsroom/images/2023/09/apple-unveils-apple-watch-ultra-2/article/Apple-Watch-Ultra-2-Modular-Ultra-watch-face-230912_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003114, 1850000000000004342 UNION ALL
    SELECT 1850000000000050883, 'https://cdsassets.apple.com/live/SZLF0YNV/images/sp/111853_apple-watch-se-2nd-gen.png', 0, 1, 1850000000000003115, 1850000000000004343 UNION ALL
    SELECT 1850000000000050884, 'https://www.apple.com/newsroom/images/product/watch/standard/Apple-Watch-SE-back-aluminum-stardust-220907_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003115, 1850000000000004344 UNION ALL
    SELECT 1850000000000050885, 'https://www.apple.com/newsroom/images/product/watch/lifestyle/Apple-Watch-SE-aluminum-midnight-220907_inline.jpg.large_2x.jpg', 0, 1, 1850000000000003115, 1850000000000004345 UNION ALL
    SELECT 1850000000000050886, 'https://image-us.samsung.com/us/galaxy-watch7/gallery/SCOMB6Q6-59-SM-L310_002_Front2_Green-1600x1200.jpg?$product-details-jpg$?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003116, 1850000000000004346 UNION ALL
    SELECT 1850000000000050887, 'https://image-us.samsung.com/us/galaxy-watch7/gallery/07022024/SCOMB6Q6-481-Galaxy-Watch7_Product-KV_2P_RGB-800x600.jpg?$product-details-jpg$', 0, 1, 1850000000000003116, 1850000000000004347 UNION ALL
    SELECT 1850000000000050888, 'https://support-cn.samsung.com.cn/campaign/event/psg/2024/preorder/q6b6/images/pc/product-watch7-pc.jpg', 0, 1, 1850000000000003116, 1850000000000004348 UNION ALL
    SELECT 1850000000000050889, 'https://image-us.samsung.com/us/galaxy-watch-ultra/buy-spa/gallery-images/Galaxy-Watch-Ultra_Main-Product-KV_2P-Gallery-800x600.jpg?$product-details-jpg$', 0, 1, 1850000000000003117, 1850000000000004349 UNION ALL
    SELECT 1850000000000050890, 'https://images.samsung.com/uk/galaxy-watch-ultra/feature/galaxy-watch-ultra-catch-the-highlights-battery-endframe-pc.jpg', 0, 1, 1850000000000003117, 1850000000000004350 UNION ALL
    SELECT 1850000000000050891, 'https://images.samsung.com/uk/galaxy-watch-ultra/feature/galaxy-watch-ultra-kv-pc.jpg', 0, 1, 1850000000000003117, 1850000000000004351 UNION ALL
    SELECT 1850000000000050892, 'https://sukoharjonews.com/wp-content/uploads/2024/02/27-xiaomi-watch-s3.jpg', 0, 1, 1850000000000003118, 1850000000000004352 UNION ALL
    SELECT 1850000000000050893, 'https://phandroid.com/wp-content/uploads/2024/02/xiaomi-watch-s3-1600x800.png', 0, 1, 1850000000000003118, 1850000000000004353 UNION ALL
    SELECT 1850000000000050894, 'https://media.karousell.com/media/photos/products/2026/11/29/xiaomi_watch_s3_1795956719_0c1b842b_progressive.jpg', 0, 1, 1850000000000003118, 1850000000000004354 UNION ALL
    SELECT 1850000000000050895, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-watch-2/PC/xiaomi-watch2-loukong.png', 0, 1, 1850000000000003119, 1850000000000004355 UNION ALL
    SELECT 1850000000000050896, 'https://cdn11.dienmaycholon.vn/filewebdmclnew/DMCL21/Picture/Apro/Apro_product_34314/xiaomi-watch-2_main_961.png', 0, 1, 1850000000000003119, 1850000000000004356 UNION ALL
    SELECT 1850000000000050897, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-watch-2/PC/wearOs_pc.png', 0, 1, 1850000000000003119, 1850000000000004357 UNION ALL
    SELECT 1850000000000050898, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/admin-image/wearables/watch-gt5-pro/list/list-46mm-black.png', 0, 1, 1850000000000003120, 1850000000000004358 UNION ALL
    SELECT 1850000000000050899, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/wearables/watch-gt5-pro/images/switch/huawei-watch-gt-5-pro-42mm-classic-edition-front-3-2x.png', 0, 1, 1850000000000003120, 1850000000000004359 UNION ALL
    SELECT 1850000000000050900, 'https://consumer.huawei.com/dam/content/dam/huawei-cbg-site/common/mkt/pdp/wearables/watch-gt5-pro/img-0910/switch/huawei-watch-gt-5-pro-42mm-sports-edition-front-2-2x.jpg', 0, 1, 1850000000000003120, 1850000000000004360
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 11: Ảnh cấp biến thể (SKU) (1850000000000050901..1850000000000050990) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050901, 'https://africagaming.ma/wp-content/uploads/2026/05/webcam-logitech-mx-brio-4k-ultra-hd-960-001559.webp', 0, 1, 1850000000000003121, 1850000000000004361 UNION ALL
    SELECT 1850000000000050902, 'https://logitech.onlinesalestore.pk/cdn/shop/files/mx-brio-3qtr-front-left-close-graphite-gallery.png?v=1721989778', 0, 1, 1850000000000003121, 1850000000000004362 UNION ALL
    SELECT 1850000000000050903, 'https://resource.logitech.com/e_trim/w_544,h_544,ar_1,c_fill,q_auto,f_auto,dpr_1.0/d_transparent.gif/content/dam/logitech/en/products/webcams/mx-brio/buy/migration-assets-for-delorean-2025/gallery/close-up-mx-brio-mount-on-monitor-graphite.png', 0, 1, 1850000000000003121, 1850000000000004363 UNION ALL
    SELECT 1850000000000050904, 'https://s3-ap-southeast-2.amazonaws.com/wc-prod-pim/JPEG_1000x1000/LOBRIO500G_F_logitech_brio_500_webcam_grey.jpg', 0, 1, 1850000000000003122, 1850000000000004364 UNION ALL
    SELECT 1850000000000050905, 'https://content.jdc.co.th/api/media/public/92a8f5751a0632a7b17681e85314ad20/logitech.webp', 0, 1, 1850000000000003122, 1850000000000004365 UNION ALL
    SELECT 1850000000000050906, 'https://s3-ap-southeast-2.amazonaws.com/wc-prod-pim/JPEG_1000x1000/LOBRIO500G_C_logitech_brio_500_webcam_grey.jpg', 0, 1, 1850000000000003122, 1850000000000004366 UNION ALL
    SELECT 1850000000000050907, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/108/MTA-53569278/logitech_logitech_webcam_c922_pro_stream_full01_d6ywzjnv.jpg', 0, 1, 1850000000000003123, 1850000000000004367 UNION ALL
    SELECT 1850000000000050908, 'https://resource.logitech.com/w_900,h_900,c_limit,q_auto,f_auto,dpr_1.0/content/dam/logitech/en/products/webcams/c922/gallery/c922-gallery-2.png?v=1', 0, 1, 1850000000000003123, 1850000000000004368 UNION ALL
    SELECT 1850000000000050909, 'https://5.imimg.com/data5/SELLER/Default/2023/5/307238858/MT/GG/JQ/186011026/logitech-c922-pro-stream-full-1627107174-6790c32a-1000x1000.jpg', 0, 1, 1850000000000003123, 1850000000000004369 UNION ALL
    SELECT 1850000000000050910, 'https://assets2.razerzone.com/images/pnx.assets/4e201a3d1c57d7a7e403fcb587349276/razer-kiyo-pro-ultra-ogimage_1200x630.jpg', 0, 1, 1850000000000003124, 1850000000000004370 UNION ALL
    SELECT 1850000000000050911, 'https://fariareviews.com/wp-content/uploads/2026/05/razer-kiyo-pro-ultra-faria-card-2026-ca17e3f4-f9b9-4fa4-ae33-1bd635bb0240-faria-webp-q82.webp', 0, 1, 1850000000000003124, 1850000000000004371 UNION ALL
    SELECT 1850000000000050912, 'https://www.smartworld.it/images/2023/05/23/razer-kiyo-pro-ultra-foto---4_w1200.jpg', 0, 1, 1850000000000003124, 1850000000000004372 UNION ALL
    SELECT 1850000000000050913, 'https://assets2.razerzone.com/images/og-image/razer-kiyo-x-og-image.png', 0, 1, 1850000000000003125, 1850000000000004373 UNION ALL
    SELECT 1850000000000050914, 'https://techarc.pk/wp-content/uploads/2024/05/Razer-Kiyo-X-Full-HD-Streaming-Webcam-1.webp', 0, 1, 1850000000000003125, 1850000000000004374 UNION ALL
    SELECT 1850000000000050915, 'https://media.karousell.com/media/photos/products/2023/11/17/razer_kiyo_x_usb_full_hd_strea_1700194493_73cd101e_progressive.jpg', 0, 1, 1850000000000003125, 1850000000000004375 UNION ALL
    SELECT 1850000000000050916, 'https://bizweb.dktcdn.net/100/329/122/products/webcam-may-tinh-dell-ultrasharp-4k-wb7022-1.jpg?v=1669023330800', 0, 1, 1850000000000003126, 1850000000000004376 UNION ALL
    SELECT 1850000000000050917, 'https://bizweb.dktcdn.net/thumb/1024x1024/100/329/122/products/webcam-may-tinh-dell-ultrasharp-4k-wb7022-5be3f5f2-1105-4b18-9362-70ff76904ec9.jpg?v=1669023330800', 0, 1, 1850000000000003126, 1850000000000004377 UNION ALL
    SELECT 1850000000000050918, 'https://bizweb.dktcdn.net/100/329/122/files/webcam-may-tinh-dell-ultrasharp-4k-wb7022-5-nd.jpg?v=1669017235439', 0, 1, 1850000000000003126, 1850000000000004378 UNION ALL
    SELECT 1850000000000050919, 'https://pecsipc.hu/files/uploads/2025/02/logitech-yeti-gx-rgb-gaming-microphone-black_1.jpg', 0, 1, 1850000000000003127, 1850000000000004379 UNION ALL
    SELECT 1850000000000050920, 'https://neutrino.ba/wp-content/uploads/2026/08/41117-Logitech-Mikrofon-Yeti-Orb-RGB-White-2.webp', 0, 1, 1850000000000003127, 1850000000000004380 UNION ALL
    SELECT 1850000000000050921, 'https://www.logitech-mexico.com/wp-content/uploads/2024/05/YETI-GX.png', 0, 1, 1850000000000003127, 1850000000000004381 UNION ALL
    SELECT 1850000000000050922, 'https://resource.logitechg.com/d_transparent.gif/content/dam/gaming/en/products/streaming-gear/yeti-premium-usb-microphone/gallery/yeti-microphones-front-view-midnight-blue.png', 0, 1, 1850000000000003128, 1850000000000004382 UNION ALL
    SELECT 1850000000000050923, 'https://logitech.uz/_next/image?url=https%3A%2F%2Fapi.logitech.uz%2Fmedia%2Fproducts%2Ff3daf340-07bf-475f-832d-29f7aa630f0e.webp&w=750&q=75', 0, 1, 1850000000000003128, 1850000000000004383 UNION ALL
    SELECT 1850000000000050924, 'https://images.ctfassets.net/74ch1hskxran/1qLslewaAsMvplvXWPMerx/ec390d746ed4c8df97c7d5d8b9514d41/Logitech_Blue_Yeti_USB_Microphone__2_.jpg', 0, 1, 1850000000000003128, 1850000000000004384 UNION ALL
    SELECT 1850000000000050925, 'https://m.media-amazon.com/images/I/61dQJkzRopL.jpg', 0, 1, 1850000000000003129, 1850000000000004385 UNION ALL
    SELECT 1850000000000050926, 'https://hyperx.pk/wp-content/uploads/2023/02/hyperx_quadcast_s_1_front-800x800.jpg', 0, 1, 1850000000000003129, 1850000000000004386 UNION ALL
    SELECT 1850000000000050927, 'https://mygear.io.vn/media/product/445-thi---t-b----thu---m-hp-hyperx-quadcast-s-rgb.jpg', 0, 1, 1850000000000003129, 1850000000000004387 UNION ALL
    SELECT 1850000000000050928, 'https://ecommerce.datablitz.com.ph/cdn/shop/files/Template_b7881f30-6997-4a4c-b4a9-4460af0b7db8_1024x.jpg?v=1796002503', 0, 1, 1850000000000003130, 1850000000000004388 UNION ALL
    SELECT 1850000000000050929, 'https://ecommerce.datablitz.com.ph/cdn/shop/files/kf-4-hyperx-solocast-2-pro-gaming-usb-condenser-microphone_f9236a4a-c0b7-41a7-8655-644fbd7603a1_1024x.jpg?v=1796002503', 0, 1, 1850000000000003130, 1850000000000004389 UNION ALL
    SELECT 1850000000000050930, 'https://ecommerce.datablitz.com.ph/cdn/shop/files/kf-7-hyperx-solocast-2-pro-gaming-usb-condenser-microphone_18852aa3-d578-465d-975a-a5ea9a4e75a0_1024x.jpg?v=1796002503', 0, 1, 1850000000000003130, 1850000000000004390 UNION ALL
    SELECT 1850000000000050931, 'https://gamer.com.uy/uploads/images/auto/microfono-razer-seiren-v3-chroma-rgb-usb-blanco-3-1e86e2b971.webp', 0, 1, 1850000000000003131, 1850000000000004391 UNION ALL
    SELECT 1850000000000050932, 'https://gamer.com.uy/uploads/images/auto/microfono-razer-seiren-v3-chroma-32-bit-dsp-rgb-usb-2-d08c144a3c.webp', 0, 1, 1850000000000003131, 1850000000000004392 UNION ALL
    SELECT 1850000000000050933, 'https://gamer.com.uy/uploads/images/auto/microfono-razer-seiren-v3-chroma-rgb-usb-blanco-1-f990d55b9b.webp', 0, 1, 1850000000000003131, 1850000000000004393 UNION ALL
    SELECT 1850000000000050934, 'https://xn--p9j1ayd.net/wp-content/uploads/2016/10/SONY-PCV80U-ECM-PCV80U-top-min.jpg', 0, 1, 1850000000000003132, 1850000000000004394 UNION ALL
    SELECT 1850000000000050935, 'https://resvg.frievea.workers.dev/?n=Sony+ECM-PCV80U&t=p&r=3.5,0.3,0.8,0.8,0.7,0.9&l=en', 0, 1, 1850000000000003132, 1850000000000004395 UNION ALL
    SELECT 1850000000000050936, 'https://www.sony.jp/products/picture/ECM-PCV80U.jpg', 0, 1, 1850000000000003132, 1850000000000004396 UNION ALL
    SELECT 1850000000000050937, 'https://img.global.news.samsung.com/vn/wp-content/uploads/2024/01/T7-Shield_main2_F-1000x556.jpg', 0, 1, 1850000000000003133, 1850000000000004397 UNION ALL
    SELECT 1850000000000050938, 'https://dongknows.com/wp-content/uploads/Samsung-T7-Shield-4TB-Box.jpg', 0, 1, 1850000000000003133, 1850000000000004398 UNION ALL
    SELECT 1850000000000050939, 'https://smart1ech.com/wp-content/uploads/2023/10/1x1_1200x1200_highres-samsung-t7-shield-4tb-ssd.jpg', 0, 1, 1850000000000003133, 1850000000000004399 UNION ALL
    SELECT 1850000000000050940, 'https://m.media-amazon.com/images/I/71EESd1deTL._AC_SL1500_.jpg', 0, 1, 1850000000000003134, 1850000000000004400 UNION ALL
    SELECT 1850000000000050941, 'https://www.servethehome.com/wp-content/uploads/2025/05/Samsung-T9-3-800x450.jpg', 0, 1, 1850000000000003134, 1850000000000004401 UNION ALL
    SELECT 1850000000000050942, 'https://techaeris.com/wp-content/uploads/2023/10/Samsung-T9-portable-SSD-whats-in-the-box.jpg', 0, 1, 1850000000000003134, 1850000000000004402 UNION ALL
    SELECT 1850000000000050943, 'https://img.global.news.samsung.com/in/wp-content/uploads/2020/01/PSSD_T7_KV_LR.jpg', 0, 1, 1850000000000003135, 1850000000000004403 UNION ALL
    SELECT 1850000000000050944, 'https://m.media-amazon.com/images/I/91eUq8LtTDL._AC_.jpg', 0, 1, 1850000000000003135, 1850000000000004404 UNION ALL
    SELECT 1850000000000050945, 'https://product.hstatic.net/200000320233/product/upload_6637d7d33111423db6e0538cf5bbacbb_1024x1024.jpg', 0, 1, 1850000000000003135, 1850000000000004405 UNION ALL
    SELECT 1850000000000050946, 'https://basic-tutorials.com/wp-content/uploads/2021/06/SanDisk-Extreme-Portable-SSD-V2-Titelbild.jpg', 0, 1, 1850000000000003136, 1850000000000004406 UNION ALL
    SELECT 1850000000000050947, 'https://cdn.idealo.com/folder/Product/201030/1/201030165/s1_produktbild_gross/sandisk-extreme-portable-ssd-v2.jpg', 0, 1, 1850000000000003136, 1850000000000004407 UNION ALL
    SELECT 1850000000000050948, 'https://cdn.idealo.com/folder/Product/200712/1/200712160/s1_produktbild_gross/sandisk-extreme-portable-ssd-v2-1tb-g25-schwarz.jpg', 0, 1, 1850000000000003136, 1850000000000004408 UNION ALL
    SELECT 1850000000000050949, 'https://phototrend.fr/wp-content/uploads/2021/05/test-phototrend-sandisk-extreme-pro-portable-ssd-v2_10.jpg', 0, 1, 1850000000000003137, 1850000000000004409 UNION ALL
    SELECT 1850000000000050950, 'https://www.hwcooling.net/wp-content/uploads/2021/05/sandisk-extreme-pro-portable-ssd-2020-0.jpg', 0, 1, 1850000000000003137, 1850000000000004410 UNION ALL
    SELECT 1850000000000050951, 'https://cdn.thepcenthusiast.com/wp-content/uploads/2021/03/sandisk-extreme-pro-and-non-pro-portable-ssd-v2-review.jpg', 0, 1, 1850000000000003137, 1850000000000004411 UNION ALL
    SELECT 1850000000000050952, 'https://basic-tutorials.de/wp-content/uploads/2023/08/Kingston-XS1000-Titelbild.jpg', 0, 1, 1850000000000003138, 1850000000000004412 UNION ALL
    SELECT 1850000000000050953, 'https://tpucdn.com/review/kingston-xs1000/images/title.jpg', 0, 1, 1850000000000003138, 1850000000000004413 UNION ALL
    SELECT 1850000000000050954, 'https://product.hstatic.net/200000420363/product/ssd-kingston-xs1000-kingstonvietnam.vn-4_89f51c4406cf4b2abe27b3260d4b4b19_master.jpeg', 0, 1, 1850000000000003138, 1850000000000004414 UNION ALL
    SELECT 1850000000000050955, 'https://nvs.tn-cdn.net/2025/05/ssd-di-dong-kingston-xs2000-4tb-2.jpg', 0, 1, 1850000000000003139, 1850000000000004415 UNION ALL
    SELECT 1850000000000050956, 'https://img.datacomp.sk/kingston-xs2000-1tb-obrazok-3-big_ies14077597.jpg', 0, 1, 1850000000000003139, 1850000000000004416 UNION ALL
    SELECT 1850000000000050957, 'https://lagihitech.vn/wp-content/uploads/2024/04/o-cung-di-dong-ssd-kingston-xs2000-4tb-SXS20004000G-USB-3.2-GEN-2X2-2000MBs-h3.png', 0, 1, 1850000000000003139, 1850000000000004417 UNION ALL
    SELECT 1850000000000050958, 'https://dlcdnwebimgs.asus.com/files/media/e440bee6-d4a6-401f-8f6c-70e062fac3df/V1/img/kv-main.png', 0, 1, 1850000000000003140, 1850000000000004418 UNION ALL
    SELECT 1850000000000050959, 'https://press.asus.com/assets/w_1200,h_630/99ead9ef-d382-4d59-a298-0fcaaf6aa121/20230608104842222_s.jpg', 0, 1, 1850000000000003140, 1850000000000004419 UNION ALL
    SELECT 1850000000000050960, 'https://dlcdnwebimgs.asus.com/files/media/e440bee6-d4a6-401f-8f6c-70e062fac3df/V1/img/compatibility-main.jpg', 0, 1, 1850000000000003140, 1850000000000004420 UNION ALL
    SELECT 1850000000000050961, 'https://vasilperu.com/wp-content/uploads/2026/11/Sandisk-MicroSDXC-1TB.jpg', 0, 1, 1850000000000003141, 1850000000000004421 UNION ALL
    SELECT 1850000000000050962, 'https://www.imediastores.com/wp-content/uploads/2022/11/SanDisk-Extreme-PRO-256GB-microSDXC-UHS-I-Card-With-Adapter-17090MBs-56.jpg', 0, 1, 1850000000000003141, 1850000000000004422 UNION ALL
    SELECT 1850000000000050963, 'https://inspire.com.cy/wp-content/uploads/2022/08/sandisk-microsdxc-extreme-pro-v30-a2-u3-4k-200mb-or-s-128gb-sdsqxcd-128g-2.jpg', 0, 1, 1850000000000003141, 1850000000000004423 UNION ALL
    SELECT 1850000000000050964, 'https://cdn.idealo.com/folder/Product/202042/5/202042539/s1_produktbild_gross/sandisk-extreme-pro-uhs-i-v30-200-mb-s-sdxc-256gb.jpg', 0, 1, 1850000000000003142, 1850000000000004424 UNION ALL
    SELECT 1850000000000050965, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/t/h/the-nho-sdxc-sandisk-128gb-extreme-pro-uhs-ii-v90-fifa-world-cup-2026_3_.png', 0, 1, 1850000000000003142, 1850000000000004425 UNION ALL
    SELECT 1850000000000050966, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/t/h/the-nho-sdxc-sandisk-128gb-extreme-pro-uhs-ii-v90-fifa-world-cup-2026_5_.png', 0, 1, 1850000000000003142, 1850000000000004426 UNION ALL
    SELECT 1850000000000050967, 'https://m.media-amazon.com/images/I/61UjpumuDYL.jpg', 0, 1, 1850000000000003143, 1850000000000004427 UNION ALL
    SELECT 1850000000000050968, 'https://bizweb.dktcdn.net/100/329/122/products/the-nho-microsdxc-samsung-pro-plus-u3-a2-256gb-160mb-s-mb-md256ka-04.jpg?v=1735232639340', 0, 1, 1850000000000003143, 1850000000000004428 UNION ALL
    SELECT 1850000000000050969, 'https://bizweb.dktcdn.net/thumb/1024x1024/100/011/713/products/ntc-289b4b7e-766e-4e8e-a040-05378a05a64e.jpg?v=1662633561823', 0, 1, 1850000000000003143, 1850000000000004429 UNION ALL
    SELECT 1850000000000050970, 'https://cdn2.cellphones.com.vn/x/media/catalog/product/t/h/the-nho-sd-samsung-pro-ultimate-full-size-sdxc-64gb_3_.png', 0, 1, 1850000000000003144, 1850000000000004430 UNION ALL
    SELECT 1850000000000050971, 'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:0/q:100/plain/https://cellphones.com.vn/media/wysiwyg/phu-kien/the-nho/512GB/Samsung/the-nho-sd-samsung-pro-ultimate-full-size-sdxc-512gb-1.jpg', 0, 1, 1850000000000003144, 1850000000000004431 UNION ALL
    SELECT 1850000000000050972, 'https://cdn2.cellphones.com.vn/insecure/rs:fill:0:0/q:100/plain/https://cellphones.com.vn/media/wysiwyg/phu-kien/the-nho/64GB/Samsung/the-nho-sd-samsung-pro-ultimate-full-size-sdxc-64gb-2.png', 0, 1, 1850000000000003144, 1850000000000004432 UNION ALL
    SELECT 1850000000000050973, 'https://m.media-amazon.com/images/I/71meAGmOcYL._AC_.jpg', 0, 1, 1850000000000003145, 1850000000000004433 UNION ALL
    SELECT 1850000000000050974, 'https://m.media-amazon.com/images/I/81p6yWkG7WL._AC_.jpg', 0, 1, 1850000000000003145, 1850000000000004434 UNION ALL
    SELECT 1850000000000050975, 'https://m.media-amazon.com/images/S/aplus-media-library-service-media/c34e39ce-b52b-42bc-aa1a-174394cb61d2.__CR0,0,970,600_PT0_SX970_V1___.jpg', 0, 1, 1850000000000003145, 1850000000000004435 UNION ALL
    SELECT 1850000000000050976, 'https://s3-ap-southeast-1.amazonaws.com/media.cameralk.com/7300/Sony-64GB-SF-G-Tough-Series-UHS-II-SDXC-Memory-Card5.jpg', 0, 1, 1850000000000003146, 1850000000000004436 UNION ALL
    SELECT 1850000000000050977, 'https://images.price.tools/images/sony-128gb-sf-g-tough-series-l-vqSRLXAP1.jpg', 0, 1, 1850000000000003146, 1850000000000004437 UNION ALL
    SELECT 1850000000000050978, 'https://cdn.vjshop.vn/phu-kien-nhiep-anh/the-nho/the-sd/the-nho-sony-sdxc-128gb-sf-g-series-tough-uhs-ii/sony-sdxc-128gb-sf-g-series-tough-uhs-ii-3.jpg', 0, 1, 1850000000000003146, 1850000000000004438 UNION ALL
    SELECT 1850000000000050979, 'https://www.nexus.com.bd/images/detailed/35/TP-Link_Archer_BE550_BE9300_Tri-Band_WiFi_7_Router.jpg', 0, 1, 1850000000000003147, 1850000000000004439 UNION ALL
    SELECT 1850000000000050980, 'https://static.tp-link.com/upload/image-line/Archer_BE550_US_2.0_09_normal_20241202064315e.jpg', 0, 1, 1850000000000003147, 1850000000000004440 UNION ALL
    SELECT 1850000000000050981, 'https://static.tp-link.com/upload/image-line/02_large_20230719055450r.jpg', 0, 1, 1850000000000003147, 1850000000000004441 UNION ALL
    SELECT 1850000000000050982, 'https://static.tp-link.com/Archer_AX73(US)1.0_B_RGB_normal_1598425230023y.jpg', 0, 1, 1850000000000003148, 1850000000000004442 UNION ALL
    SELECT 1850000000000050983, 'https://static.tp-link.com/product_02_large_1605581295125i.jpg', 0, 1, 1850000000000003148, 1850000000000004443 UNION ALL
    SELECT 1850000000000050984, 'https://images.khmer24.co/24-03-23/76763-tp-link-archer-ax73-ax5400-dual-band-gigabit-wi-fi-6-router-1711163101-62597563-m.jpg', 0, 1, 1850000000000003148, 1850000000000004444 UNION ALL
    SELECT 1850000000000050985, 'https://static.tp-link.com/upload/image-line/Overview_Archer_AX55_06_large_20210816012711l.jpg', 0, 1, 1850000000000003149, 1850000000000004445 UNION ALL
    SELECT 1850000000000050986, 'https://static.tp-link.com/Archer-AX50_08_large_1616740714607o.jpg', 0, 1, 1850000000000003149, 1850000000000004446 UNION ALL
    SELECT 1850000000000050987, 'https://static.tp-link.com/upload/image-line/Overview_Archer_AX55_04_normal_20210816012639r.jpg', 0, 1, 1850000000000003149, 1850000000000004447 UNION ALL
    SELECT 1850000000000050988, 'https://dlcdnwebimgs.asus.com/files/media/4fba8a09-2cfa-430f-a4ba-3078b8322fd9/V2/img/pc/2-router.png', 0, 1, 1850000000000003150, 1850000000000004448 UNION ALL
    SELECT 1850000000000050989, 'https://uk.store.asus.com/media/catalog/product/r/t/rt-ax86u_pro.jpg?width=265&height=265&store=en_UK&image-type=image', 0, 1, 1850000000000003150, 1850000000000004449 UNION ALL
    SELECT 1850000000000050990, 'https://dlcdnwebimgs.asus.com/files/media/4fba8a09-2cfa-430f-a4ba-3078b8322fd9/V2/img/pc/BG-1.jpg', 0, 1, 1850000000000003150, 1850000000000004450
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

-- Đợt 12: Ảnh cấp biến thể (SKU) (1850000000000050991..1850000000000051080) (90 dòng)
INSERT INTO product_images (id, image_url, display_order, is_primary, product_id, product_variant_id)
WITH planned (id, image_url, display_order, is_primary, product_id, product_variant_id) AS (
    SELECT 1850000000000050991, 'https://press.asus.com/assets/w_1920,h_1080/0e730a58-3f92-4f40-b319-efdb20555765/BE88U_TwoSide_0001.png', 0, 1, 1850000000000003151, 1850000000000004451 UNION ALL
    SELECT 1850000000000050992, 'https://dlcdnwebimgs.asus.com/files/media/ab3defc4-6c6d-424c-b939-ee832ba6aa8e/v1/img/performance/rt-be88u.png', 0, 1, 1850000000000003151, 1850000000000004452 UNION ALL
    SELECT 1850000000000050993, 'https://dlcdnwebimgs.asus.com/files/media/ab3defc4-6c6d-424c-b939-ee832ba6aa8e/v1/img/wifi7/rt-be88u.png', 0, 1, 1850000000000003151, 1850000000000004453 UNION ALL
    SELECT 1850000000000050994, 'https://owp.klarna.com/product/640x640/3136243728/Netgear-Nighthawk-RS300-BE9300.jpg', 0, 1, 1850000000000003152, 1850000000000004454 UNION ALL
    SELECT 1850000000000050995, 'https://dongknows.com/wp-content/uploads/The-Netgear-Nighthawk-RS300-comes-in-a-small-packaging.jpg', 0, 1, 1850000000000003152, 1850000000000004455 UNION ALL
    SELECT 1850000000000050996, 'https://www.netgear.com/hub/wp-content/uploads/2025/02/rs300-router-featured-new.jpg', 0, 1, 1850000000000003152, 1850000000000004456 UNION ALL
    SELECT 1850000000000050997, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-158220832/netgear_nighthawk_rax50_ax5400_6-stream_dual-band_wifi_6_router_full01_fx981sia.jpg', 0, 1, 1850000000000003153, 1850000000000004457 UNION ALL
    SELECT 1850000000000050998, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/MTA-158220832/netgear_nighthawk_rax50_ax5400_6-stream_dual-band_wifi_6_router_full03_sr2u0fg3.jpg', 0, 1, 1850000000000003153, 1850000000000004458 UNION ALL
    SELECT 1850000000000050999, 'https://www.computervillage.com.bd/image/cache/catalog/uploads/products/photos/item_Netgear-Nighthawk-RAX50-AX5400-Wi-Fi-6-Router-BD-price-__1651904804-550x550.jpeg', 0, 1, 1850000000000003153, 1850000000000004459 UNION ALL
    SELECT 1850000000000051000, 'https://media-cdn.bnn.in.th/402866/xiaomi-router-ax3000t-white-1.jpg', 0, 1, 1850000000000003154, 1850000000000004460 UNION ALL
    SELECT 1850000000000051001, 'https://www.vopmart.com/media/wysiwyg/Xiaomi/xiaomi-router-ax3000t-reviews-03.jpg', 0, 1, 1850000000000003154, 1850000000000004461 UNION ALL
    SELECT 1850000000000051002, 'https://www.vopmart.com/media/wysiwyg/Xiaomi/xiaomi-router-ax3000t-reviews-01.jpg', 0, 1, 1850000000000003154, 1850000000000004462 UNION ALL
    SELECT 1850000000000051003, 'https://rxtx.com.au/wp-content/uploads/2024/04/Tp-Link-Deco-XE75-Pro.png', 0, 1, 1850000000000003155, 1850000000000004463 UNION ALL
    SELECT 1850000000000051004, 'https://www.discomp.cz/tp-link-deco-xe75-pro-3-pack-mesh-wi-fi-6e-system-3-pack-big_ies4374488.jpg', 0, 1, 1850000000000003155, 1850000000000004464 UNION ALL
    SELECT 1850000000000051005, 'https://cdn.techpulse.be/2026/11/TP-Link-Deco-XE75-Pro-1280x720.png.webp', 0, 1, 1850000000000003155, 1850000000000004465 UNION ALL
    SELECT 1850000000000051006, 'https://static.tp-link.com/upload/image-line/Deco_X50(1-pack)_Overview_08_normal_20211225113628e.jpg', 0, 1, 1850000000000003156, 1850000000000004466 UNION ALL
    SELECT 1850000000000051007, 'https://www.4gltemall.com/media/catalog/product/cache/1/image/650x650/9df78eab33525d08d6e5fb8d27136e95/t/p/tp-link_deco_x50-5g_7_.jpg', 0, 1, 1850000000000003156, 1850000000000004467 UNION ALL
    SELECT 1850000000000051008, 'https://itn.com.pk/wp-content/uploads/2026/11/tp-link-deco-x50-3-pack-mesh-wifi-6.jpg', 0, 1, 1850000000000003156, 1850000000000004468 UNION ALL
    SELECT 1850000000000051009, 'https://static.tp-link.com/upload/image-line/02_large_20230417090208v.jpg', 0, 1, 1850000000000003157, 1850000000000004469 UNION ALL
    SELECT 1850000000000051010, 'https://static.tp-link.com/upload/image-line/06_normal_20240524080154p.jpg', 0, 1, 1850000000000003157, 1850000000000004470 UNION ALL
    SELECT 1850000000000051011, 'https://static.tp-link.com/upload/image-line/01_3-pack_normal_20230530030622y.jpg', 0, 1, 1850000000000003157, 1850000000000004471 UNION ALL
    SELECT 1850000000000051012, 'https://pisces.bbystatic.com/image2/BestBuy_US/images/products/6530/6530182ld.jpg', 0, 1, 1850000000000003158, 1850000000000004472 UNION ALL
    SELECT 1850000000000051013, 'https://m.media-amazon.com/images/I/81ahYdW373L.jpg', 0, 1, 1850000000000003158, 1850000000000004473 UNION ALL
    SELECT 1850000000000051014, 'https://m.media-amazon.com/images/I/81pxIFA7UUL._AC_SL1500_.jpg', 0, 1, 1850000000000003158, 1850000000000004474 UNION ALL
    SELECT 1850000000000051015, 'https://assets.msy.com.au/newsite/images/202406/source_img/Routers-Netgear-Orbi-RBK763S-WiFi-6-Mesh-System-3-Pack-RBK763S-100APS-3.jpg', 0, 1, 1850000000000003159, 1850000000000004475 UNION ALL
    SELECT 1850000000000051016, 'https://www.alternate.nl/p/600x600/3/1/Netgear_ORBI_RBK763s_Tri_band_Mesh_WiFi_6_Systeem_mesh_router@@1868813_2.jpg', 0, 1, 1850000000000003159, 1850000000000004476 UNION ALL
    SELECT 1850000000000051017, 'https://www.bolha.com/image-xlsize/dostopne-tocke/netgear-orbi-wifi-6-mesh-wlan-system-rbk763s-3-kosi-slika-54780896.jpg', 0, 1, 1850000000000003159, 1850000000000004477 UNION ALL
    SELECT 1850000000000051018, 'https://gds.jo/image/cache/catalog/HUAWEI/Mesh-Sys/Mesh3-WS8100/HUAWEI-WiFi-Mesh-3-AX3000-WS8100---1-1200x630.jpg', 0, 1, 1850000000000003160, 1850000000000004478 UNION ALL
    SELECT 1850000000000051019, 'https://img.ricardostatic.ch/images/44d478c2-e4ca-4454-9b64-0722455a123f/t_1000x750/huawei-wifi-mesh-3-ax3000-3er-pack', 0, 1, 1850000000000003160, 1850000000000004479 UNION ALL
    SELECT 1850000000000051020, 'https://consumer.huawei.com/content/dam/huawei-cbg-site/common/mkt/pdp/routers/wifi-mesh3/imgs/homesec/huawei-wifi-mesh-3-design-2.jpg', 0, 1, 1850000000000003160, 1850000000000004480 UNION ALL
    SELECT 1850000000000051021, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/MWVV3?wid=1144&hei=1144&fmt=jpeg&qlt=90&.v=Z0NhK081OTZRcVdjS2kxLys5ZGpDUWtuVHYzMERCZURia3c5SzJFOTlPaUxZRW05UENvR2I1ditwQTlTUkJwZHVBYVpQODZ2VDA1a1lBSm83UHYrTWc', 0, 1, 1850000000000003161, 1850000000000004481 UNION ALL
    SELECT 1850000000000051022, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/MU862?wid=1144&hei=1144&fmt=jpeg&qlt=90&.v=TW5CMlpNTHdsSEdLRHozc0had29Rd2tuVHYzMERCZURia3c5SzJFOTlPaEN5ZXN1c0pWaks4V0dwcWhpZzM2TTRNekFVbGdyOTZBK3ZzeTdPQTVQN1E', 0, 1, 1850000000000003161, 1850000000000004482 UNION ALL
    SELECT 1850000000000051023, 'https://d4n0y8dshd77z.cloudfront.net/listings/81716560/lg/img-1795854577-68016a8347f0.jpg', 0, 1, 1850000000000003161, 1850000000000004483 UNION ALL
    SELECT 1850000000000051024, 'https://store.storeimages.cdn-apple.com/1/as-images.apple.com/is/MW2H3?wid=1144&hei=1144&fmt=jpeg&qlt=90&.v=ajZlVmVsa3hRaEdXSkhCdmpsZEY1d2tuVHYzMERCZURia3c5SzJFOTlPaDBpYTU5MTRmTXNvZjlHZDhhSEpTMy80TnNnWi9hNmZjN2pQdWp3NWxCRVE', 0, 1, 1850000000000003162, 1850000000000004484 UNION ALL
    SELECT 1850000000000051025, 'https://cdsassets.apple.com/live/7WUAS350/images/macbook-pro/35w-dual-usb-c-port-power-adapter.png', 0, 1, 1850000000000003162, 1850000000000004485 UNION ALL
    SELECT 1850000000000051026, 'https://store.storeimages.cdn-apple.com/4982/as-images.apple.com/is/MNWP3?wid=2616&hei=2100&fmt=jpeg&qlt=95&.v=1696021359982', 0, 1, 1850000000000003162, 1850000000000004486 UNION ALL
    SELECT 1850000000000051027, 'https://images.samsung.com/is/image/samsung/p6pim/us/ep-t4511xbegus/gallery/us-45w-power-adapter-ep-t4511-ep-t4511xbegus-549253730?$product-details-jpg$', 0, 1, 1850000000000003163, 1850000000000004487 UNION ALL
    SELECT 1850000000000051028, 'https://images.samsung.com/is/image/samsung/p6pim/us/ep-t4511nbegus/gallery/us-45w-power-adapter-ep-t4511-571307-ep-t4511nbegus-550095684?$product-details-thumbnail-jpg$', 0, 1, 1850000000000003163, 1850000000000004488 UNION ALL
    SELECT 1850000000000051029, 'https://i.ebayimg.com/images/g/3H8AAOSwJ55jNWxZ/s-l1600.jpg', 0, 1, 1850000000000003163, 1850000000000004489 UNION ALL
    SELECT 1850000000000051030, 'https://images.samsung.com/is/image/samsung/p6pim/ca/ep-t6530nbegca/gallery/ca-65w-power-adapter-trio-ep-t6530-ep-t6530nbegca-thumb-531309309', 0, 1, 1850000000000003164, 1850000000000004490 UNION ALL
    SELECT 1850000000000051031, 'https://images.samsung.com/is/image/samsung/p6pim/au/feature/163888638/au-feature-65w-power-adapter-trio-ep-t6530-531062474?$FB_TYPE_A_JPG$', 0, 1, 1850000000000003164, 1850000000000004491 UNION ALL
    SELECT 1850000000000051032, 'https://media.hifi.lu/sys-master/products/9182701879326/2160x2160.61006034_03.webp', 0, 1, 1850000000000003164, 1850000000000004492 UNION ALL
    SELECT 1850000000000051033, 'https://www.xiaomistore.pk/xiaomi_images/product/images/202401/overview_img/65978a5873b00_1704430168.webp', 0, 1, 1850000000000003165, 1850000000000004493 UNION ALL
    SELECT 1850000000000051034, 'https://www.xiaomistore.pk/xiaomi_images/product/images/202401/overview_img/65978a5facdca_1704430175.webp', 0, 1, 1850000000000003165, 1850000000000004494 UNION ALL
    SELECT 1850000000000051035, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-67w-gan-charger-2c1a-us/PC/backgroundFirstMap.png', 0, 1, 1850000000000003165, 1850000000000004495 UNION ALL
    SELECT 1850000000000051036, 'https://media.karousell.com/media/photos/products/2026/1/14/xiaomi_120w_hypercharge_combo__1768380367_b538c26c_progressive.jpg', 0, 1, 1850000000000003166, 1850000000000004496 UNION ALL
    SELECT 1850000000000051037, 'https://www.powerplanetonline.com/cdnassets/products/85659/xiaomi-120w-hypercharge-combo-usb-tipo-a-blanco-4_ad_l.jpg', 0, 1, 1850000000000003166, 1850000000000004497 UNION ALL
    SELECT 1850000000000051038, 'https://smartmobile.bg/image/cache/catalog/Xiaomi/xiaomi-120w-hypercharge-combo-type-a-type-c-cable-1-1080x1440.jpg', 0, 1, 1850000000000003166, 1850000000000004498 UNION ALL
    SELECT 1850000000000051039, 'https://dlcdnwebimgs.asus.com/files/media/d718ba2a-1277-4d19-babe-597a8e7bd5fe/v1/images/medium/1x/pic_140w_charger_move.jpg', 0, 1, 1850000000000003167, 1850000000000004499 UNION ALL
    SELECT 1850000000000051040, 'https://id.store.asus.com/media/catalog/product/r/o/rog_140w_charger_01.jpg?width=800&height=800&store=id_ID&image-type=image', 0, 1, 1850000000000003167, 1850000000000004500 UNION ALL
    SELECT 1850000000000051041, 'https://store.asus.com/jp/media/catalog/product/_/f/_fkuscylnzft9zefl.png?quality=100&bg-color=255', 0, 1, 1850000000000003167, 1850000000000004501 UNION ALL
    SELECT 1850000000000051042, 'https://www.notebookcheck.net/fileadmin/Notebooks/News/_nc4/Lenovo-ThinkPlus-65W-GaN.jpg', 0, 1, 1850000000000003168, 1850000000000004502 UNION ALL
    SELECT 1850000000000051043, 'https://trainghiemso.vn/wp-content/uploads/2024/05/lenovo-thunkplus-65w-featured.webp', 0, 1, 1850000000000003168, 1850000000000004503 UNION ALL
    SELECT 1850000000000051044, 'https://down-ph.img.susercontent.com/file/ph-11134207-81ztn-mff899wzrmz3f1', 0, 1, 1850000000000003168, 1850000000000004504 UNION ALL
    SELECT 1850000000000051045, 'https://m.media-amazon.com/images/I/61Qj4i7NQaL._SL1500_.jpg', 0, 1, 1850000000000003169, 1850000000000004505 UNION ALL
    SELECT 1850000000000051046, 'https://m.media-amazon.com/images/I/71rK+D+tQ8L._SL1500_.jpg', 0, 1, 1850000000000003169, 1850000000000004506 UNION ALL
    SELECT 1850000000000051047, 'https://m.media-amazon.com/images/I/81GPe5+0OuL._SL1500_.jpg', 0, 1, 1850000000000003169, 1850000000000004507 UNION ALL
    SELECT 1850000000000051048, 'https://m.media-amazon.com/images/I/81H4ObqkeAL._AC_SL1500_.jpg', 0, 1, 1850000000000003170, 1850000000000004508 UNION ALL
    SELECT 1850000000000051049, 'https://cdn11.bigcommerce.com/s-d9i7h6tt0z/images/stencil/1280x1280/products/931/9648/01__16802.1705247245.1280.1280__06349.1733748268.jpg?c=1', 0, 1, 1850000000000003170, 1850000000000004509 UNION ALL
    SELECT 1850000000000051050, 'https://i.ebayimg.com/images/g/tYgAAOSwJjJlNKQ7/s-l1600.jpg', 0, 1, 1850000000000003170, 1850000000000004510 UNION ALL
    SELECT 1850000000000051051, 'https://image.made-in-china.com/2f0j00nkHovfEaHDcS/100W-5A-Super-Fast-Charger-USB-C-Cable-Phone-Accessories-Type-C-Cable-Usbc-to-Typec-Cable-Super-Charger-C-Cable-USB-Type-C-Cable-for-Samsung-Xiaomi-Huawei.jpg', 0, 1, 1850000000000003171, 1850000000000004511 UNION ALL
    SELECT 1850000000000051052, 'https://m.media-amazon.com/images/I/716E0kUK47L.jpg', 0, 1, 1850000000000003171, 1850000000000004512 UNION ALL
    SELECT 1850000000000051053, 'https://m.media-amazon.com/images/I/61-wVgQ5s3L._SL1500_.jpg', 0, 1, 1850000000000003171, 1850000000000004513 UNION ALL
    SELECT 1850000000000051054, 'https://m.media-amazon.com/images/I/71elPZM6OdL.jpg', 0, 1, 1850000000000003172, 1850000000000004514 UNION ALL
    SELECT 1850000000000051055, 'https://m.media-amazon.com/images/I/711JW1WrSML._AC_.jpg', 0, 1, 1850000000000003172, 1850000000000004515 UNION ALL
    SELECT 1850000000000051056, 'https://m.media-amazon.com/images/I/51QZbJ68DjL.jpg', 0, 1, 1850000000000003172, 1850000000000004516 UNION ALL
    SELECT 1850000000000051057, 'https://blackbud.com.bd/wp-content/uploads/2024/01/xiaomi-6a-usb-a-to-usb-c-cable.jpg', 0, 1, 1850000000000003173, 1850000000000004517 UNION ALL
    SELECT 1850000000000051058, 'https://gadgetnmusic.com/wp-content/uploads/2023/11/Xiaomi-6A-Type-A-to-Type-C-Cable-2.png', 0, 1, 1850000000000003173, 1850000000000004518 UNION ALL
    SELECT 1850000000000051059, 'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/101/MTA-184362158/xiaomi_xiaomi_6a_type_a_to_type_c_cable_-__6a_braided_usb-c_to_usb_-_c_cable_-_1m-_-___6a_braided_usb-c_to_usb_-_c_cable_-_2m-_full03_npi75g3s.webp', 0, 1, 1850000000000003173, 1850000000000004519 UNION ALL
    SELECT 1850000000000051060, 'https://content.jdc.co.th/api/media/public/c8f092655b7f706fcb8d52d4b489592e/logitech-strong-usb-25m-939-001802.webp?v=640', 0, 1, 1850000000000003174, 1850000000000004520 UNION ALL
    SELECT 1850000000000051061, 'https://content.jdc.co.th/api/media/public/a5c9da496a36bbbe0c97eaa438006e31/logitech-strong-usb-25m-939-001802.webp?v=1280', 0, 1, 1850000000000003174, 1850000000000004521 UNION ALL
    SELECT 1850000000000051062, 'https://geon.com.my/wp-content/uploads/2020/12/LOGITECH-48.png', 0, 1, 1850000000000003174, 1850000000000004522 UNION ALL
    SELECT 1850000000000051063, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-power-bank-10000mah-22w-lite/pc/245f88d1d18ce6220ed35f8e4a78ddb3.png', 0, 1, 1850000000000003175, 1850000000000004523 UNION ALL
    SELECT 1850000000000051064, 'https://www.xiaomistore.tn/wp-content/uploads/2023/08/Xiaomi-22.5W-Power-Bank-10000mAh.png', 0, 1, 1850000000000003175, 1850000000000004524 UNION ALL
    SELECT 1850000000000051065, 'https://www.syntech.co.za/wp-content/uploads/2024/11/Xiaomi_BHR9350GL_wr_01a.jpg', 0, 1, 1850000000000003175, 1850000000000004525 UNION ALL
    SELECT 1850000000000051066, 'https://phonefinity.net/wp-content/uploads/Xiaomi-33W-Power-Bank-20000mAh-Integrated-Cable.jpg', 0, 1, 1850000000000003176, 1850000000000004526 UNION ALL
    SELECT 1850000000000051067, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-33w-power-bank-20000mah-integrated-cable/pc/493a576c548900636785c5bf3f7def5f.jpg', 0, 1, 1850000000000003176, 1850000000000004527 UNION ALL
    SELECT 1850000000000051068, 'https://i02.appmifile.com/mi-com-product/fly-birds/xiaomi-33w-power-bank-20000mah-integrated-cable/pc/75a05682a10d331fd1f08f1de19c0747.jpg', 0, 1, 1850000000000003176, 1850000000000004528 UNION ALL
    SELECT 1850000000000051069, 'https://gagadget.com/media/uploads/csmmain-highlights-of-xiaomi-25000-212w-power-banka3c358fa31.jpg', 0, 1, 1850000000000003177, 1850000000000004529 UNION ALL
    SELECT 1850000000000051070, 'https://static.salidzini.lv/img/27/b4/360/95802273981/xiaomi_212_w_hypercharge_powerbank_25.webp', 0, 1, 1850000000000003177, 1850000000000004530 UNION ALL
    SELECT 1850000000000051071, 'https://www.xiaomistore.pk/xiaomi_images/product_custom_files/themes/xiaomi/images/xiaomi-212w-hypercharge-power-bank-25000/xiaomi-212w-hypercharge-power-bank-25000-12.webp', 0, 1, 1850000000000003177, 1850000000000004531 UNION ALL
    SELECT 1850000000000051072, 'https://down-id.img.susercontent.com/file/24dd790ae0bcd6a8939236202c7f137c', 0, 1, 1850000000000003178, 1850000000000004532 UNION ALL
    SELECT 1850000000000051073, 'https://images.frandroid.com/wp-content/uploads/2023/11/samsung-10000mah-usbc25w-black-friday.jpg', 0, 1, 1850000000000003178, 1850000000000004533 UNION ALL
    SELECT 1850000000000051074, 'https://www.mobigear.co.ke/wp-content/uploads/2020/08/unnamed.jpg', 0, 1, 1850000000000003178, 1850000000000004534 UNION ALL
    SELECT 1850000000000051075, 'https://m.media-amazon.com/images/S/aplus-media-library-service-media/6eed1fc5-0371-4f59-b0df-22af3fcaa564.__CR0,0,1464,600_PT0_SX1464_V1___.jpg', 0, 1, 1850000000000003179, 1850000000000004535 UNION ALL
    SELECT 1850000000000051076, 'https://m.media-amazon.com/images/I/610SrBqOqLL._AC_SL1500_.jpg', 0, 1, 1850000000000003179, 1850000000000004536 UNION ALL
    SELECT 1850000000000051077, 'https://m.media-amazon.com/images/S/aplus-media-library-service-media/3a66ac82-2d0c-42e1-a6a2-bc2a3f449bf1.__CR0,0,1464,600_PT0_SX1464_V1___.jpg', 0, 1, 1850000000000003179, 1850000000000004537 UNION ALL
    SELECT 1850000000000051078, 'https://down-tw.img.susercontent.com/file/tw-11134207-7r98x-lynwbo9xmsym1d', 0, 1, 1850000000000003180, 1850000000000004538 UNION ALL
    SELECT 1850000000000051079, 'https://down-my.img.susercontent.com/file/9f3d11b299ca1fb9f95fa14d1fb9da86', 0, 1, 1850000000000003180, 1850000000000004539 UNION ALL
    SELECT 1850000000000051080, 'https://www.liva.tw/wp-content/uploads/2019/11/zenpower-duo-金-粉.jpg', 0, 1, 1850000000000003180, 1850000000000004540
)
SELECT p.id, p.image_url, p.display_order, p.is_primary, p.product_id, p.product_variant_id
FROM planned AS p
ON DUPLICATE KEY UPDATE
    image_url = VALUES(image_url),
    display_order = VALUES(display_order),
    is_primary = VALUES(is_primary);

COMMIT;

-- Kiểm tra phân bổ theo cấp ảnh và số URL duy nhất (kỳ vọng: 540 PRODUCT_LEVEL với 540 distinct URL, 540 VARIANT_LEVEL).
SELECT CASE WHEN product_variant_id IS NULL THEN 'PRODUCT_LEVEL' ELSE 'VARIANT_LEVEL' END AS image_level,
       COUNT(*) AS image_count,
       COUNT(DISTINCT image_url) AS distinct_urls
FROM product_images
WHERE id BETWEEN 1850000000000050001 AND 1850000000000051080
GROUP BY image_level
ORDER BY image_level;

-- Kiểm tra mỗi sản phẩm có đúng 3 ảnh cấp sản phẩm, đúng 1 ảnh chính và không trùng ảnh nội bộ (kỳ vọng 0 dòng).
SELECT p.id, p.name, COUNT(pi.id) AS prod_img_count, COUNT(DISTINCT pi.image_url) AS distinct_img_count, SUM(COALESCE(pi.is_primary, 0)) AS primary_count
FROM products AS p
LEFT JOIN product_images AS pi ON pi.product_id = p.id AND pi.product_variant_id IS NULL
WHERE p.id BETWEEN 1850000000000003001 AND 1850000000000003180
GROUP BY p.id, p.name
HAVING COUNT(pi.id) <> 3 OR COUNT(DISTINCT pi.image_url) <> 3 OR SUM(COALESCE(pi.is_primary, 0)) <> 1;

-- Kiểm tra ảnh cấp biến thể phải khớp product_id với product_variants (kỳ vọng 0 dòng).
SELECT pi.id, pi.product_id AS img_product_id, pv.product_id AS var_product_id
FROM product_images AS pi
JOIN product_variants AS pv ON pv.id = pi.product_variant_id
WHERE pi.id BETWEEN 1850000000000050001 AND 1850000000000051080
  AND pi.product_id <> pv.product_id;

-- Kiểm tra URL ảnh hợp lệ và độ dài <= 255 (kỳ vọng 0 dòng).
SELECT id, image_url
FROM product_images
WHERE id BETWEEN 1850000000000050001 AND 1850000000000051080
  AND (
    image_url NOT LIKE 'https://%'
    OR CHAR_LENGTH(image_url) > 255
  );
