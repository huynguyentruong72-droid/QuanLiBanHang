package com.cuahang.controller;

import com.cuahang.dao.CategoryDAO;
import com.cuahang.dao.ProductDAO;
import com.cuahang.model.Category;
import com.cuahang.model.Product;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * Trang chủ: banner giới thiệu, danh mục nhanh, sản phẩm nổi bật/khuyến mãi, sản phẩm mới.
 * Trang /products (ProductListServlet) vẫn là trang danh sách/tìm kiếm đầy đủ.
 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private static final int FEATURED_LIMIT = 8;
    private static final int NEWEST_LIMIT = 4;

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Category> categories = categoryDAO.findAll();
        List<Product> featured = productDAO.findFeatured(FEATURED_LIMIT);
        List<Product> newest = productDAO.findNewest(NEWEST_LIMIT);
        List<Product> flashSale = productDAO.findFlashSale(8);
        List<Product> bestSellers = productDAO.findBestSellers(6);

        req.setAttribute("categories", categories);
        req.setAttribute("featured", featured);
        req.setAttribute("newest", newest);
        req.setAttribute("flashSale", flashSale);
        req.setAttribute("bestSellers", bestSellers);
        req.getRequestDispatcher("/home.jsp").forward(req, resp);
    }
}
