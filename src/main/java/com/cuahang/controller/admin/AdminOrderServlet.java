package com.cuahang.controller.admin;

import com.cuahang.dao.OrderDAO;
import com.cuahang.model.Order;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/orders")
public class AdminOrderServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idParam = req.getParameter("id");

        if (idParam != null) {
            // userIdToCheck = 0 -> admin được xem mọi đơn hàng
            Order order = orderDAO.findByIdWithDetails(Integer.parseInt(idParam), 0);
            if (order == null) { resp.sendRedirect(req.getContextPath() + "/admin/orders"); return; }
            req.setAttribute("order", order);
            req.getRequestDispatcher("/admin/order-detail.jsp").forward(req, resp);
            return;
        }

        List<Order> orders = orderDAO.findAll();
        req.setAttribute("orders", orders);
        req.getRequestDispatcher("/admin/orders.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String status = req.getParameter("status");
        String paymentStatus = req.getParameter("paymentStatus");
        orderDAO.updateStatus(orderId, status);
        if (paymentStatus != null) orderDAO.updatePaymentStatus(orderId, paymentStatus);
        req.getSession().setAttribute("flashMessage", "Đã cập nhật đơn hàng #" + orderId + ".");
        req.getSession().setAttribute("flashType", "success");
        resp.sendRedirect(req.getContextPath() + "/admin/orders?id=" + orderId);
    }
}
