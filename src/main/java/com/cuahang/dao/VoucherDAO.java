package com.cuahang.dao;

import com.cuahang.model.Voucher;
import com.cuahang.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class VoucherDAO {

    public List<Voucher> findAll() {
        String sql = "SELECT * FROM vouchers ORDER BY voucher_id DESC";
        List<Voucher> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn danh sách voucher", e);
        }
        return list;
    }

    public Voucher findByCode(String code) {
        String sql = "SELECT * FROM vouchers WHERE code = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn voucher", e);
        }
        return null;
    }

    public Voucher findById(int id) {
        String sql = "SELECT * FROM vouchers WHERE voucher_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi truy vấn voucher", e);
        }
        return null;
    }

    /**
     * Kiểm tra mã voucher có áp dụng được cho đơn hàng trị giá orderTotal không.
     * Trả về thông báo lỗi (String) nếu KHÔNG hợp lệ, hoặc null nếu hợp lệ.
     */
    public String validate(Voucher v, BigDecimal orderTotal) {
        if (v == null) return "Mã giảm giá không tồn tại.";
        if (!v.isActive()) return "Mã giảm giá đã bị vô hiệu hoá.";
        if (v.getExpiryDate() != null && v.getExpiryDate().before(new java.sql.Date(System.currentTimeMillis()))) {
            return "Mã giảm giá đã hết hạn.";
        }
        if (v.getMaxUses() != null && v.getUsedCount() >= v.getMaxUses()) {
            return "Mã giảm giá đã hết lượt sử dụng.";
        }
        if (orderTotal.compareTo(v.getMinOrderAmount()) < 0) {
            return "Đơn hàng cần tối thiểu " + v.getMinOrderAmount().toBigInteger() + "đ để dùng mã này.";
        }
        return null;
    }

    public boolean insert(Voucher v) {
        String sql = "INSERT INTO vouchers (code, discount_type, discount_value, min_order_amount, max_discount_amount, max_uses, expiry_date, is_active) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, v);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi thêm voucher (mã có thể đã tồn tại)", e);
        }
    }

    public boolean update(Voucher v) {
        String sql = "UPDATE vouchers SET code=?, discount_type=?, discount_value=?, min_order_amount=?, max_discount_amount=?, max_uses=?, expiry_date=?, is_active=? " +
                     "WHERE voucher_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            bind(ps, v);
            ps.setInt(9, v.getVoucherId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật voucher", e);
        }
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM vouchers WHERE voucher_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi xoá voucher", e);
        }
    }

    public void incrementUsedCount(String code) {
        String sql = "UPDATE vouchers SET used_count = used_count + 1 WHERE code = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Lỗi cập nhật lượt dùng voucher", e);
        }
    }

    private void bind(PreparedStatement ps, Voucher v) throws SQLException {
        ps.setString(1, v.getCode());
        ps.setString(2, v.getDiscountType());
        ps.setBigDecimal(3, v.getDiscountValue());
        ps.setBigDecimal(4, v.getMinOrderAmount());
        if (v.getMaxDiscountAmount() == null) ps.setNull(5, Types.DECIMAL); else ps.setBigDecimal(5, v.getMaxDiscountAmount());
        if (v.getMaxUses() == null) ps.setNull(6, Types.INTEGER); else ps.setInt(6, v.getMaxUses());
        ps.setDate(7, v.getExpiryDate());
        ps.setBoolean(8, v.isActive());
    }

    private Voucher mapRow(ResultSet rs) throws SQLException {
        Voucher v = new Voucher();
        v.setVoucherId(rs.getInt("voucher_id"));
        v.setCode(rs.getString("code"));
        v.setDiscountType(rs.getString("discount_type"));
        v.setDiscountValue(rs.getBigDecimal("discount_value"));
        v.setMinOrderAmount(rs.getBigDecimal("min_order_amount"));
        BigDecimal maxDiscount = rs.getBigDecimal("max_discount_amount");
        v.setMaxDiscountAmount(rs.wasNull() ? null : maxDiscount);
        int maxUses = rs.getInt("max_uses");
        v.setMaxUses(rs.wasNull() ? null : maxUses);
        v.setUsedCount(rs.getInt("used_count"));
        v.setExpiryDate(rs.getDate("expiry_date"));
        v.setActive(rs.getBoolean("is_active"));
        return v;
    }
}
