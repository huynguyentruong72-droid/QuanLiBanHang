-- =========================================
-- MIGRATION v2 — dùng nếu bạn ĐÃ có sẵn database quanlybanhang với dữ liệu
-- và không muốn chạy lại schema.sql (sẽ xóa hết dữ liệu cũ).
-- Chạy: mysql -u root -p quanlybanhang < migration_v2.sql
-- =========================================
USE quanlybanhang;

ALTER TABLE products
    ADD COLUMN IF NOT EXISTS old_price DECIMAL(12,2) NULL AFTER image_url,
    ADD COLUMN IF NOT EXISTS is_hot TINYINT(1) NOT NULL DEFAULT 0 AFTER old_price;

-- Ràng buộc không cho giá / tồn kho âm (bỏ qua nếu bản MySQL của bạn không hỗ trợ
-- IF NOT EXISTS cho CONSTRAINT — khi đó hãy chạy 2 dòng ALTER TABLE bên dưới tay
-- và bỏ qua lỗi "Duplicate check constraint" nếu đã tồn tại).
ALTER TABLE products ADD CONSTRAINT chk_price_non_negative CHECK (price >= 0);
ALTER TABLE products ADD CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0);

CREATE INDEX idx_products_name ON products (product_name);
CREATE INDEX idx_products_category ON products (category_id);

-- (Tuỳ chọn) đổi ảnh mẫu cũ trên placehold.co sang ảnh local có sẵn trong project,
-- để không phụ thuộc mạng khi demo. Bỏ qua đoạn này nếu bạn đã tự thêm ảnh khác.
UPDATE products SET image_url = 'assets/img/products/iphone-15-pro.svg',  old_price = NULL,      is_hot = 1 WHERE product_name = 'iPhone 15 Pro';
UPDATE products SET image_url = 'assets/img/products/galaxy-s24.svg',     old_price = 22990000,  is_hot = 0 WHERE product_name = 'Samsung Galaxy S24';
UPDATE products SET image_url = 'assets/img/products/macbook-air-m3.svg', old_price = NULL,      is_hot = 1 WHERE product_name = 'MacBook Air M3';
UPDATE products SET image_url = 'assets/img/products/dell-xps-13.svg',    old_price = 35990000,  is_hot = 0 WHERE product_name = 'Dell XPS 13';
UPDATE products SET image_url = 'assets/img/products/airpods-pro-2.svg'   WHERE product_name = 'Tai nghe AirPods Pro 2';
UPDATE products SET image_url = 'assets/img/products/sac-nhanh-65w.svg'   WHERE product_name = 'Sạc nhanh 65W';
UPDATE products SET image_url = 'assets/img/products/apple-watch-9.svg',  is_hot = 1 WHERE product_name = 'Apple Watch Series 9';
UPDATE products SET image_url = 'assets/img/products/mi-band-8.svg',      old_price = 1090000 WHERE product_name = 'Xiaomi Smart Band 8';
