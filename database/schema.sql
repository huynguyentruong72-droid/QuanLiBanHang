-- =========================================
-- DATABASE: quanlybanhang
-- Chạy toàn bộ file này trong MySQL Workbench
-- hoặc: mysql -u root -p < schema.sql
-- =========================================

DROP DATABASE IF EXISTS quanlybanhang;
CREATE DATABASE quanlybanhang CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quanlybanhang;

-- Bảng người dùng
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,      -- lưu chuỗi hash BCrypt
    phone VARCHAR(20),
    address VARCHAR(255),
    role ENUM('USER', 'STAFF', 'ADMIN') NOT NULL DEFAULT 'USER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng danh mục sản phẩm
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

-- Bảng sản phẩm
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(12,2) NOT NULL DEFAULT 0,
    stock_quantity INT NOT NULL DEFAULT 0,
    image_url VARCHAR(255),
    old_price DECIMAL(12,2) NULL,           -- giá trước giảm; NULL = không giảm giá (hiện badge SALE khi có giá trị)
    is_hot TINYINT(1) NOT NULL DEFAULT 0,   -- admin bật/tắt để hiện badge HOT ở trang chủ
    brand VARCHAR(50) NULL,                 -- tên hãng, dùng cho lọc/hiển thị (Apple, Samsung, OPPO, Nokia...)
    warranty_months INT NULL DEFAULT 12,    -- số tháng bảo hành
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE,
    CONSTRAINT chk_price_non_negative CHECK (price >= 0),
    CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0)
);
CREATE INDEX idx_products_name ON products (product_name);
CREATE INDEX idx_products_category ON products (category_id);

-- Bảng giỏ hàng
CREATE TABLE cart_items (
    cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    UNIQUE KEY unique_cart_item (user_id, product_id)
);

