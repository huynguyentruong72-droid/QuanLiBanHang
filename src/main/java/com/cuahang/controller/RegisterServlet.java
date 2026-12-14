package com.cuahang.controller;

import com.cuahang.dao.UserDAO;
import com.cuahang.model.User;
import com.cuahang.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/auth/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String phone = req.getParameter("phone");
        String address = req.getParameter("address");

        // ----- validate server-side (không bao giờ chỉ tin JS phía client) -----
        String error = null;
        if (isBlank(fullName) || isBlank(email) || isBlank(password)) {
            error = "Vui lòng điền đầy đủ thông tin bắt buộc.";
        } else if (!email.matches("^[\\w.+-]+@[\\w-]+\\.[a-zA-Z]{2,}$")) {
            error = "Email không hợp lệ.";
        } else if (password.length() < 6) {
            error = "Mật khẩu phải có ít nhất 6 ký tự.";
        } else if (!password.equals(confirmPassword)) {
            error = "Mật khẩu xác nhận không khớp.";
        } else if (userDAO.existsByEmail(email)) {
            error = "Email này đã được đăng ký.";
        }

        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("fullName", fullName);
            req.setAttribute("email", email);
            req.setAttribute("phone", phone);
            req.setAttribute("address", address);
            req.getRequestDispatcher("/auth/register.jsp").forward(req, resp);
            return;
        }

        User user = new User();
        user.setFullName(fullName.trim());
        user.setEmail(email.trim().toLowerCase());
        user.setPassword(PasswordUtil.hash(password)); // KHÔNG BAO GIỜ lưu plain text
        user.setPhone(phone);
        user.setAddress(address);

        userDAO.register(user);

        req.setAttribute("success", "Đăng ký thành công! Vui lòng đăng nhập.");
        req.getRequestDispatcher("/auth/login.jsp").forward(req, resp);
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }
}
