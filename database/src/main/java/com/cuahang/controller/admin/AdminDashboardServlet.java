package com.cuahang.controller.admin;

import com.cuahang.dao.OrderDAO;
import com.cuahang.dao.ProductDAO;
import com.cuahang.dao.UserDAO;
import com.cuahang.model.Product;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;

/**
 * Dashboard admin: doanh thu, đơn hôm nay, khách hàng, sản phẩm, biểu đồ 7 ngày,
 * top sản phẩm bán chạy. Toàn bộ số liệu lấy thật từ DB, không có số nào bịa.
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final ProductDAO productDAO = new ProductDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("revenueToday", orderDAO.getRevenueToday());
        req.setAttribute("revenueTotal", orderDAO.getRevenueTotal());
        req.setAttribute("orderCountToday", orderDAO.getOrderCountToday());
        req.setAttribute("customerCount", userDAO.countByRole("USER"));
        req.setAttribute("productCount", productDAO.countAll());

        LinkedHashMap<String, java.math.BigDecimal> revenue7d = orderDAO.getRevenueLast7Days();
        req.setAttribute("revenue7d", revenue7d);
        java.math.BigDecimal max = java.math.BigDecimal.ONE;
        for (java.math.BigDecimal v : revenue7d.values()) {
            if (v.compareTo(max) > 0) max = v;
        }
        req.setAttribute("revenue7dMax", max);

        List<Product> bestSellers = productDAO.findBestSellers(5);
        req.setAttribute("bestSellers", bestSellers);

        req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);
    }
}
