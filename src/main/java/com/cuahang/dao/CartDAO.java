package com.cuahang.dao;

import com.cuahang.model.CartItem;
import com.cuahang.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO {

    public List<CartItem> findByUser(int userId) {
        List<CartItem> list = new ArrayList<>();
        String sql = "SELECT ci.*, p.product_name, p.price, p.image_url, p.stock_quantity " +
                     "FROM cart_items ci JOIN products p ON ci.product_id = p.product_id " +
                     "WHERE ci.user_id = ? ORDER BY ci.cart_item_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn giỏ hàng", e);
        }
        return list;
    }

    /** Thêm sản phẩm vào giỏ; nếu đã có thì cộng dồn số lượng (nhờ UNIQUE KEY user_id+product_id). */
    public void addOrIncrease(int userId, int productId, int quantity) {
        String sql = "INSERT INTO cart_items (user_id, product_id, quantity) VALUES (?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            ps.setInt(3, quantity);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi thêm vào giỏ hàng", e);
        }
    }

    public void updateQuantity(int cartItemId, int userId, int quantity) {
        String sql = "UPDATE cart_items SET quantity = ? WHERE cart_item_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setInt(2, cartItemId);
            ps.setInt(3, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật số lượng giỏ hàng", e);
        }
    }

    public void remove(int cartItemId, int userId) {
        String sql = "DELETE FROM cart_items WHERE cart_item_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cartItemId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi xóa sản phẩm khỏi giỏ hàng", e);
        }
    }

    /** Xóa sạch giỏ hàng sau khi đặt hàng thành công - dùng chung Connection để nằm trong transaction. */
    public void clearCart(Connection conn, int userId) throws SQLException {
        String sql = "DELETE FROM cart_items WHERE user_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    private CartItem mapRow(ResultSet rs) throws SQLException {
        CartItem ci = new CartItem();
        ci.setCartItemId(rs.getInt("cart_item_id"));
        ci.setUserId(rs.getInt("user_id"));
        ci.setProductId(rs.getInt("product_id"));
        ci.setProductName(rs.getString("product_name"));
        ci.setPrice(rs.getBigDecimal("price"));
        ci.setImageUrl(rs.getString("image_url"));
        ci.setStockQuantity(rs.getInt("stock_quantity"));
        ci.setQuantity(rs.getInt("quantity"));
        return ci;
    }
}
