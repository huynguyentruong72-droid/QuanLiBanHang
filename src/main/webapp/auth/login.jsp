<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Đăng nhập"/></jsp:include>

<div class="container py-5" style="max-width: 420px;">
    <div class="card shadow-sm p-4">
        <h3 class="section-title text-center">Đăng nhập</h3>

        <c:if test="${not empty error}">
            <div class="alert alert-danger py-2">${error}</div>
        </c:if>
        <c:if test="${not empty success}">
            <div class="alert alert-success py-2">${success}</div>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/login">
            <div class="mb-3">
                <label class="form-label">Email</label>
                <input type="email" name="email" class="form-control" value="<c:out value='${email}'/>" required autofocus>
            </div>
            <div class="mb-3">
                <label class="form-label">Mật khẩu</label>
                <input type="password" name="password" class="form-control" required>
            </div>
            <button type="submit" class="btn btn-brand w-100">Đăng nhập</button>
        </form>

        <p class="text-center mt-3 mb-0">
            Chưa có tài khoản? <a href="${pageContext.request.contextPath}/register">Đăng ký ngay</a>
        </p>
        <p class="text-center text-muted mt-2 mb-0" style="font-size:.8rem;">
            Demo admin: admin@shop.com / admin123
        </p>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
