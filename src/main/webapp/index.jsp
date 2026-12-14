<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%--
    File này CHỦ Ý để trống gần như hoàn toàn.
    KHÔNG được gán @WebServlet("/") cho HomeServlet — pattern "/" trong Servlet spec
    là "default servlet mapping", nó sẽ nuốt luôn mọi request không khớp servlet nào
    khác, kể cả file tĩnh như /assets/css/style.css (=> mất hết CSS, đúng lỗi vừa gặp).
    Thay vào đó: HomeServlet nằm ở "/home", còn "/" được welcome-file-list trỏ vào
    trang JSP nhỏ này, và nó chỉ forward tiếp sang "/home".
--%>
<jsp:forward page="/home" />
