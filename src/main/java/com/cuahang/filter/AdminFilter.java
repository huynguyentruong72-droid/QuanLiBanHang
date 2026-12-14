package com.cuahang.filter;

import com.cuahang.model.User;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/admin/*")
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        HttpSession session = request.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (!user.canAccessAdmin()) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền truy cập trang quản trị");
            return;
        }
        // STAFF được quản lý sản phẩm/danh mục/đơn hàng, nhưng KHÔNG được vào các khu vực
        // nhạy cảm hơn: dashboard doanh thu, quản lý voucher, hoặc xoá sản phẩm.
        String path = request.getServletPath();
        boolean sensitiveArea = path.startsWith("/admin/dashboard") || path.startsWith("/admin/vouchers");
        boolean deleteAction = "delete".equals(request.getParameter("action"));
        if (user.isStaff() && (sensitiveArea || deleteAction)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Tài khoản Nhân viên không có quyền thực hiện thao tác này (chỉ Admin).");
            return;
        }
        chain.doFilter(req, res);
    }
}
