package com.cuahang.controller;

import com.cuahang.dao.ReviewDAO;
import com.cuahang.model.Review;
import com.cuahang.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/product-review")
public class ReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        int productId;
        int rating;
        try {
            productId = Integer.parseInt(req.getParameter("productId"));
            rating = Integer.parseInt(req.getParameter("rating"));
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/products");
            return;
        }
        String comment = req.getParameter("comment");

        if (rating < 1 || rating > 5) rating = 5;

        if (!reviewDAO.hasUserReviewed(productId, user.getUserId())) {
            Review r = new Review();
            r.setProductId(productId);
            r.setUserId(user.getUserId());
            r.setRating(rating);
            r.setComment(comment);
            reviewDAO.insert(r);
            req.getSession().setAttribute("flashMessage", "Cảm ơn bạn đã đánh giá sản phẩm!");
            req.getSession().setAttribute("flashType", "success");
        } else {
            req.getSession().setAttribute("flashMessage", "Bạn đã đánh giá sản phẩm này rồi.");
            req.getSession().setAttribute("flashType", "error");
        }

        resp.sendRedirect(req.getContextPath() + "/product-detail?id=" + productId + "#reviews");
    }
}
