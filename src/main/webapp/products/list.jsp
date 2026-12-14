<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Sản phẩm"/></jsp:include>

<div class="container py-4">

    <c:if test="${not empty sessionScope.cartError}">
        <div class="alert alert-danger">${sessionScope.cartError}</div>
        <c:remove var="cartError" scope="session"/>
    </c:if>

    <!-- Thanh tìm kiếm & lọc -->
    <form method="get" action="${pageContext.request.contextPath}/products" class="filter-bar row g-2 mb-4">
        <div class="col-md-4">
            <input type="text" name="keyword" class="form-control" placeholder="Tìm kiếm sản phẩm..." value="${keyword}">
        </div>
        <div class="col-md-3">
            <select name="categoryId" class="form-select">
                <option value="0">Tất cả danh mục</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat.categoryId}" ${cat.categoryId == categoryId ? 'selected' : ''}>
                        ${cat.categoryName}
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="col-md-3">
            <select name="sort" class="form-select">
                <option value="newest" ${sort == 'newest' || empty sort ? 'selected' : ''}>Mới nhất</option>
                <option value="price_asc" ${sort == 'price_asc' ? 'selected' : ''}>Giá: thấp → cao</option>
                <option value="price_desc" ${sort == 'price_desc' ? 'selected' : ''}>Giá: cao → thấp</option>
                <option value="name_asc" ${sort == 'name_asc' ? 'selected' : ''}>Tên A → Z</option>
            </select>
        </div>
        <div class="col-md-2">
            <button type="submit" class="btn btn-brand w-100">Lọc</button>
        </div>
    </form>

    <h4 class="section-title mb-4">
        <span class="flag"></span>
        <c:choose>
            <c:when test="${not empty keyword}">Kết quả tìm kiếm cho "<c:out value="${keyword}"/>"</c:when>
            <c:otherwise>Tất cả sản phẩm</c:otherwise>
        </c:choose>
    </h4>

    <c:choose>
        <c:when test="${empty products}">
            <div class="empty-state">
                <div class="emoji">🔍</div>
                <h5>Không tìm thấy sản phẩm nào</h5>
                <p class="mb-0">Thử từ khóa khác hoặc bỏ bớt bộ lọc danh mục.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="row g-3">
                <c:forEach var="p" items="${products}">
                    <div class="col-6 col-md-4 col-lg-3">
                        <div class="product-card">
                            <div class="img-wrap">
                                <div class="badges">
                                    <c:if test="${p.hot}"><span class="badge-tag badge-hot">HOT</span></c:if>
                                    <c:if test="${p.onSale}"><span class="badge-tag badge-sale">-${p.discountPercent}%</span></c:if>
                                    <c:if test="${p.newArrival}"><span class="badge-tag badge-new">MỚI</span></c:if>
                                </div>
                                <c:if test="${p.stockQuantity <= 0}"><div class="badge-outofstock">Hết hàng</div></c:if>
                                <a href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">
                                    <img src="${fn:startsWith(p.imageUrl, 'http') ? p.imageUrl : pageContext.request.contextPath.concat('/').concat(p.imageUrl)}"
                                         alt="${p.productName}"
                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
                                </a>
                            </div>
                            <div class="card-body">
                                <a class="product-name" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">
                                    ${p.productName}
                                </a>
                                <div class="rating-stars">★★★★★<span class="rating-num"><fmt:formatNumber value="${p.rating}" pattern="0.0"/></span></div>
                                <div class="price-row">
                                    <span class="product-price"><fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>đ</span>
                                    <c:if test="${p.onSale}">
                                        <span class="product-old-price"><fmt:formatNumber value="${p.oldPrice}" type="number" groupingUsed="true"/>đ</span>
                                    </c:if>
                                </div>
                                <div class="product-stock ${p.stockQuantity > 0 && p.stockQuantity <= 5 ? 'low' : ''}">
                                    <c:choose>
                                        <c:when test="${p.stockQuantity > 0}">Còn ${p.stockQuantity} sản phẩm</c:when>
                                        <c:otherwise><span class="text-danger">Hết hàng</span></c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="card-actions">
                                    <a class="btn btn-outline-brand btn-sm" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">Chi tiết</a>
                                    <c:choose>
                                        <c:when test="${p.stockQuantity > 0}">
                                            <form method="post" action="${pageContext.request.contextPath}/cart" style="flex:1;">
                                                <input type="hidden" name="action" value="add">
                                                <input type="hidden" name="productId" value="${p.productId}">
                                                <input type="hidden" name="quantity" value="1">
                                                <button type="submit" class="btn btn-brand btn-sm w-100">Mua ngay</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <button class="btn btn-brand btn-sm" style="flex:1;" disabled>Hết hàng</button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <!-- Phân trang -->
            <c:if test="${totalPages > 1}">
                <nav class="mt-4">
                    <ul class="pagination justify-content-center">
                        <c:forEach begin="1" end="${totalPages}" var="pg">
                            <li class="page-item ${pg == currentPage ? 'active' : ''}">
                                <c:url var="pageUrl" value="/products">
                                    <c:param name="page" value="${pg}"/>
                                    <c:param name="keyword" value="${keyword}"/>
                                    <c:param name="categoryId" value="${categoryId}"/>
                                    <c:param name="sort" value="${sort}"/>
                                </c:url>
                                <a class="page-link" href="${pageUrl}">${pg}</a>
                            </li>
                        </c:forEach>
                    </ul>
                </nav>
            </c:if>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/common/footer.jsp"/>
