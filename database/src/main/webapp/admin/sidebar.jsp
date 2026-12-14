<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<div class="col-md-2 admin-sidebar p-0">
    <c:if test="${sessionScope.user.role == 'ADMIN'}">
        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="${param.activeMenu == 'dashboard' ? 'active' : ''}">📊 Dashboard</a>
    </c:if>
    <a href="${pageContext.request.contextPath}/admin/products"
       class="${param.activeMenu == 'products' ? 'active' : ''}">📦 Sản phẩm</a>
    <a href="${pageContext.request.contextPath}/admin/categories"
       class="${param.activeMenu == 'categories' ? 'active' : ''}">🗂️ Danh mục</a>
    <c:if test="${sessionScope.user.role == 'ADMIN'}">
        <a href="${pageContext.request.contextPath}/admin/vouchers"
           class="${param.activeMenu == 'vouchers' ? 'active' : ''}">🏷️ Voucher</a>
    </c:if>
    <a href="${pageContext.request.contextPath}/admin/orders"
       class="${param.activeMenu == 'orders' ? 'active' : ''}">🧾 Đơn hàng</a>
    <a href="${pageContext.request.contextPath}/products">← Về trang khách hàng</a>
</div>
