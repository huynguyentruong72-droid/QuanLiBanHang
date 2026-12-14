-- =========================================
-- MIGRATION v3 — thêm danh mục "Máy tính bảng", "Tai nghe" + nhiều sản phẩm mới
-- (iPhone, Samsung, OPPO, Nokia, tablet, tai nghe). Không xoá dữ liệu cũ.
-- Chạy: mysql -u root -p quanlybanhang < migration_v3.sql
-- Hoặc mở file này trong MySQL Workbench, Ctrl+Shift+Enter.
-- =========================================
USE quanlybanhang;

-- Thêm 2 danh mục mới nếu chưa có (tránh lỗi trùng nếu chạy lại nhiều lần)
INSERT INTO categories (category_name)
SELECT 'Máy tính bảng' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Máy tính bảng');
INSERT INTO categories (category_name)
SELECT 'Tai nghe' WHERE NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'Tai nghe');

-- Thêm sản phẩm mới, tra category_id theo TÊN danh mục (an toàn, không phụ thuộc thứ tự ID)
INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_url, old_price, is_hot)
SELECT (SELECT category_id FROM categories WHERE category_name = 'Điện thoại'), v.name, v.descr, v.price, v.stock, v.img, v.old_price, v.is_hot
FROM (
    SELECT 'iPhone 15' name, 'Chip A16 Bionic, camera 48MP, Dynamic Island' descr, 19990000 price, 30 stock, 'assets/img/products/iphone-15.svg' img, NULL old_price, 0 is_hot
    UNION ALL SELECT 'iPhone 15 Plus', 'Màn hình lớn 6.7", pin trâu', 22990000, 20, 'assets/img/products/iphone-15-plus.svg', NULL, 0
    UNION ALL SELECT 'iPhone 16', 'Chip A18, camera nút Action mới', 23990000, 18, 'assets/img/products/iphone-16.svg', NULL, 1
    UNION ALL SELECT 'iPhone 16 Pro Max', 'Chip A18 Pro, camera 48MP 5x zoom quang học', 34990000, 12, 'assets/img/products/iphone-16-pro-max.svg', NULL, 1
    UNION ALL SELECT 'iPhone 14', 'Chip A15 Bionic, giá tốt cho người dùng phổ thông', 15990000, 22, 'assets/img/products/iphone-14.svg', 17990000, 0
    UNION ALL SELECT 'Samsung Galaxy S24 Ultra', 'Bút S Pen, camera 200MP, khung Titan', 29990000, 20, 'assets/img/products/galaxy-s24-ultra.svg', NULL, 1
    UNION ALL SELECT 'Samsung Galaxy S24+', 'Màn hình 6.7" Dynamic AMOLED 2X', 24990000, 18, 'assets/img/products/galaxy-s24-plus.svg', NULL, 0
    UNION ALL SELECT 'Samsung Galaxy Z Fold6', 'Màn hình gập, đa nhiệm mạnh mẽ', 40990000, 8, 'assets/img/products/galaxy-z-fold6.svg', NULL, 1
    UNION ALL SELECT 'Samsung Galaxy Z Flip6', 'Gập bỏ túi, màn phụ tiện lợi', 25990000, 14, 'assets/img/products/galaxy-z-flip6.svg', NULL, 0
    UNION ALL SELECT 'Samsung Galaxy A55', 'Tầm trung, pin khỏe, giá hợp lý', 9990000, 35, 'assets/img/products/galaxy-a55.svg', 10990000, 0
    UNION ALL SELECT 'OPPO Reno12', 'Camera chân dung AI, thiết kế mỏng nhẹ', 9990000, 25, 'assets/img/products/oppo-reno12.svg', NULL, 0
    UNION ALL SELECT 'OPPO Reno12 Pro', 'Sạc nhanh 80W, quay video AI', 12990000, 20, 'assets/img/products/oppo-reno12-pro.svg', NULL, 1
    UNION ALL SELECT 'OPPO Find X8', 'Flagship camera Hasselblad', 21990000, 15, 'assets/img/products/oppo-find-x8.svg', NULL, 1
    UNION ALL SELECT 'OPPO A3x', 'Giá rẻ, bền bỉ, pin 5000mAh', 3990000, 40, 'assets/img/products/oppo-a3x.svg', NULL, 0
    UNION ALL SELECT 'OPPO A98', 'Màn hình AMOLED cong, sạc 67W', 6990000, 28, 'assets/img/products/oppo-a98.svg', 7690000, 0
    UNION ALL SELECT 'OPPO Find N3', 'Gập màn hình lớn cho công việc', 35990000, 6, 'assets/img/products/oppo-find-n3.svg', NULL, 0
    UNION ALL SELECT 'Nokia G42', 'Android thuần, có thể tự sửa chữa', 4990000, 25, 'assets/img/products/nokia-g42.svg', NULL, 0
    UNION ALL SELECT 'Nokia X30', 'Vỏ tái chế, chống nước IP67', 8990000, 15, 'assets/img/products/nokia-x30.svg', NULL, 0
    UNION ALL SELECT 'Nokia C32', 'Phổ thông, pin bền cho người mới dùng smartphone', 2990000, 40, 'assets/img/products/nokia-c32.svg', NULL, 0
    UNION ALL SELECT 'Nokia 110 4G', 'Điện thoại phổ thông, pin nhiều ngày', 690000, 60, 'assets/img/products/nokia-110-4g.svg', NULL, 0
    UNION ALL SELECT 'Nokia 8210 4G', 'Thiết kế huyền thoại, phiên bản 4G', 990000, 50, 'assets/img/products/nokia-8210-4g.svg', NULL, 1
    UNION ALL SELECT 'Nokia XR21', 'Chống va đập, chuẩn quân đội', 12990000, 10, 'assets/img/products/nokia-xr21.svg', NULL, 0
) v
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.product_name = v.name);

INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_url, old_price, is_hot)
SELECT (SELECT category_id FROM categories WHERE category_name = 'Máy tính bảng'), v.name, v.descr, v.price, v.stock, v.img, v.old_price, v.is_hot
FROM (
    SELECT 'iPad Air' name, 'Chip M2, hỗ trợ Apple Pencil Pro' descr, 16990000 price, 20 stock, 'assets/img/products/ipad-air.svg' img, NULL old_price, 1 is_hot
    UNION ALL SELECT 'iPad Pro M4', 'Màn hình Ultra Retina XDR, siêu mỏng', 27990000, 10, 'assets/img/products/ipad-pro-m4.svg', NULL, 1
    UNION ALL SELECT 'iPad 10th Gen', 'Lựa chọn phổ thông, màn hình 10.9"', 10990000, 25, 'assets/img/products/ipad-10.svg', NULL, 0
    UNION ALL SELECT 'Samsung Galaxy Tab S9', 'Bút S Pen đi kèm, chống nước IP68', 18990000, 15, 'assets/img/products/galaxy-tab-s9.svg', NULL, 0
    UNION ALL SELECT 'Xiaomi Pad 6', 'Màn hình 144Hz, giá tốt', 7990000, 22, 'assets/img/products/xiaomi-pad-6.svg', 8990000, 0
    UNION ALL SELECT 'Samsung Galaxy Tab A9', 'Phổ thông, phù hợp học tập giải trí', 4290000, 30, 'assets/img/products/galaxy-tab-a9.svg', NULL, 0
) v
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.product_name = v.name);

INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_url, old_price, is_hot)
SELECT (SELECT category_id FROM categories WHERE category_name = 'Tai nghe'), v.name, v.descr, v.price, v.stock, v.img, v.old_price, v.is_hot
FROM (
    SELECT 'AirPods 4' name, 'Thiết kế mới, âm thanh không gian' descr, 3490000 price, 35 stock, 'assets/img/products/airpods-4.svg' img, NULL old_price, 0 is_hot
    UNION ALL SELECT 'AirPods Max', 'Over-ear cao cấp, chống ồn chủ động', 13990000, 8, 'assets/img/products/airpods-max.svg', NULL, 1
    UNION ALL SELECT 'Galaxy Buds3 Pro', 'Chống ồn AI, âm thanh Hi-Fi 24bit', 4990000, 20, 'assets/img/products/galaxy-buds3-pro.svg', NULL, 0
    UNION ALL SELECT 'Sony WF-1000XM5', 'Chống ồn hàng đầu thị trường', 6490000, 15, 'assets/img/products/sony-wf-1000xm5.svg', 6990000, 1
    UNION ALL SELECT 'JBL Tune 510BT', 'Bluetooth phổ thông, pin 40 giờ', 890000, 45, 'assets/img/products/jbl-tune-510bt.svg', NULL, 0
    UNION ALL SELECT 'Xiaomi Buds 4', 'Chống ồn chủ động, giá tốt', 1290000, 30, 'assets/img/products/xiaomi-buds-4.svg', NULL, 0
) v
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.product_name = v.name);

-- Kiểm tra nhanh sau khi chạy xong:
-- SELECT c.category_name, COUNT(*) FROM products p JOIN categories c ON p.category_id = c.category_id GROUP BY c.category_name;
