package com.cuahang.controller;

import com.cuahang.dao.UserDAO;
import com.cuahang.model.User;
import com.cuahang.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/auth/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        User user = (email == null) ? null : userDAO.findByEmail(email.trim().toLowerCase());

        // So khớp bằng BCrypt.checkpw - không so sánh chuỗi trực tiếp
        if (user == null || !PasswordUtil.verify(password, user.getPassword())) {
            req.setAttribute("error", "Email hoặc mật khẩu không đúng.");
            req.setAttribute("email", email);
            req.getRequestDispatcher("/auth/login.jsp").forward(req, resp);
            return;
        }

        HttpSession session = req.getSession(true);
        session.setAttribute("user", user);
        session.setMaxInactiveInterval(30 * 60); // 30 phút

        String redirectUrl = (String) session.getAttribute("redirectAfterLogin");
        session.removeAttribute("redirectAfterLogin");

        if (redirectUrl != null) {
            resp.sendRedirect(redirectUrl);
        } else if (user.isAdmin()) {
            resp.sendRedirect(req.getContextPath() + "/admin/products");
        } else {
            resp.sendRedirect(req.getContextPath() + "/products");
        }
    }
}
