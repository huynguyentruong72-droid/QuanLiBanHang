package com.cuahang.controller;

import com.cuahang.dao.ProductDAO;
import com.cuahang.dao.ReviewDAO;
import com.cuahang.dao.WishlistDAO;
import com.cuahang.model.Product;
import com.cuahang.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/product-detail")
public class ProductDetailServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();
    private final WishlistDAO wishlistDAO = new WishlistDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/products");
            return;
        }

        Product product = productDAO.findById(id);
        if (product == null) {
            resp.sendRedirect(req.getContextPath() + "/products");
            return;
        }

        req.setAttribute("product", product);
        req.setAttribute("related", productDAO.findRelated(product.getCategoryId(), product.getProductId(), 4));

        req.setAttribute("reviews", reviewDAO.findByProduct(id));
        double avgRating = reviewDAO.getAverageRating(id);
        req.setAttribute("avgRating", avgRating);
        req.setAttribute("reviewCount", reviewDAO.countByProduct(id));

        User user = (User) req.getSession().getAttribute("user");
        if (user != null) {
            req.setAttribute("hasReviewed", reviewDAO.hasUserReviewed(id, user.getUserId()));
            req.setAttribute("inWishlist", wishlistDAO.isInWishlist(user.getUserId(), id));
        }

        req.getRequestDispatcher("/products/detail.jsp").forward(req, resp);
    }
}
