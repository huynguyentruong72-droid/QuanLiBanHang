package com.cuahang.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import java.io.IOException;

/**
 * Bộ lọc mã hóa UTF-8 áp dụng cho MỌI request/response của toàn ứng dụng.
 *
 * Đây là lớp sửa lỗi gốc cho "Lỗi font UTF-8": theo mặc định, Tomcat đọc dữ liệu
 * POST (form đăng nhập, đăng ký, thêm sản phẩm, checkout...) bằng ISO-8859-1 nếu
 * không được yêu cầu cụ thể, khiến các trường tiếng Việt (họ tên, địa chỉ, tên
 * sản phẩm...) bị hỏng font ngay từ lúc request.getParameter() được gọi trong
 * Servlet — dù JSP hiển thị ra có contentType UTF-8 thì dữ liệu đã hỏng từ trước.
 *
 * Đặt urlPatterns="/*" và có mặt sớm nhất trong filter chain (không có filter
 * nào khác cần chạy trước nó) để đảm bảo setCharacterEncoding được gọi
 * TRƯỚC bất kỳ lệnh gọi getParameter() nào.
 */
@WebFilter(urlPatterns = "/*")
public class EncodingFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        chain.doFilter(request, response);
    }
}
