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

@WebServlet("/products")
public class ProductListServlet extends HttpServlet {

    private static final int PAGE_SIZE = 8;

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        int categoryId = parseIntOrDefault(req.getParameter("categoryId"), 0);
        int page = parseIntOrDefault(req.getParameter("page"), 1);
        if (page < 1) page = 1;
        String sort = req.getParameter("sort");

        List<Product> products = productDAO.search(keyword, categoryId, page, PAGE_SIZE, sort);
        int totalItems = productDAO.countSearch(keyword, categoryId);
        int totalPages = (int) Math.ceil((double) totalItems / PAGE_SIZE);

        List<Category> categories = categoryDAO.findAll();

        req.setAttribute("products", products);
        req.setAttribute("categories", categories);
        req.setAttribute("keyword", keyword);
        req.setAttribute("categoryId", categoryId);
        req.setAttribute("sort", sort);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);

        req.getRequestDispatcher("/products/list.jsp").forward(req, resp);
    }

    private int parseIntOrDefault(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
