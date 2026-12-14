package com.cuahang.controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Gom 3 trang nội dung tĩnh (không cần DAO/DB) vào 1 servlet cho gọn:
 * - /chinh-sach-mua-hang
 * - /huong-dan-mua-hang
 * - /tim-chi-nhanh
 */
@WebServlet({"/chinh-sach-mua-hang", "/huong-dan-mua-hang", "/tim-chi-nhanh"})
public class StaticPageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        String view;
        switch (path) {
            case "/chinh-sach-mua-hang":
                view = "/static/chinh-sach.jsp";
                break;
            case "/huong-dan-mua-hang":
                view = "/static/huong-dan.jsp";
                break;
            case "/tim-chi-nhanh":
                view = "/static/chi-nhanh.jsp";
                break;
            default:
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
        }
        req.getRequestDispatcher(view).forward(req, resp);
    }
}
