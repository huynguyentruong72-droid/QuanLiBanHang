-- =========================================
-- MIGRATION v4 — thêm cột thanh toán/vận chuyển cho orders + brand/bảo hành cho products.
-- Không xoá dữ liệu cũ. Chạy: mysql -u root -p quanlybanhang < migration_v4.sql
-- =========================================
USE quanlybanhang;

ALTER TABLE orders
    ADD COLUMN IF NOT EXISTS payment_method ENUM('COD','QR','MOMO') NOT NULL DEFAULT 'COD' AFTER shipping_address,
    ADD COLUMN IF NOT EXISTS payment_status ENUM('UNPAID','PAID') NOT NULL DEFAULT 'UNPAID' AFTER payment_method,
    ADD COLUMN IF NOT EXISTS shipping_method ENUM('STANDARD','EXPRESS') NOT NULL DEFAULT 'STANDARD' AFTER payment_status,
    ADD COLUMN IF NOT EXISTS note VARCHAR(255) AFTER shipping_method,
    ADD COLUMN IF NOT EXISTS estimated_delivery VARCHAR(50) AFTER note;

ALTER TABLE products
    ADD COLUMN IF NOT EXISTS brand VARCHAR(50) NULL AFTER is_hot,
    ADD COLUMN IF NOT EXISTS warranty_months INT NULL DEFAULT 12 AFTER brand;
