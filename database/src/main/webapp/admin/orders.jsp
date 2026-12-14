<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/common/header.jsp">
    <jsp:param name="pageTitle" value="Quản lý đơn hàng"/>
</jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp">
            <jsp:param name="activeMenu" value="orders"/>
        </jsp:include>

        <div class="col-md-10 py-4">
            <h3 class="section-title">Quản lý đơn hàng</h3>

            <div class="card">
                <div class="table-responsive">
                    <table class="table align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Mã đơn</th>
                                <th>Khách hàng</th>
                                <th>Ngày đặt</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="o" items="${orders}">
                                <tr>
                                    <td>#<c:out value="${o.orderId}"/></td>
                                    <td><c:out value="${o.customerName}"/></td>
                                    <td><fmt:formatDate value="${o.orderDate}" pattern="dd/MM/yyyy HH:mm"/></td>
                                    <td class="fw-semibold">
                                        <fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/> đ
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${o.status == 'PENDING'}">
                                                <span class="badge-status badge-status-PENDING">Chờ xác nhận</span>
                                            </c:when>
                                            <c:when test="${o.status == 'CONFIRMED'}">
                                                <span class="badge-status badge-status-CONFIRMED">Đã xác nhận</span>
                                            </c:when>
                                            <c:when test="${o.status == 'SHIPPING'}">
                                                <span class="badge-status badge-status-SHIPPING">Đang giao</span>
                                            </c:when>
                                            <c:when test="${o.status == 'COMPLETED'}">
                                                <span class="badge-status badge-status-COMPLETED">Hoàn thành</span>
                                            </c:when>
                                            <c:when test="${o.status == 'CANCELLED'}">
                                                <span class="badge-status badge-status-CANCELLED">Đã hủy</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge-status"><c:out value="${o.status}"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:url var="detailUrl" value="/admin/orders">
                                            <c:param name="id" value="${o.orderId}"/>
                                        </c:url>
                                        <a href="${detailUrl}" class="btn btn-sm btn-outline-brand">Chi tiết</a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>