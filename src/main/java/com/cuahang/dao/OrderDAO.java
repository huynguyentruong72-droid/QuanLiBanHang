package com.cuahang.dao;

import com.cuahang.model.CartItem;
import com.cuahang.model.Order;
import com.cuahang.model.OrderDetail;
import com.cuahang.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO {

    private final ProductDAO productDAO = new ProductDAO();
    private final CartDAO cartDAO = new CartDAO();

    /**
     * Tạo đơn hàng từ danh sách CartItem trong 1 TRANSACTION duy nhất:
     * 1) insert vào orders  2) insert từng dòng order_details
     * 3) trừ tồn kho từng sản phẩm  4) xóa giỏ hàng
     * Nếu bất kỳ bước nào lỗi (VD: hết hàng) -> rollback toàn bộ, không đơn hàng "ma".
     *
     * @return orderId nếu thành công, -1 nếu thất bại
     */
    public int createOrderFromCart(int userId, String shippingAddress, List<CartItem> items) {
        return createOrderFromCart(userId, shippingAddress, items, "COD", "STANDARD", null, null, null, java.math.BigDecimal.ZERO);
    }

    public int createOrderFromCart(int userId, String shippingAddress, List<CartItem> items,
                                    String paymentMethod, String shippingMethod, String note, String estimatedDelivery,
                                    String voucherCode, java.math.BigDecimal discountAmount) {
        if (items == null || items.isEmpty()) return -1;

        BigDecimal subtotal = BigDecimal.ZERO;
        for (CartItem ci : items) subtotal = subtotal.add(ci.getSubtotal());
        if (discountAmount == null) discountAmount = BigDecimal.ZERO;
        BigDecimal total = subtotal.subtract(discountAmount);
        if (total.signum() < 0) total = BigDecimal.ZERO;

        String insertOrderSql = "INSERT INTO orders (user_id, total_amount, status, shipping_address, " +
                "payment_method, shipping_method, note, estimated_delivery, voucher_code, discount_amount) " +
                "VALUES (?, ?, 'PENDING', ?, ?, ?, ?, ?, ?, ?)";
        String insertDetailSql = "INSERT INTO order_details (order_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // bắt đầu transaction

            int orderId;
            try (PreparedStatement ps = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, userId);
                ps.setBigDecimal(2, total);
                ps.setString(3, shippingAddress);
                ps.setString(4, (paymentMethod == null) ? "COD" : paymentMethod);
                ps.setString(5, (shippingMethod == null) ? "STANDARD" : shippingMethod);
                ps.setString(6, note);
                ps.setString(7, estimatedDelivery);
                ps.setString(8, voucherCode);
                ps.setBigDecimal(9, discountAmount);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    keys.next();
                    orderId = keys.getInt(1);
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(insertDetailSql)) {
                for (CartItem ci : items) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, ci.getProductId());
                    ps.setInt(3, ci.getQuantity());
                    ps.setBigDecimal(4, ci.getPrice());
                    ps.addBatch();

                    // trừ tồn kho - sẽ ném SQLException nếu không đủ hàng
                    productDAO.decreaseStock(conn, ci.getProductId(), ci.getQuantity());
                }
                ps.executeBatch();
            }

            cartDAO.clearCart(conn, userId);

            conn.commit(); // mọi thứ OK -> chốt transaction
            return orderId;

        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { /* bỏ qua lỗi rollback */ }
            }
            throw new RuntimeException("Lỗi tạo đơn hàng: " + e.getMessage(), e);
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { /* ignore */ }
            }
        }
    }

    public List<Order> findByUser(int userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY order_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapOrderRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn đơn hàng theo user", e);
        }
        return list;
    }

    public List<Order> findAll() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, u.full_name AS customer_name FROM orders o " +
                     "JOIN users u ON o.user_id = u.user_id ORDER BY o.order_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Order o = mapOrderRow(rs);
                o.setCustomerName(rs.getString("customer_name"));
                list.add(o);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn tất cả đơn hàng", e);
        }
        return list;
    }

    /** Lấy 1 đơn hàng kèm chi tiết sản phẩm. Trả null nếu không tìm thấy hoặc không thuộc về userId (khi userId > 0). */
    public Order findByIdWithDetails(int orderId, int userIdToCheck) {
        String sql = "SELECT o.*, u.full_name AS customer_name FROM orders o " +
                     "JOIN users u ON o.user_id = u.user_id WHERE o.order_id = ?";
        Order order = null;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    order = mapOrderRow(rs);
                    order.setCustomerName(rs.getString("customer_name"));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn đơn hàng", e);
        }

        if (order == null) return null;
        if (userIdToCheck > 0 && order.getUserId() != userIdToCheck) return null; // chống truy cập đơn hàng người khác

        String detailSql = "SELECT od.*, p.product_name, p.image_url FROM order_details od " +
                            "JOIN products p ON od.product_id = p.product_id WHERE od.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(detailSql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                List<OrderDetail> details = new ArrayList<>();
                while (rs.next()) {
                    OrderDetail d = new OrderDetail();
                    d.setOrderDetailId(rs.getInt("order_detail_id"));
                    d.setOrderId(rs.getInt("order_id"));
                    d.setProductId(rs.getInt("product_id"));
                    d.setProductName(rs.getString("product_name"));
                    d.setImageUrl(rs.getString("image_url"));
                    d.setQuantity(rs.getInt("quantity"));
                    d.setUnitPrice(rs.getBigDecimal("unit_price"));
                    details.add(d);
                }
                order.setDetails(details);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn chi tiết đơn hàng", e);
        }
        return order;
    }

    public boolean updateStatus(int orderId, String status) {
        String sql = "UPDATE orders SET status = ? WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật trạng thái đơn hàng", e);
        }
    }

    public boolean updatePaymentStatus(int orderId, String paymentStatus) {
        String sql = "UPDATE orders SET payment_status = ? WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, paymentStatus);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật trạng thái thanh toán", e);
        }
    }

    private Order mapOrderRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("order_id"));
        o.setUserId(rs.getInt("user_id"));
        o.setOrderDate(rs.getTimestamp("order_date"));
        o.setTotalAmount(rs.getBigDecimal("total_amount"));
        o.setStatus(rs.getString("status"));
        o.setShippingAddress(rs.getString("shipping_address"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setPaymentStatus(rs.getString("payment_status"));
        o.setShippingMethod(rs.getString("shipping_method"));
        o.setNote(rs.getString("note"));
        o.setEstimatedDelivery(rs.getString("estimated_delivery"));
        o.setVoucherCode(rs.getString("voucher_code"));
        o.setDiscountAmount(rs.getBigDecimal("discount_amount"));
        return o;
    }

    // ===================== Thống kê cho Dashboard Admin =====================
    // Doanh thu CHỈ tính đơn không bị huỷ (khác 'CANCELLED'), phản ánh đúng tiền thực thu.

    public java.math.BigDecimal getRevenueToday() {
        String sql = "SELECT COALESCE(SUM(total_amount),0) FROM orders " +
                     "WHERE status <> 'CANCELLED' AND DATE(order_date) = CURDATE()";
        return queryBigDecimal(sql);
    }

    public java.math.BigDecimal getRevenueTotal() {
        String sql = "SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status <> 'CANCELLED'";
        return queryBigDecimal(sql);
    }

    public int getOrderCountToday() {
        String sql = "SELECT COUNT(*) FROM orders WHERE DATE(order_date) = CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi đếm đơn hàng hôm nay", e);
        }
        return 0;
    }

    /** Doanh thu 7 ngày gần nhất (kể cả ngày không có đơn -> trả về 0), dùng vẽ biểu đồ cột. */
    public java.util.LinkedHashMap<String, java.math.BigDecimal> getRevenueLast7Days() {
        java.util.LinkedHashMap<String, java.math.BigDecimal> result = new java.util.LinkedHashMap<>();
        java.time.LocalDate today = java.time.LocalDate.now();
        for (int i = 6; i >= 0; i--) {
            result.put(today.minusDays(i).toString(), java.math.BigDecimal.ZERO);
        }
        String sql = "SELECT DATE(order_date) d, COALESCE(SUM(total_amount),0) total FROM orders " +
                     "WHERE status <> 'CANCELLED' AND order_date >= (CURDATE() - INTERVAL 6 DAY) " +
                     "GROUP BY DATE(order_date)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String d = rs.getDate("d").toLocalDate().toString();
                if (result.containsKey(d)) result.put(d, rs.getBigDecimal("total"));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn doanh thu 7 ngày", e);
        }
        return result;
    }

    private java.math.BigDecimal queryBigDecimal(String sql) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getBigDecimal(1);
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn thống kê", e);
        }
        return java.math.BigDecimal.ZERO;
    }
}
