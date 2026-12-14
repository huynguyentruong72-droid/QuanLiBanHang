<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="${product.productName}"/></jsp:include>

<div class="container py-4">
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/">Trang chủ</a></li>
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/products">Sản phẩm</a></li>
            <li class="breadcrumb-item active"><c:out value="${product.productName}"/></li>
        </ol>
    </nav>

    <div class="row g-4">
        <div class="col-md-5">
            <div class="img-wrap" style="border-radius:12px;overflow:hidden;border:1px solid var(--border);position:relative;">
                <div class="badges">
                    <c:if test="${product.hot}"><span class="badge-tag badge-hot">HOT</span></c:if>
                    <c:if test="${product.onSale}"><span class="badge-tag badge-sale">-${product.discountPercent}%</span></c:if>
                    <c:if test="${product.newArrival}"><span class="badge-tag badge-new">MỚI</span></c:if>
                </div>
                <img src="${fn:startsWith(product.imageUrl, 'http') ? product.imageUrl : pageContext.request.contextPath.concat('/').concat(product.imageUrl)}"
                     alt="${product.productName}" class="img-fluid" style="width:100%;aspect-ratio:1/1;object-fit:cover;"
                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
            </div>
        </div>
        <div class="col-md-7">
            <span class="badge bg-light text-dark border mb-2"><c:out value="${product.categoryName}"/></span>
            <h2><c:out value="${product.productName}"/></h2>
            <div class="rating-stars mb-2">
                ★★★★★
                <c:choose>
                    <c:when test="${reviewCount > 0}">
                        <span class="rating-num"><fmt:formatNumber value="${avgRating}" pattern="0.0"/> / 5 (${reviewCount} đánh giá)</span>
                    </c:when>
                    <c:otherwise>
                        <span class="rating-num"><fmt:formatNumber value="${product.rating}" pattern="0.0"/> / 5 (chưa có đánh giá)</span>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="price-row mb-3">
                <span class="product-price fs-3"><fmt:formatNumber value="${product.price}" type="number" groupingUsed="true"/>đ</span>
                <c:if test="${product.onSale}">
                    <span class="product-old-price fs-6"><fmt:formatNumber value="${product.oldPrice}" type="number" groupingUsed="true"/>đ</span>
                    <span class="discount-pct">-${product.discountPercent}%</span>
                </c:if>
            </div>

            <p class="text-muted"><c:out value="${product.description}"/></p>

            <p>
                <c:choose>
                    <c:when test="${product.stockQuantity > 0}">
                        <span class="text-success">✔ Còn hàng (${product.stockQuantity} sản phẩm)</span>
                    </c:when>
                    <c:otherwise>
                        <span class="text-danger">✘ Hết hàng</span>
                    </c:otherwise>
                </c:choose>
            </p>

            <c:if test="${product.stockQuantity > 0}">
                <div class="d-flex gap-2 align-items-center">
                    <form method="post" action="${pageContext.request.contextPath}/cart" class="d-flex gap-2 align-items-center m-0">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="productId" value="${product.productId}">
                        <input type="number" name="quantity" value="1" min="1" max="${product.stockQuantity}"
                               class="form-control" style="width: 100px;">
                        <button type="submit" class="btn btn-brand px-4">🛒 Thêm vào giỏ</button>
                    </form>
                    <c:if test="${not empty sessionScope.user}">
                        <form method="post" action="${pageContext.request.contextPath}/wishlist" class="m-0">
                            <input type="hidden" name="action" value="${inWishlist ? 'remove' : 'add'}">
                            <input type="hidden" name="productId" value="${product.productId}">
                            <button type="submit" class="btn ${inWishlist ? 'btn-danger' : 'btn-outline-brand'}" title="Yêu thích">
                                ${inWishlist ? '❤️' : '🤍'}
                            </button>
                        </form>
                    </c:if>
                </div>
            </c:if>

            <div class="card mt-4" style="max-width:480px;">
                <div class="card-body">
                    <h6 class="mb-2">Thông số nhanh</h6>
                    <table class="table table-sm mb-0">
                        <tr><td class="text-muted">Danh mục</td><td><c:out value="${product.categoryName}"/></td></tr>
                        <c:if test="${not empty product.brand}">
                            <tr><td class="text-muted">Hãng</td><td><c:out value="${product.brand}"/></td></tr>
                        </c:if>
                        <c:if test="${not empty product.warrantyMonths}">
                            <tr><td class="text-muted">Bảo hành</td><td>${product.warrantyMonths} tháng</td></tr>
                        </c:if>
                        <tr><td class="text-muted">Mã sản phẩm</td><td>#${product.productId}</td></tr>
                        <tr><td class="text-muted">Tình trạng</td><td>${product.stockQuantity > 0 ? 'Còn hàng' : 'Hết hàng'}</td></tr>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div class="section-head" id="reviews">
        <h4 class="section-title"><span class="flag"></span>⭐ Đánh giá sản phẩm (${reviewCount})</h4>
    </div>

    <div class="row g-4 mb-4">
        <div class="col-md-7">
            <c:choose>
                <c:when test="${empty reviews}">
                    <p class="text-muted">Chưa có đánh giá nào cho sản phẩm này.</p>
                </c:when>
                <c:otherwise>
                    <c:forEach var="r" items="${reviews}">
                        <div class="card mb-2">
                            <div class="card-body py-3">
                                <div class="d-flex justify-content-between">
                                    <strong><c:out value="${r.userName}"/></strong>
                                    <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy" var="reviewDate"/>
                                    <span class="text-muted small">${reviewDate}</span>
                                </div>
                                <div class="rating-stars mb-1">
                                    <c:forEach begin="1" end="5" var="i">${i <= r.rating ? '★' : '☆'}</c:forEach>
                                </div>
                                <p class="mb-0"><c:out value="${r.comment}"/></p>
                            </div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="col-md-5">
            <c:choose>
                <c:when test="${empty sessionScope.user}">
                    <div class="card">
                        <div class="card-body">
                            <p class="mb-2">Đăng nhập để gửi đánh giá cho sản phẩm này.</p>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-brand btn-sm">Đăng nhập</a>
                        </div>
                    </div>
                </c:when>
                <c:when test="${hasReviewed}">
                    <div class="alert alert-light border">Bạn đã đánh giá sản phẩm này rồi, cảm ơn bạn!</div>
                </c:when>
                <c:otherwise>
                    <div class="card">
                        <div class="card-body">
                            <h6 class="mb-3">Viết đánh giá của bạn</h6>
                            <form method="post" action="${pageContext.request.contextPath}/product-review">
                                <input type="hidden" name="productId" value="${product.productId}">
                                <div class="mb-2">
                                    <label class="form-label">Số sao</label>
                                    <select name="rating" class="form-select">
                                        <option value="5">★★★★★ (5 - Tuyệt vời)</option>
                                        <option value="4">★★★★☆ (4 - Tốt)</option>
                                        <option value="3">★★★☆☆ (3 - Bình thường)</option>
                                        <option value="2">★★☆☆☆ (2 - Không hài lòng)</option>
                                        <option value="1">★☆☆☆☆ (1 - Tệ)</option>
                                    </select>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Nhận xét</label>
                                    <textarea name="comment" class="form-control" rows="3" maxlength="500" placeholder="Chia sẻ cảm nhận của bạn..."></textarea>
                                </div>
                                <button type="submit" class="btn btn-brand w-100">Gửi đánh giá</button>
                            </form>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <c:if test="${not empty related}">
        <div class="section-head">
            <h4 class="section-title"><span class="flag"></span>🔗 Sản phẩm liên quan</h4>
        </div>
        <div class="row g-3">
            <c:forEach var="p" items="${related}">
                <div class="col-6 col-md-3">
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
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:if>
</div>

<jsp:include page="/common/footer.jsp"/>
