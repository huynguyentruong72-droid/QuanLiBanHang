package com.cuahang.controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Áp dụng / gỡ mã giảm giá ở trang checkout. Chỉ lưu MÃ vào session; số tiền
 * giảm luôn được CheckoutServlet tính lại "sống" theo giỏ hàng hiện tại mỗi
 * lần load trang, tránh lệch số nếu giỏ hàng thay đổi sau khi áp mã.
 */
@WebServlet("/voucher/apply")
public class VoucherApplyServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("remove".equals(action)) {
            req.getSession().removeAttribute("appliedVoucherCode");
        } else {
            String code = req.getParameter("voucherCode");
            if (code != null && !code.trim().isEmpty()) {
                req.getSession().setAttribute("appliedVoucherCode", code.trim().toUpperCase());
            }
        }
        resp.sendRedirect(req.getContextPath() + "/orders/checkout");
    }
}
