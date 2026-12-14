package com.cuahang.controller.admin;

import com.cuahang.dao.CategoryDAO;
import com.cuahang.model.Category;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/categories")
public class AdminCategoryServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if (action == null) action = "list";

        if ("delete".equals(action)) {
            try {
                categoryDAO.delete(Integer.parseInt(req.getParameter("id")));
            } catch (RuntimeException e) {
                req.getSession().setAttribute("categoryError",
                        "Không thể xóa danh mục vì vẫn còn sản phẩm thuộc danh mục này.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/categories");
            return;
        }

        List<Category> categories = categoryDAO.findAll();
        req.setAttribute("categories", categories);
        req.getRequestDispatcher("/admin/categories.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("categoryId");
        String name = req.getParameter("categoryName");

        if (name == null || name.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/admin/categories");
            return;
        }

        Category c = new Category();
        c.setCategoryName(name.trim());

        if (idStr == null || idStr.trim().isEmpty()) {
            categoryDAO.insert(c);
        } else {
            c.setCategoryId(Integer.parseInt(idStr));
            categoryDAO.update(c);
        }

        resp.sendRedirect(req.getContextPath() + "/admin/categories");
    }
}
