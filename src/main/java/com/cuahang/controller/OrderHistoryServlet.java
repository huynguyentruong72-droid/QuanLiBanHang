package com.cuahang.controller;

import com.cuahang.dao.OrderDAO;
import com.cuahang.model.Order;
import com.cuahang.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/orders/history")
public class OrderHistoryServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        List<Order> orders = orderDAO.findByUser(user.getUserId());
        req.setAttribute("orders", orders);
        req.getRequestDispatcher("/orders/history.jsp").forward(req, resp);
    }
}
