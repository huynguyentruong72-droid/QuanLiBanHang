package com.cuahang.controller.admin;

import com.cuahang.dao.VoucherDAO;
import com.cuahang.model.Voucher;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;

@WebServlet("/admin/vouchers")
public class AdminVoucherServlet extends HttpServlet {

    private final VoucherDAO voucherDAO = new VoucherDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            voucherDAO.delete(parseId(req));
            req.getSession().setAttribute("flashMessage", "Đã xoá voucher.");
            req.getSession().setAttribute("flashType", "success");
            resp.sendRedirect(req.getContextPath() + "/admin/vouchers");
            return;
        }
        if ("edit".equals(action)) {
            req.setAttribute("voucher", voucherDAO.findById(parseId(req)));
            req.getRequestDispatcher("/admin/voucher-form.jsp").forward(req, resp);
            return;
        }
        if ("new".equals(action)) {
            req.getRequestDispatcher("/admin/voucher-form.jsp").forward(req, resp);
            return;
        }
        req.setAttribute("vouchers", voucherDAO.findAll());
        req.getRequestDispatcher("/admin/vouchers.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("voucherId");
        String code = req.getParameter("code");
        String discountType = req.getParameter("discountType");
        String discountValueStr = req.getParameter("discountValue");
        String minOrderStr = req.getParameter("minOrderAmount");
        String maxDiscountStr = req.getParameter("maxDiscountAmount");
        String maxUsesStr = req.getParameter("maxUses");
        String expiryStr = req.getParameter("expiryDate");
        boolean active = "on".equals(req.getParameter("isActive"));

        if (isBlank(code) || isBlank(discountValueStr)) {
            req.setAttribute("error", "Vui lòng điền đầy đủ thông tin bắt buộc.");
            req.getRequestDispatcher("/admin/voucher-form.jsp").forward(req, resp);
            return;
        }

        Voucher v = new Voucher();
        try {
            if (!isBlank(idStr)) v.setVoucherId(Integer.parseInt(idStr));
            v.setCode(code.trim().toUpperCase());
            v.setDiscountType(discountType);
            v.setDiscountValue(new BigDecimal(discountValueStr));
            v.setMinOrderAmount(isBlank(minOrderStr) ? BigDecimal.ZERO : new BigDecimal(minOrderStr));
            v.setMaxDiscountAmount(isBlank(maxDiscountStr) ? null : new BigDecimal(maxDiscountStr));
            v.setMaxUses(isBlank(maxUsesStr) ? null : Integer.parseInt(maxUsesStr));
            v.setExpiryDate(isBlank(expiryStr) ? null : Date.valueOf(expiryStr));
            v.setActive(active);
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", "Dữ liệu số hoặc ngày không hợp lệ.");
            req.getRequestDispatcher("/admin/voucher-form.jsp").forward(req, resp);
            return;
        }

        boolean isNew = isBlank(idStr);
        try {
            if (isNew) voucherDAO.insert(v); else voucherDAO.update(v);
        } catch (RuntimeException e) {
            req.setAttribute("error", "Không lưu được (mã voucher có thể đã tồn tại).");
            req.setAttribute("voucher", v);
            req.getRequestDispatcher("/admin/voucher-form.jsp").forward(req, resp);
            return;
        }

        req.getSession().setAttribute("flashMessage", isNew ? "Đã thêm voucher mới." : "Đã cập nhật voucher.");
        req.getSession().setAttribute("flashType", "success");
        resp.sendRedirect(req.getContextPath() + "/admin/vouchers");
    }

    private int parseId(HttpServletRequest req) {
        try { return Integer.parseInt(req.getParameter("id")); } catch (Exception e) { return -1; }
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }
}
