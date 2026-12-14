package com.cuahang.dao;

import com.cuahang.model.Product;
import com.cuahang.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {

    private static final String BASE_SELECT =
            "SELECT p.*, c.category_name FROM products p " +
            "JOIN categories c ON p.category_id = c.category_id ";

    /**
     * Tìm sản phẩm có phân trang + lọc theo tên/danh mục.
     * @param keyword    từ khóa tìm theo tên (có thể null/rỗng)
     * @param categoryId lọc theo danh mục, 0 = tất cả
     * @param page       trang hiện tại, bắt đầu từ 1
     * @param pageSize   số sản phẩm mỗi trang
     */
    public List<Product> search(String keyword, int categoryId, int page, int pageSize) {
        return search(keyword, categoryId, page, pageSize, "newest");
    }

    public List<Product> search(String keyword, int categoryId, int page, int pageSize, String sort) {
        List<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(BASE_SELECT + "WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND p.product_name LIKE ? ");
            params.add("%" + keyword.trim() + "%");
        }
        if (categoryId > 0) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
        }
        // Whitelist cứng để tránh SQL injection qua tham số sort (không dùng trực tiếp giá trị từ URL vào SQL).
        String orderBy;
        switch (sort == null ? "" : sort) {
            case "price_asc":  orderBy = "p.price ASC"; break;
            case "price_desc": orderBy = "p.price DESC"; break;
            case "name_asc":   orderBy = "p.product_name ASC"; break;
            default:           orderBy = "p.product_id DESC"; // "newest"
        }
        sql.append("ORDER BY ").append(orderBy).append(" LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi tìm kiếm sản phẩm", e);
        }
        return list;
    }

    /** Đếm tổng số sản phẩm khớp bộ lọc, dùng để tính tổng số trang. */
    public int countSearch(String keyword, int categoryId) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM products p WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND p.product_name LIKE ? ");
            params.add("%" + keyword.trim() + "%");
        }
        if (categoryId > 0) {
            sql.append("AND p.category_id = ? ");
            params.add(categoryId);
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi đếm sản phẩm", e);
        }
        return 0;
    }

    public Product findById(int id) {
        String sql = BASE_SELECT + "WHERE p.product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn sản phẩm theo id", e);
        }
        return null;
    }

    public List<Product> findAll() {
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(BASE_SELECT + "ORDER BY p.product_id DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn danh sách sản phẩm", e);
        }
        return list;
    }

    public boolean insert(Product p) {
        String sql = "INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_url, old_price, is_hot, brand, warranty_months) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindProduct(ps, p);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi thêm sản phẩm", e);
        }
    }

    public boolean update(Product p) {
        String sql = "UPDATE products SET category_id=?, product_name=?, description=?, price=?, stock_quantity=?, image_url=?, old_price=?, is_hot=?, brand=?, warranty_months=? " +
                     "WHERE product_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bindProduct(ps, p);
            ps.setInt(11, p.getProductId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật sản phẩm", e);
        }
    }

    /** Sản phẩm nổi bật cho trang chủ: is_hot=1 hoặc đang giảm giá, mới nhất trước. */
    public List<Product> findFeatured(int limit) {
        String sql = BASE_SELECT + "WHERE p.is_hot = 1 OR p.old_price IS NOT NULL " +
                     "ORDER BY p.is_hot DESC, p.product_id DESC LIMIT ?";
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn sản phẩm nổi bật", e);
        }
        return list;
    }

    /** Sản phẩm mới nhất cho trang chủ. */
    public List<Product> findNewest(int limit) {
        String sql = BASE_SELECT + "ORDER BY p.product_id DESC LIMIT ?";
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn sản phẩm mới", e);
        }
        return list;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM products WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi xóa sản phẩm", e);
        }
    }

    /** Trừ tồn kho khi đặt hàng thành công. Dùng chung transaction với OrderDAO.createOrder. */
    public void decreaseStock(Connection conn, int productId, int quantity) throws SQLException {
        String sql = "UPDATE products SET stock_quantity = stock_quantity - ? WHERE product_id = ? AND stock_quantity >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, productId);
            ps.setInt(3, quantity);
            int rows = ps.executeUpdate();
            if (rows == 0) {
                throw new SQLException("Sản phẩm id=" + productId + " không đủ tồn kho");
            }
        }
    }

    /** Sản phẩm cùng danh mục (trừ chính nó) -> dùng cho khối "Sản phẩm liên quan" ở trang chi tiết. */
    public List<Product> findRelated(int categoryId, int excludeProductId, int limit) {
        String sql = BASE_SELECT + "WHERE p.category_id = ? AND p.product_id <> ? " +
                     "ORDER BY p.product_id DESC LIMIT ?";
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            ps.setInt(2, excludeProductId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn sản phẩm liên quan", e);
        }
        return list;
    }

    /** Tổng số sản phẩm (dùng cho thẻ thống kê dashboard admin). */
    public int countAll() {
        String sql = "SELECT COUNT(*) FROM products";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi đếm sản phẩm", e);
        }
        return 0;
    }

    /**
     * Top sản phẩm bán chạy THẬT, tính từ tổng số lượng đã bán trong order_details
     * (không tính đơn CANCELLED). Nếu chưa có đơn hàng nào, danh sách trả về rỗng
     * -> trang gọi hàm này cần tự xử lý fallback (VD: hiện sản phẩm mới nhất thay thế).
     */
    public List<Product> findBestSellers(int limit) {
        String sql = "SELECT p.*, c.category_name, COALESCE(SUM(od.quantity),0) AS sold_count " +
                     "FROM products p " +
                     "JOIN categories c ON p.category_id = c.category_id " +
                     "JOIN order_details od ON od.product_id = p.product_id " +
                     "JOIN orders o ON o.order_id = od.order_id AND o.status <> 'CANCELLED' " +
                     "GROUP BY p.product_id " +
                     "ORDER BY sold_count DESC LIMIT ?";
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = mapRow(rs);
                    p.setSoldCount(rs.getInt("sold_count"));
                    list.add(p);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn sản phẩm bán chạy", e);
        }
        return list;
    }

    /**
     * Sản phẩm đang giảm giá (old_price khác NULL) kèm số lượng đã bán thật -> dùng
     * cho khối "Flash Sale" trang chủ (thanh "đã bán X" dựa trên dữ liệu thật, không bịa số).
     */
    public List<Product> findFlashSale(int limit) {
        String sql = "SELECT p.*, c.category_name, " +
                     "(SELECT COALESCE(SUM(od.quantity),0) FROM order_details od " +
                     " JOIN orders o ON o.order_id = od.order_id AND o.status <> 'CANCELLED' " +
                     " WHERE od.product_id = p.product_id) AS sold_count " +
                     "FROM products p JOIN categories c ON p.category_id = c.category_id " +
                     "WHERE p.old_price IS NOT NULL AND p.old_price > p.price " +
                     "ORDER BY (p.old_price - p.price) / p.old_price DESC LIMIT ?";
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Product p = mapRow(rs);
                    p.setSoldCount(rs.getInt("sold_count"));
                    list.add(p);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn Flash Sale", e);
        }
        return list;
    }

    private void bindProduct(PreparedStatement ps, Product p) throws SQLException {
        ps.setInt(1, p.getCategoryId());
        ps.setString(2, p.getProductName());
        ps.setString(3, p.getDescription());
        ps.setBigDecimal(4, p.getPrice());
        ps.setInt(5, p.getStockQuantity());
        ps.setString(6, p.getImageUrl());
        ps.setBigDecimal(7, p.getOldPrice());
        ps.setBoolean(8, p.isHot());
        ps.setString(9, p.getBrand());
        if (p.getWarrantyMonths() == null) ps.setNull(10, Types.INTEGER);
        else ps.setInt(10, p.getWarrantyMonths());
    }

    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setCategoryName(rs.getString("category_name"));
        p.setProductName(rs.getString("product_name"));
        p.setDescription(rs.getString("description"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setStockQuantity(rs.getInt("stock_quantity"));
        p.setImageUrl(rs.getString("image_url"));
        p.setOldPrice(rs.getBigDecimal("old_price"));
        p.setHot(rs.getBoolean("is_hot"));
        p.setBrand(rs.getString("brand"));
        int warranty = rs.getInt("warranty_months");
        p.setWarrantyMonths(rs.wasNull() ? null : warranty);
        p.setCreatedAt(rs.getTimestamp("created_at"));
        // Hệ thống chưa có bảng đánh giá (reviews) -> tạm tính rating giả định ổn định
        // theo product_id (4.5 - 5.0) chỉ để hiển thị sao cho đẹp giao diện.
        // Xem TODO Phase 2 trong roadmap để thay bằng rating thật.
        p.setRating(4.5 + (p.getProductId() % 6) / 10.0);
        return p;
    }
}
