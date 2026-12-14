<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Giỏ hàng"/></jsp:include>

<div class="container py-4">
    <h3 class="section-title">🛒 Giỏ hàng của bạn</h3>

    <c:if test="${not empty sessionScope.cartError}">
        <div class="alert alert-danger">${sessionScope.cartError}</div>
        <c:remove var="cartError" scope="session"/>
    </c:if>

    <c:choose>
        <c:when test="${empty cartItems}">
            <div class="empty-state">
                <div class="emoji">🛒</div>
                <h5>Giỏ hàng của bạn đang trống</h5>
                <p class="mb-3">Chọn vài món ngon ngon rồi quay lại đây nhé.</p>
                <a href="${pageContext.request.contextPath}/products" class="btn btn-brand">Tiếp tục mua sắm</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card">
                <div class="table-responsive">
                    <table class="table align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Sản phẩm</th>
                                <th>Đơn giá</th>
                                <th style="width:140px;">Số lượng</th>
                                <th>Thành tiền</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${cartItems}">
                                <tr>
                                    <td>
                                        <div class="d-flex align-items-center gap-2">
                                            <img src="${fn:startsWith(item.imageUrl, 'http') ? item.imageUrl : pageContext.request.contextPath.concat('/').concat(item.imageUrl)}"
                                                 width="55" height="55" style="object-fit:cover; border-radius:8px;"
                                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
                                            <span><c:out value="${item.productName}"/></span>
                                        </div>
                                    </td>
                                    <td><fmt:formatNumber value="${item.price}" type="number" groupingUsed="true"/> đ</td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/cart" class="d-flex gap-1">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                            <input type="number" name="quantity" value="${item.quantity}" min="1"
                                                   max="${item.stockQuantity}" class="form-control form-control-sm" style="width:70px;">
                                            <button type="submit" class="btn btn-sm btn-outline-secondary">Cập nhật</button>
                                        </form>
                                    </td>
                                    <td class="fw-semibold">
                                        <fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true"/> đ
                                    </td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/cart">
                                            <input type="hidden" name="action" value="remove">
                                            <input type="hidden" name="cartItemId" value="${item.cartItemId}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger">Xóa</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="d-flex justify-content-end align-items-center mt-3 gap-3">
                <span class="fs-5">Tổng cộng: <strong class="product-price">
                    <fmt:formatNumber value="${cartTotal}" type="number" groupingUsed="true"/> đ
                </strong></span>
                <a href="${pageContext.request.contextPath}/orders/checkout" class="btn btn-brand px-4">Tiến hành thanh toán</a>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/common/footer.jsp"/>
