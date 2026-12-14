-- =========================================
-- MIGRATION v5 — Voucher, Đánh giá, Wishlist, role STAFF.
-- Không xoá dữ liệu cũ. Chạy: mysql -u root -p quanlybanhang < migration_v5.sql
-- =========================================
USE quanlybanhang;

ALTER TABLE users MODIFY COLUMN role ENUM('USER', 'STAFF', 'ADMIN') NOT NULL DEFAULT 'USER';

CREATE TABLE IF NOT EXISTS vouchers (
    voucher_id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    discount_type ENUM('PERCENT', 'AMOUNT') NOT NULL DEFAULT 'PERCENT',
    discount_value DECIMAL(12,2) NOT NULL,
    min_order_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    max_discount_amount DECIMAL(12,2) NULL,
    max_uses INT NULL,
    used_count INT NOT NULL DEFAULT 0,
    expiry_date DATE NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE orders
    ADD COLUMN IF NOT EXISTS voucher_code VARCHAR(30) NULL AFTER estimated_delivery,
    ADD COLUMN IF NOT EXISTS discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0 AFTER voucher_code;

CREATE TABLE IF NOT EXISTS reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    rating TINYINT NOT NULL,
    comment VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT chk_rating_range CHECK (rating BETWEEN 1 AND 5)
);

CREATE TABLE IF NOT EXISTS wishlist (
    wishlist_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_product (user_id, product_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

INSERT INTO vouchers (code, discount_type, discount_value, min_order_amount, max_discount_amount, max_uses, expiry_date)
SELECT 'SHOPVIET10', 'PERCENT', 10, 300000, 200000, NULL, NULL
WHERE NOT EXISTS (SELECT 1 FROM vouchers WHERE code = 'SHOPVIET10');

INSERT INTO vouchers (code, discount_type, discount_value, min_order_amount, max_discount_amount, max_uses, expiry_date)
SELECT 'FREESHIP', 'AMOUNT', 30000, 0, NULL, NULL, NULL
WHERE NOT EXISTS (SELECT 1 FROM vouchers WHERE code = 'FREESHIP');

INSERT INTO vouchers (code, discount_type, discount_value, min_order_amount, max_discount_amount, max_uses, expiry_date)
SELECT 'SALE50K', 'AMOUNT', 50000, 500000, NULL, 100, NULL
WHERE NOT EXISTS (SELECT 1 FROM vouchers WHERE code = 'SALE50K');
