<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Đơn hàng của tôi"/></jsp:include>

<div class="container py-4">
    <h3 class="section-title">📦 Đơn hàng của tôi</h3>

    <c:choose>
        <c:when test="${empty orders}">
            <div class="empty-state">
                <div class="emoji">📦</div>
                <h5>Bạn chưa có đơn hàng nào</h5>
                <p class="mb-3">Đơn hàng của bạn sẽ xuất hiện ở đây sau khi đặt mua.</p>
                <a href="${pageContext.request.contextPath}/products" class="btn btn-brand">Mua sắm ngay</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card">
                <div class="table-responsive">
                    <table class="table align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Mã đơn</th>
                                <th>Ngày đặt</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="o" items="${orders}">
                                <tr>
                                    <td>#${o.orderId}</td>
                                    <td><fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                    <td class="fw-semibold"><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/> đ</td>
                                    <td>
                                        <span class="badge-status badge-status-${o.status}">
                                            <c:choose>
                                                <c:when test="${o.status == 'PENDING'}">Chờ xác nhận</c:when>
                                                <c:when test="${o.status == 'CONFIRMED'}">Đã xác nhận</c:when>
                                                <c:when test="${o.status == 'SHIPPING'}">Đang giao</c:when>
                                                <c:when test="${o.status == 'COMPLETED'}">Hoàn thành</c:when>
                                                <c:when test="${o.status == 'CANCELLED'}">Đã hủy</c:when>
                                                <c:otherwise>${o.status}</c:otherwise>
                                            </c:choose>
                                        </span>
                                    </td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/orders/detail?id=${o.orderId}"
                                           class="btn btn-sm btn-outline-brand">Chi tiết</a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/common/footer.jsp"/>
