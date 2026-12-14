package com.cuahang.controller;

import com.cuahang.dao.OrderDAO;
import com.cuahang.model.Order;
import com.cuahang.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/orders/detail")
public class OrderDetailServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");

        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/orders/history");
            return;
        }

        // truyền user.getUserId() để DAO tự kiểm tra: không cho xem đơn hàng của người khác
        Order order = orderDAO.findByIdWithDetails(id, user.getUserId());
        if (order == null) {
            resp.sendRedirect(req.getContextPath() + "/orders/history");
            return;
        }

        req.setAttribute("order", order);
        req.getRequestDispatcher("/orders/detail.jsp").forward(req, resp);
    }
}
