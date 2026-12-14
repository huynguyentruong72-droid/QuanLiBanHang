<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Chi tiết đơn hàng"/></jsp:include>

<div class="container py-4" style="max-width: 720px;">
    <h3 class="section-title">Đơn hàng #${order.orderId}</h3>

    <div class="d-flex justify-content-between mb-3">
        <span>Ngày đặt: <fmt:formatDate value="${order.orderDate}" pattern="dd/MM/yyyy HH:mm"/></span>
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

    <div class="card mb-3">
        <div class="card-body">
            <h6 class="text-muted">Địa chỉ giao hàng</h6>
            <p class="mb-3"><c:out value="${order.shippingAddress}"/></p>
            <div class="row g-2 small">
                <div class="col-6">
                    <span class="text-muted">Thanh toán:</span>
                    <c:choose>
                        <c:when test="${order.paymentMethod == 'QR'}">🏦 QR chuyển khoản</c:when>
                        <c:when test="${order.paymentMethod == 'MOMO'}">🟣 Ví MoMo</c:when>
                        <c:otherwise>💵 Tiền mặt (COD)</c:otherwise>
                    </c:choose>
                    <span class="badge ${order.paymentStatus == 'PAID' ? 'badge-active' : 'badge-locked'}" style="font-size:.7rem;">
                        ${order.paymentStatus == 'PAID' ? 'Đã thanh toán' : 'Chưa thanh toán'}
                    </span>
                </div>
                <div class="col-6">
                    <span class="text-muted">Vận chuyển:</span>
                    ${order.shippingMethod == 'EXPRESS' ? '⚡ Giao nhanh' : '📦 Giao tiết kiệm'}
                </div>
                <c:if test="${not empty order.estimatedDelivery}">
                    <div class="col-12"><span class="text-muted">Dự kiến giao hàng:</span> ${order.estimatedDelivery}</div>
                </c:if>
                <c:if test="${not empty order.voucherCode}">
                    <div class="col-12"><span class="text-muted">Mã giảm giá:</span> <strong>${order.voucherCode}</strong> (-<fmt:formatNumber value="${order.discountAmount}" type="number" groupingUsed="true"/>đ)</div>
                </c:if>
                <c:if test="${not empty order.note}">
                    <div class="col-12"><span class="text-muted">Ghi chú:</span> <c:out value="${order.note}"/></div>
                </c:if>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="table-responsive">
            <table class="table align-middle mb-0">
                <thead class="table-light">
                    <tr><th>Sản phẩm</th><th>Đơn giá</th><th>SL</th><th>Thành tiền</th></tr>
                </thead>
                <tbody>
                    <c:forEach var="d" items="${order.details}">
                        <tr>
                            <td>
                                <div class="d-flex align-items-center gap-2">
                                    <img src="${fn:startsWith(d.imageUrl, 'http') ? d.imageUrl : pageContext.request.contextPath.concat('/').concat(d.imageUrl)}"
                                         width="45" height="45" style="object-fit:cover;border-radius:8px;"
                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
                                    <span><c:out value="${d.productName}"/></span>
                                </div>
                            </td>
                            <td><fmt:formatNumber value="${d.unitPrice}" type="number" groupingUsed="true"/> đ</td>
                            <td>${d.quantity}</td>
                            <td class="fw-semibold"><fmt:formatNumber value="${d.subtotal}" type="number" groupingUsed="true"/> đ</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <div class="d-flex justify-content-end mt-3">
        <span class="fs-5">Tổng cộng: <strong class="product-price">
            <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/> đ
        </strong></span>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
