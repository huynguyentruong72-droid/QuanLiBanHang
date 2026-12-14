package com.cuahang.controller;

import com.cuahang.dao.CartDAO;
import com.cuahang.dao.OrderDAO;
import com.cuahang.dao.VoucherDAO;
import com.cuahang.model.CartItem;
import com.cuahang.model.User;
import com.cuahang.model.Voucher;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/orders/checkout")
public class CheckoutServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final VoucherDAO voucherDAO = new VoucherDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        List<CartItem> items = cartDAO.findByUser(user.getUserId());

        if (items.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        BigDecimal subtotal = BigDecimal.ZERO;
        for (CartItem ci : items) subtotal = subtotal.add(ci.getSubtotal());

        BigDecimal discount = BigDecimal.ZERO;
        String appliedCode = (String) req.getSession().getAttribute("appliedVoucherCode");
        String voucherError = null;
        if (appliedCode != null) {
            Voucher v = voucherDAO.findByCode(appliedCode);
            voucherError = voucherDAO.validate(v, subtotal);
            if (voucherError == null) {
                discount = v.computeDiscount(subtotal);
            }
        }

        req.setAttribute("cartItems", items);
        req.setAttribute("cartTotal", subtotal);
        req.setAttribute("appliedCode", appliedCode);
        req.setAttribute("discount", discount);
        req.setAttribute("voucherError", voucherError);
        req.setAttribute("finalTotal", subtotal.subtract(discount));
        req.getRequestDispatcher("/orders/checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");

        String hoTen = req.getParameter("hoTen");
        String sdt = req.getParameter("sdt");
        String tinhThanh = req.getParameter("tinhThanh");
        String phuongXa = req.getParameter("phuongXa");
        String diaChiChiTiet = req.getParameter("diaChiChiTiet");
        String paymentMethod = req.getParameter("paymentMethod");
        String shippingMethod = req.getParameter("shippingMethod");
        String note = req.getParameter("note");
        String estimatedDelivery = req.getParameter("estimatedDelivery");

        List<CartItem> items = cartDAO.findByUser(user.getUserId());

        boolean missing = items.isEmpty() || isBlank(hoTen) || isBlank(sdt) || isBlank(tinhThanh)
                || isBlank(phuongXa) || isBlank(diaChiChiTiet);
        if (missing) {
            req.getSession().setAttribute("cartError", "Vui lòng điền đầy đủ thông tin giao hàng.");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        String shippingAddress = diaChiChiTiet.trim() + ", " + phuongXa.trim()
                + ", " + tinhThanh.trim() + " | Người nhận: " + hoTen.trim() + " - " + sdt.trim();

        BigDecimal subtotal = BigDecimal.ZERO;
        for (CartItem ci : items) subtotal = subtotal.add(ci.getSubtotal());

        BigDecimal discount = BigDecimal.ZERO;
        String appliedCode = (String) req.getSession().getAttribute("appliedVoucherCode");
        if (appliedCode != null) {
            Voucher v = voucherDAO.findByCode(appliedCode);
            if (voucherDAO.validate(v, subtotal) == null) {
                discount = v.computeDiscount(subtotal);
            } else {
                appliedCode = null; // mã không còn hợp lệ lúc đặt hàng (VD hết lượt) -> bỏ qua, không chặn đơn
            }
        }

        try {
            // toàn bộ nằm trong 1 transaction: tạo đơn, trừ kho, xóa giỏ hàng
            int orderId = orderDAO.createOrderFromCart(user.getUserId(), shippingAddress, items,
                    paymentMethod, shippingMethod, note, estimatedDelivery, appliedCode, discount);
            if (appliedCode != null) voucherDAO.incrementUsedCount(appliedCode);
            req.getSession().removeAttribute("appliedVoucherCode");
            req.getSession().setAttribute("flashMessage", "Đặt hàng thành công! Cảm ơn bạn đã mua sắm tại ShopViet.");
            req.getSession().setAttribute("flashType", "success");
            resp.sendRedirect(req.getContextPath() + "/orders/detail?id=" + orderId);
        } catch (RuntimeException e) {
            // VD: hết hàng giữa chừng -> quay lại giỏ hàng kèm thông báo lỗi
            req.getSession().setAttribute("cartError", "Đặt hàng thất bại: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }
}
