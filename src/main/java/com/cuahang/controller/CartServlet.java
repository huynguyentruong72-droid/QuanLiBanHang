package com.cuahang.controller;

import com.cuahang.dao.CartDAO;
import com.cuahang.model.CartItem;
import com.cuahang.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

/**
 * Xử lý toàn bộ thao tác giỏ hàng qua action param:
 * GET  /cart              -> xem giỏ hàng
 * POST /cart?action=add   -> thêm sản phẩm
 * POST /cart?action=update-> cập nhật số lượng
 * POST /cart?action=remove-> xóa sản phẩm
 * AuthFilter đã đảm bảo user luôn tồn tại trong session khi tới được đây.
 */
@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private final CartDAO cartDAO = new CartDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        List<CartItem> items = cartDAO.findByUser(user.getUserId());

        BigDecimal total = BigDecimal.ZERO;
        for (CartItem ci : items) total = total.add(ci.getSubtotal());

        req.setAttribute("cartItems", items);
        req.setAttribute("cartTotal", total);
        req.getRequestDispatcher("/cart/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        String action = req.getParameter("action");

        try {
            if ("add".equals(action)) {
                int productId = Integer.parseInt(req.getParameter("productId"));
                int quantity = Math.max(1, parseIntOrDefault(req.getParameter("quantity"), 1));
                cartDAO.addOrIncrease(user.getUserId(), productId, quantity);
                req.getSession().setAttribute("flashMessage", "Đã thêm sản phẩm vào giỏ hàng!");
                req.getSession().setAttribute("flashType", "success");
            } else if ("update".equals(action)) {
                int cartItemId = Integer.parseInt(req.getParameter("cartItemId"));
                int quantity = Math.max(1, parseIntOrDefault(req.getParameter("quantity"), 1));
                cartDAO.updateQuantity(cartItemId, user.getUserId(), quantity);
                req.getSession().setAttribute("flashMessage", "Đã cập nhật số lượng.");
                req.getSession().setAttribute("flashType", "success");
            } else if ("remove".equals(action)) {
                int cartItemId = Integer.parseInt(req.getParameter("cartItemId"));
                cartDAO.remove(cartItemId, user.getUserId());
                req.getSession().setAttribute("flashMessage", "Đã xóa sản phẩm khỏi giỏ hàng.");
                req.getSession().setAttribute("flashType", "success");
            }
        } catch (NumberFormatException ignored) {
            // tham số không hợp lệ -> bỏ qua, quay lại giỏ hàng như cũ
        }

        resp.sendRedirect(req.getContextPath() + "/cart");
    }

    private User currentUser(HttpServletRequest req) {
        return (User) req.getSession().getAttribute("user");
    }

    private int parseIntOrDefault(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
