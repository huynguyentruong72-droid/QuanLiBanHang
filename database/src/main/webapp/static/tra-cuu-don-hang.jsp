<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Tra cứu đơn hàng"/></jsp:include>

<div class="container py-4" style="max-width: 640px;">
    <h2 class="mb-2">🔍 Tra cứu đơn hàng</h2>
    <p class="text-muted">Dành cho khách đặt hàng không cần đăng nhập tài khoản — nhập mã đơn và số điện thoại đã dùng khi đặt hàng.</p>

    <div class="card mb-4">
        <div class="card-body">
            <form method="post" action="${pageContext.request.contextPath}/tra-cuu-don-hang" class="row g-2">
                <div class="col-md-5">
                    <label class="form-label">Mã đơn hàng</label>
                    <input type="number" name="orderId" class="form-control" required placeholder="VD: 12" value="${param.orderId}">
                </div>
                <div class="col-md-5">
                    <label class="form-label">Số điện thoại</label>
                    <input type="tel" name="phone" class="form-control" required placeholder="09xxxxxxxx" value="${param.phone}">
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <button type="submit" class="btn btn-brand w-100">Tra cứu</button>
                </div>
            </form>
        </div>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:if test="${not empty order}">
        <div class="card">
            <div class="card-body">
                <div class="d-flex justify-content-between mb-2">
                    <h5 class="mb-0">Đơn hàng #${order.orderId}</h5>
                    <span class="badge-status badge-status-${order.status}">
                        <c:choose>
                            <c:when test="${order.status == 'PENDING'}">Chờ xác nhận</c:when>
                            <c:when test="${order.status == 'CONFIRMED'}">Đã xác nhận</c:when>
                            <c:when test="${order.status == 'SHIPPING'}">Đang giao</c:when>
                            <c:when test="${order.status == 'COMPLETED'}">Hoàn thành</c:when>
                            <c:when test="${order.status == 'CANCELLED'}">Đã hủy</c:when>
                            <c:otherwise>${order.status}</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <p class="text-muted small mb-3">Ngày đặt: <fmt:formatDate value="${order.orderDate}" pattern="dd/MM/yyyy HH:mm"/></p>

                <c:forEach var="d" items="${order.details}">
                    <div class="d-flex justify-content-between border-bottom py-2">
                        <span><c:out value="${d.productName}"/> x ${d.quantity}</span>
                        <span><fmt:formatNumber value="${d.unitPrice * d.quantity}" type="number" groupingUsed="true"/>đ</span>
                    </div>
                </c:forEach>

                <div class="d-flex justify-content-between pt-3">
                    <span class="fs-5">Tổng cộng</span>
                    <span class="fs-5 product-price"><fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/>đ</span>
                </div>
            </div>
        </div>
    </c:if>
</div>

<jsp:include page="/common/footer.jsp"/>
