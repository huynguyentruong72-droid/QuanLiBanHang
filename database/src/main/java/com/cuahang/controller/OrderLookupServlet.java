package com.cuahang.controller;

import com.cuahang.dao.OrderDAO;
import com.cuahang.model.Order;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Tra cứu đơn hàng cho khách CHƯA đăng nhập: nhập mã đơn + số điện thoại
 * (số điện thoại được lưu kèm trong shipping_address lúc đặt hàng, xem
 * CheckoutServlet). Không dùng userId để check quyền -> chỉ đối chiếu SĐT.
 */
@WebServlet("/tra-cuu-don-hang")
public class OrderLookupServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/static/tra-cuu-don-hang.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String orderIdStr = req.getParameter("orderId");
        String phone = req.getParameter("phone");

        Order order = null;
        String error = null;
        try {
            int orderId = Integer.parseInt(orderIdStr.trim());
            Order found = orderDAO.findByIdWithDetails(orderId, -1); // -1 = bỏ qua check theo userId
            if (found == null) {
                error = "Không tìm thấy đơn hàng #" + orderId + ".";
            } else if (phone == null || found.getShippingAddress() == null
                    || !found.getShippingAddress().contains(phone.trim())) {
                error = "Số điện thoại không khớp với đơn hàng này.";
            } else {
                order = found;
            }
        } catch (NumberFormatException e) {
            error = "Mã đơn hàng không hợp lệ.";
        }

        req.setAttribute("order", order);
        req.setAttribute("error", error);
        req.getRequestDispatcher("/static/tra-cuu-don-hang.jsp").forward(req, resp);
    }
}
