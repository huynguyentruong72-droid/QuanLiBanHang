<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Sản phẩm yêu thích"/></jsp:include>

<div class="container py-4">
    <h3 class="section-title mb-4">❤️ Sản phẩm yêu thích</h3>

    <c:choose>
        <c:when test="${empty products}">
            <div class="empty-state">
                <div class="emoji">💔</div>
                <h5>Chưa có sản phẩm yêu thích nào</h5>
                <p class="mb-3">Bấm biểu tượng ❤️ trên sản phẩm bạn thích để lưu lại đây.</p>
                <a href="${pageContext.request.contextPath}/products" class="btn btn-brand">Khám phá sản phẩm</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="row g-3">
                <c:forEach var="p" items="${products}">
                    <div class="col-6 col-md-4 col-lg-3">
                        <div class="product-card">
                            <div class="img-wrap">
                                <a href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">
                                    <img src="${fn:startsWith(p.imageUrl, 'http') ? p.imageUrl : pageContext.request.contextPath.concat('/').concat(p.imageUrl)}"
                                         alt="${p.productName}"
                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
                                </a>
                            </div>
                            <div class="card-body">
                                <a class="product-name" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">${p.productName}</a>
                                <div class="price-row">
                                    <span class="product-price"><fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>đ</span>
                                </div>
                                <div class="card-actions">
                                    <a class="btn btn-outline-brand btn-sm" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">Chi tiết</a>
                                    <form method="post" action="${pageContext.request.contextPath}/wishlist" style="flex:1;">
                                        <input type="hidden" name="action" value="remove">
                                        <input type="hidden" name="productId" value="${p.productId}">
                                        <input type="hidden" name="redirectTo" value="/wishlist">
                                        <button type="submit" class="btn btn-danger btn-sm w-100">Bỏ thích</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/common/footer.jsp"/>