-- Bảng đơn hàng
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    status ENUM('PENDING', 'CONFIRMED', 'SHIPPING', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    shipping_address VARCHAR(255) NOT NULL,
    payment_method ENUM('COD', 'QR', 'MOMO') NOT NULL DEFAULT 'COD',
    payment_status ENUM('UNPAID', 'PAID') NOT NULL DEFAULT 'UNPAID',
    shipping_method ENUM('STANDARD', 'EXPRESS') NOT NULL DEFAULT 'STANDARD',
    note VARCHAR(255),
    estimated_delivery VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Bảng chi tiết đơn hàng
CREATE TABLE order_details (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Mã giảm giá (admin tạo/sửa/xoá, áp dụng lúc checkout)
CREATE TABLE vouchers (
    voucher_id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    discount_type ENUM('PERCENT', 'AMOUNT') NOT NULL DEFAULT 'PERCENT',
    discount_value DECIMAL(12,2) NOT NULL,          -- % (0-100) hoặc số tiền cố định tuỳ discount_type
    min_order_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    max_discount_amount DECIMAL(12,2) NULL,         -- trần giảm tối đa (áp dụng khi discount_type=PERCENT), NULL = không giới hạn
    max_uses INT NULL,                              -- NULL = không giới hạn lượt dùng
    used_count INT NOT NULL DEFAULT 0,
    expiry_date DATE NULL,                          -- NULL = không hết hạn
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE orders
    ADD COLUMN voucher_code VARCHAR(30) NULL AFTER estimated_delivery,
    ADD COLUMN discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0 AFTER voucher_code;

-- Đánh giá sản phẩm
CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    rating TINYINT NOT NULL,                        -- 1..5
    comment VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT chk_rating_range CHECK (rating BETWEEN 1 AND 5)
);

-- Yêu thích (wishlist)
CREATE TABLE wishlist (
    wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_product (user_id, product_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- Vài voucher mẫu
INSERT INTO vouchers (code, discount_type, discount_value, min_order_amount, max_discount_amount, max_uses, expiry_date) VALUES
('SHOPVIET10', 'PERCENT', 10, 300000, 200000, NULL, NULL),
('FREESHIP', 'AMOUNT', 30000, 0, NULL, NULL, NULL),
('SALE50K', 'AMOUNT', 50000, 500000, NULL, 100, NULL);

-- =========================================
-- DỮ LIỆU MẪU
-- =========================================

-- Tài khoản admin mặc định: admin@shop.com / admin123 (hash BCrypt bên dưới đã kiểm tra
-- khớp với jBCrypt 0.4). Nhớ đổi mật khẩu khi triển khai thật.
INSERT INTO users (full_name, email, password, phone, address, role) VALUES
('Quản trị viên', 'admin@shop.com', '$2a$10$N.lz4dC4V7RaRtCp7M4eo.XnFdaV1SxVXHD7akRf.LikD7YPxk2uO', '0900000000', 'HCMC', 'ADMIN');

INSERT INTO categories (category_name) VALUES
('Điện thoại'), ('Laptop'), ('Phụ kiện'), ('Đồng hồ'), ('Máy tính bảng'), ('Tai nghe');

INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_url, old_price, is_hot) VALUES
-- Điện thoại: iPhone
(1, 'iPhone 15 Pro', 'Chip A17 Pro, camera 48MP, khung titan', 27990000, 25, 'assets/img/products/iphone-15-pro.svg', NULL, 1),
(1, 'iPhone 15', 'Chip A16 Bionic, camera 48MP, Dynamic Island', 19990000, 30, 'assets/img/products/iphone-15.svg', NULL, 0),
(1, 'iPhone 15 Plus', 'Màn hình lớn 6.7", pin trâu', 22990000, 20, 'assets/img/products/iphone-15-plus.svg', NULL, 0),
(1, 'iPhone 16', 'Chip A18, camera nút Action mới', 23990000, 18, 'assets/img/products/iphone-16.svg', NULL, 1),
(1, 'iPhone 16 Pro Max', 'Chip A18 Pro, camera 48MP 5x zoom quang học', 34990000, 12, 'assets/img/products/iphone-16-pro-max.svg', NULL, 1),
(1, 'iPhone 14', 'Chip A15 Bionic, giá tốt cho người dùng phổ thông', 15990000, 22, 'assets/img/products/iphone-14.svg', 17990000, 0),
-- Điện thoại: Samsung
(1, 'Samsung Galaxy S24', 'Snapdragon 8 Gen 3, AI camera', 19990000, 30, 'assets/img/products/galaxy-s24.svg', 22990000, 0),
(1, 'Samsung Galaxy S24 Ultra', 'Bút S Pen, camera 200MP, khung Titan', 29990000, 20, 'assets/img/products/galaxy-s24-ultra.svg', NULL, 1),
(1, 'Samsung Galaxy S24+', 'Màn hình 6.7" Dynamic AMOLED 2X', 24990000, 18, 'assets/img/products/galaxy-s24-plus.svg', NULL, 0),
(1, 'Samsung Galaxy Z Fold6', 'Màn hình gập, đa nhiệm mạnh mẽ', 40990000, 8, 'assets/img/products/galaxy-z-fold6.svg', NULL, 1),
(1, 'Samsung Galaxy Z Flip6', 'Gập bỏ túi, màn phụ tiện lợi', 25990000, 14, 'assets/img/products/galaxy-z-flip6.svg', NULL, 0),
(1, 'Samsung Galaxy A55', 'Tầm trung, pin khỏe, giá hợp lý', 9990000, 35, 'assets/img/products/galaxy-a55.svg', 10990000, 0),
-- Điện thoại: OPPO
(1, 'OPPO Reno12', 'Camera chân dung AI, thiết kế mỏng nhẹ', 9990000, 25, 'assets/img/products/oppo-reno12.svg', NULL, 0),
(1, 'OPPO Reno12 Pro', 'Sạc nhanh 80W, quay video AI', 12990000, 20, 'assets/img/products/oppo-reno12-pro.svg', NULL, 1),
(1, 'OPPO Find X8', 'Flagship camera Hasselblad', 21990000, 15, 'assets/img/products/oppo-find-x8.svg', NULL, 1),
(1, 'OPPO A3x', 'Giá rẻ, bền bỉ, pin 5000mAh', 3990000, 40, 'assets/img/products/oppo-a3x.svg', NULL, 0),
(1, 'OPPO A98', 'Màn hình AMOLED cong, sạc 67W', 6990000, 28, 'assets/img/products/oppo-a98.svg', 7690000, 0),
(1, 'OPPO Find N3', 'Gập màn hình lớn cho công việc', 35990000, 6, 'assets/img/products/oppo-find-n3.svg', NULL, 0),
-- Điện thoại: Nokia
(1, 'Nokia G42', 'Android thuần, có thể tự sửa chữa', 4990000, 25, 'assets/img/products/nokia-g42.svg', NULL, 0),
(1, 'Nokia X30', 'Vỏ tái chế, chống nước IP67', 8990000, 15, 'assets/img/products/nokia-x30.svg', NULL, 0),
(1, 'Nokia C32', 'Phổ thông, pin bền cho người mới dùng smartphone', 2990000, 40, 'assets/img/products/nokia-c32.svg', NULL, 0),
(1, 'Nokia 110 4G', 'Điện thoại phổ thông, pin nhiều ngày', 690000, 60, 'assets/img/products/nokia-110-4g.svg', NULL, 0),
(1, 'Nokia 8210 4G', 'Thiết kế huyền thoại, phiên bản 4G', 990000, 50, 'assets/img/products/nokia-8210-4g.svg', NULL, 1),
(1, 'Nokia XR21', 'Chống va đập, chuẩn quân đội', 12990000, 10, 'assets/img/products/nokia-xr21.svg', NULL, 0),
-- Laptop
(2, 'MacBook Air M3', 'Chip M3, 8GB RAM, 256GB SSD', 28990000, 15, 'assets/img/products/macbook-air-m3.svg', NULL, 1),
(2, 'Dell XPS 13', 'Intel Core Ultra 7, màn hình InfinityEdge', 32990000, 10, 'assets/img/products/dell-xps-13.svg', 35990000, 0),
-- Phụ kiện
(3, 'Tai nghe AirPods Pro 2', 'Chống ồn chủ động, sạc không dây', 5990000, 50, 'assets/img/products/airpods-pro-2.svg', NULL, 0),
(3, 'Sạc nhanh 65W', 'Sạc nhanh GaN đa cổng USB-C', 590000, 100, 'assets/img/products/sac-nhanh-65w.svg', NULL, 0),
-- Đồng hồ
(4, 'Apple Watch Series 9', 'Theo dõi sức khỏe, GPS', 10990000, 20, 'assets/img/products/apple-watch-9.svg', NULL, 1),
(4, 'Xiaomi Smart Band 8', 'Pin 16 ngày, đo nhịp tim 24/7', 890000, 60, 'assets/img/products/mi-band-8.svg', 1090000, 0),
-- Máy tính bảng
(5, 'iPad Air', 'Chip M2, hỗ trợ Apple Pencil Pro', 16990000, 20, 'assets/img/products/ipad-air.svg', NULL, 1),
(5, 'iPad Pro M4', 'Màn hình Ultra Retina XDR, siêu mỏng', 27990000, 10, 'assets/img/products/ipad-pro-m4.svg', NULL, 1),
(5, 'iPad 10th Gen', 'Lựa chọn phổ thông, màn hình 10.9"', 10990000, 25, 'assets/img/products/ipad-10.svg', NULL, 0),
(5, 'Samsung Galaxy Tab S9', 'Bút S Pen đi kèm, chống nước IP68', 18990000, 15, 'assets/img/products/galaxy-tab-s9.svg', NULL, 0),
(5, 'Xiaomi Pad 6', 'Màn hình 144Hz, giá tốt', 7990000, 22, 'assets/img/products/xiaomi-pad-6.svg', 8990000, 0),
(5, 'Samsung Galaxy Tab A9', 'Phổ thông, phù hợp học tập giải trí', 4290000, 30, 'assets/img/products/galaxy-tab-a9.svg', NULL, 0),
-- Tai nghe
(6, 'AirPods 4', 'Thiết kế mới, âm thanh không gian', 3490000, 35, 'assets/img/products/airpods-4.svg', NULL, 0),
(6, 'AirPods Max', 'Over-ear cao cấp, chống ồn chủ động', 13990000, 8, 'assets/img/products/airpods-max.svg', NULL, 1),
(6, 'Galaxy Buds3 Pro', 'Chống ồn AI, âm thanh Hi-Fi 24bit', 4990000, 20, 'assets/img/products/galaxy-buds3-pro.svg', NULL, 0),
(6, 'Sony WF-1000XM5', 'Chống ồn hàng đầu thị trường', 6490000, 15, 'assets/img/products/sony-wf-1000xm5.svg', 6990000, 1),
(6, 'JBL Tune 510BT', 'Bluetooth phổ thông, pin 40 giờ', 890000, 45, 'assets/img/products/jbl-tune-510bt.svg', NULL, 0),
(6, 'Xiaomi Buds 4', 'Chống ồn chủ động, giá tốt', 1290000, 30, 'assets/img/products/xiaomi-buds-4.svg', NULL, 0);
