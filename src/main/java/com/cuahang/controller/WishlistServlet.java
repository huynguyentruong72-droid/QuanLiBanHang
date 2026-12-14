package com.cuahang.controller;

import com.cuahang.dao.WishlistDAO;
import com.cuahang.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/wishlist")
public class WishlistServlet extends HttpServlet {

    private final WishlistDAO wishlistDAO = new WishlistDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        req.setAttribute("products", wishlistDAO.findByUser(user.getUserId()));
        req.getRequestDispatcher("/wishlist.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        int productId;
        try {
            productId = Integer.parseInt(req.getParameter("productId"));
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/products");
            return;
        }
        String action = req.getParameter("action");
        if ("remove".equals(action)) {
            wishlistDAO.remove(user.getUserId(), productId);
        } else {
            wishlistDAO.add(user.getUserId(), productId);
        }

        // Quay lại đúng trang vừa bấm (chi tiết sản phẩm hoặc trang wishlist)
        String redirectTo = req.getParameter("redirectTo");
        if (redirectTo != null && !redirectTo.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + redirectTo);
        } else {
            resp.sendRedirect(req.getContextPath() + "/product-detail?id=" + productId);
        }
    }
}
