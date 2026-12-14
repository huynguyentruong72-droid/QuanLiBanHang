<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/common/header.jsp">
    <jsp:param name="pageTitle" value="Chi tiết đơn hàng"/>
</jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp">
            <jsp:param name="activeMenu" value="orders"/>
        </jsp:include>

        <div class="col-md-10 py-4" style="max-width: 760px;">
            <h3 class="section-title">Đơn hàng #${order.orderId}</h3>

            <div class="card mb-3">
                <div class="card-body">
                    <p class="mb-1"><strong>Khách hàng:</strong> <c:out value="${order.customerName}"/></p>
                    <p class="mb-1"><strong>Ngày đặt:</strong> <fmt:formatDate value="${order.orderDate}" pattern="dd/MM/yyyy HH:mm"/></p>
                    <p class="mb-1"><strong>Địa chỉ giao hàng:</strong> <c:out value="${order.shippingAddress}"/></p>
                    <p class="mb-1">
                        <strong>Thanh toán:</strong>
                        <c:choose>
                            <c:when test="${order.paymentMethod == 'QR'}">QR chuyển khoản</c:when>
                            <c:when test="${order.paymentMethod == 'MOMO'}">Ví MoMo</c:when>
                            <c:otherwise>Tiền mặt (COD)</c:otherwise>
                        </c:choose>
                        <c:choose>
                            <c:when test="${order.paymentStatus == 'PAID'}">
                                <span class="badge badge-active" style="font-size:.7rem;">Đã thanh toán</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge badge-locked" style="font-size:.7rem;">Chưa thanh toán</span>
                            </c:otherwise>
                        </c:choose>
                    </p>
                    <p class="mb-1">
                        <strong>Vận chuyển:</strong>
                        <c:choose>
                            <c:when test="${order.shippingMethod == 'EXPRESS'}">Giao nhanh</c:when>
                            <c:otherwise>Giao tiết kiệm</c:otherwise>
                        </c:choose>
                    </p>

                    <c:if test="${not empty order.estimatedDelivery}">
                        <p class="mb-1"><strong>Dự kiến giao hàng:</strong> <c:out value="${order.estimatedDelivery}"/></p>
                    </c:if>

                    <c:if test="${not empty order.voucherCode}">
                        <p class="mb-1">
                            <strong>Mã giảm giá:</strong> <c:out value="${order.voucherCode}"/>
                            (-<fmt:formatNumber value="${order.discountAmount}" type="number" groupingUsed="true"/>đ)
                        </p>
                    </c:if>

                    <c:if test="${not empty order.note}">
                        <p class="mb-3"><strong>Ghi chú:</strong> <c:out value="${order.note}"/></p>
                    </c:if>

                    <form method="post" action="<%= request.getContextPath() %>/admin/orders" class="d-flex gap-2 align-items-center flex-wrap mt-3">
                        <input type="hidden" name="orderId" value="${order.orderId}">
                        <label class="form-label mb-0">Trạng thái đơn:</label>
                        <select name="status" class="form-select" style="max-width: 220px;">
                            <option value="PENDING"<c:if test="${order.status == 'PENDING'}"> selected</c:if>>Chờ xác nhận</option>
                            <option value="CONFIRMED"<c:if test="${order.status == 'CONFIRMED'}"> selected</c:if>>Đã xác nhận</option>
                            <option value="SHIPPING"<c:if test="${order.status == 'SHIPPING'}"> selected</c:if>>Đang giao</option>
                            <option value="COMPLETED"<c:if test="${order.status == 'COMPLETED'}"> selected</c:if>>Hoàn thành</option>
                            <option value="CANCELLED"<c:if test="${order.status == 'CANCELLED'}"> selected</c:if>>Đã hủy</option>
                        </select>

                        <label class="form-label mb-0">Thanh toán:</label>
                        <select name="paymentStatus" class="form-select" style="max-width: 180px;">
                            <option value="UNPAID"<c:if test="${order.paymentStatus == 'UNPAID'}"> selected</c:if>>Chưa thanh toán</option>
                            <option value="PAID"<c:if test="${order.paymentStatus == 'PAID'}"> selected</c:if>>Đã thanh toán</option>
                        </select>

                        <button type="submit" class="btn btn-brand">Cập nhật</button>
                    </form>
                </div>
            </div>

            <div class="card">
                <div class="table-responsive">
                    <table class="table align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Sản phẩm</th>
                                <th>Đơn giá</th>
                                <th>SL</th>
                                <th>Thành tiền</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="d" items="${order.details}">
                                <tr>
                                    <td><c:out value="${d.productName}"/></td>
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
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>