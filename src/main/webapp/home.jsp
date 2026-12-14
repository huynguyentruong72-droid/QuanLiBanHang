<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Trang chủ"/></jsp:include>

<div class="container py-4">

    <!-- ============ Banner / hero carousel ============ -->
    <div class="hero-banner" id="heroBanner">
        <svg class="ribbon-deco" viewBox="0 0 800 300" preserveAspectRatio="none">
            <circle cx="700" cy="60" r="140" fill="rgba(226,74,59,0.25)"/>
            <circle cx="620" cy="230" r="90" fill="rgba(255,255,255,0.05)"/>
        </svg>

        <div class="hero-slide active">
            <span class="eyebrow">Ưu đãi tuần này</span>
            <h2>Công nghệ chính hãng,<br>giá luôn tốt</h2>
            <p>Điện thoại, laptop, phụ kiện chính hãng — giao nhanh, đổi trả dễ dàng.</p>
            <a href="${pageContext.request.contextPath}/products" class="btn btn-brand">Khám phá ngay</a>
        </div>
        <div class="hero-slide">
            <span class="eyebrow">Flash Sale</span>
            <h2>Giảm đến 15%<br>cho loạt sản phẩm hot</h2>
            <p>Số lượng có hạn — nhanh tay trước khi hết ưu đãi.</p>
            <a href="#featured" class="btn btn-brand">Xem sản phẩm giảm giá</a>
        </div>
        <div class="hero-slide">
            <span class="eyebrow">Hàng mới về</span>
            <h2>Cập nhật thiết bị<br>mới nhất mỗi tuần</h2>
            <p>Luôn có lựa chọn mới nhất từ các thương hiệu bạn tin dùng.</p>
            <a href="#newest" class="btn btn-brand">Xem hàng mới</a>
        </div>

        <div class="hero-dots">
            <button class="active" data-i="0"></button>
            <button data-i="1"></button>
            <button data-i="2"></button>
        </div>
    </div>

    <!-- ============ Quick category pills ============ -->
    <div class="quick-cats">
        <a href="${pageContext.request.contextPath}/products" class="active"><span class="dot"></span>Tất cả</a>
        <c:forEach var="cat" items="${categories}">
            <a href="${pageContext.request.contextPath}/products?categoryId=${cat.categoryId}">
                <span class="dot"></span><c:out value="${cat.categoryName}"/>
            </a>
        </c:forEach>
    </div>

    <!-- ============ Flash Sale ============ -->
    <c:if test="${not empty flashSale}">
        <div class="flash-sale-band">
            <div class="flash-sale-head">
                <div class="flash-sale-title">🔥 Flash Sale</div>
                <div class="flash-countdown" id="flashCountdown">
                    Kết thúc sau
                    <span class="box" id="fsHours">00</span>:
                    <span class="box" id="fsMinutes">00</span>:
                    <span class="box" id="fsSeconds">00</span>
                </div>
            </div>
            <div class="row g-3">
                <c:forEach var="p" items="${flashSale}">
                    <div class="col-6 col-md-4 col-lg-3">
                        <div class="product-card">
                            <div class="img-wrap">
                                <div class="badges">
                                    <span class="badge-tag badge-sale">-${p.discountPercent}%</span>
                                </div>
                                <c:if test="${p.stockQuantity <= 0}"><div class="badge-outofstock">Hết hàng</div></c:if>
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
                                    <span class="product-old-price"><fmt:formatNumber value="${p.oldPrice}" type="number" groupingUsed="true"/>đ</span>
                                </div>
                                <div class="flash-progress-wrap">
                                    <div class="flash-progress-bar"><div class="flash-progress-fill" style="width:${p.soldPercent}%;"></div></div>
                                    <div class="flash-progress-label">Đã bán ${p.soldCount}</div>
                                </div>
                                <div class="card-actions mt-2">
                                    <form method="post" action="${pageContext.request.contextPath}/cart" style="flex:1;">
                                        <input type="hidden" name="action" value="add">
                                        <input type="hidden" name="productId" value="${p.productId}">
                                        <input type="hidden" name="quantity" value="1">
                                        <button type="submit" class="btn btn-brand btn-sm w-100" ${p.stockQuantity <= 0 ? 'disabled' : ''}>
                                            ${p.stockQuantity <= 0 ? 'Hết hàng' : 'Mua ngay'}
                                        </button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
        <script>
        (function () {
            // Đếm ngược tới 23:59:59 hôm nay (reset mỗi ngày) — thuần minh hoạ cho đồ án.
            function tick() {
                var now = new Date();
                var end = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 23, 59, 59);
                var diff = Math.max(0, end - now);
                var h = Math.floor(diff / 3600000);
                var m = Math.floor((diff % 3600000) / 60000);
                var s = Math.floor((diff % 60000) / 1000);
                function pad(n) { return n < 10 ? '0' + n : '' + n; }
                document.getElementById('fsHours').textContent = pad(h);
                document.getElementById('fsMinutes').textContent = pad(m);
                document.getElementById('fsSeconds').textContent = pad(s);
            }
            tick();
            setInterval(tick, 1000);
        })();
        </script>
    </c:if>

    <!-- ============ Sản phẩm nổi bật / khuyến mãi ============ -->
    <div class="section-head" id="featured">
        <h4 class="section-title"><span class="flag"></span>🔥 Sản phẩm nổi bật &amp; khuyến mãi</h4>
        <a href="${pageContext.request.contextPath}/products">Xem tất cả →</a>
    </div>
    <c:choose>
        <c:when test="${empty featured}">
            <p class="text-muted">Chưa có sản phẩm nổi bật. Vào trang quản trị để đánh dấu HOT hoặc thêm giá khuyến mãi.</p>
        </c:when>
        <c:otherwise>
            <div class="row g-3">
                <c:forEach var="p" items="${featured}">
                    <div class="col-6 col-md-4 col-lg-3">
                        <div class="product-card">
                            <div class="img-wrap">
                                <div class="badges">
                                    <c:if test="${p.hot}"><span class="badge-tag badge-hot">HOT</span></c:if>
                                    <c:if test="${p.onSale}"><span class="badge-tag badge-sale">-${p.discountPercent}%</span></c:if>
                                </div>
                                <c:if test="${p.stockQuantity <= 0}"><div class="badge-outofstock">Hết hàng</div></c:if>
                                <a href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">
                                    <img src="${fn:startsWith(p.imageUrl, 'http') ? p.imageUrl : pageContext.request.contextPath.concat('/').concat(p.imageUrl)}"
                                         alt="${p.productName}"
                                         onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
                                </a>
                            </div>
                            <div class="card-body">
                                <a class="product-name" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">${p.productName}</a>
                                <div class="rating-stars">★★★★★<span class="rating-num"><fmt:formatNumber value="${p.rating}" pattern="0.0"/></span></div>
                                <div class="price-row">
                                    <span class="product-price"><fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>đ</span>
                                    <c:if test="${p.onSale}"><span class="product-old-price"><fmt:formatNumber value="${p.oldPrice}" type="number" groupingUsed="true"/>đ</span></c:if>
                                </div>
                                <div class="card-actions">
                                    <a class="btn btn-outline-brand btn-sm" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">Chi tiết</a>
                                    <c:if test="${p.stockQuantity > 0}">
                                        <form method="post" action="${pageContext.request.contextPath}/cart" style="flex:1;">
                                            <input type="hidden" name="action" value="add">
                                            <input type="hidden" name="productId" value="${p.productId}">
                                            <input type="hidden" name="quantity" value="1">
                                            <button type="submit" class="btn btn-brand btn-sm w-100">Mua ngay</button>
                                        </form>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

    <!-- ============ Hãng nổi bật ============ -->
    <div class="section-head">
        <h4 class="section-title"><span class="flag"></span>🏷️ Hãng nổi bật</h4>
    </div>
    <div class="brand-strip">
        <a href="${pageContext.request.contextPath}/products?keyword=iPhone">Apple</a>
        <a href="${pageContext.request.contextPath}/products?keyword=Samsung">Samsung</a>
        <a href="${pageContext.request.contextPath}/products?keyword=Xiaomi">Xiaomi</a>
        <a href="${pageContext.request.contextPath}/products?keyword=Dell">Dell</a>
        <a href="${pageContext.request.contextPath}/products?keyword=OPPO">OPPO</a>
    </div>

    <div class="promo-strip">
        <div>
            <h3>Miễn phí vận chuyển toàn quốc</h3>
            <p>Cho đơn hàng từ 500.000đ — áp dụng demo trong đồ án.</p>
        </div>
        <a href="${pageContext.request.contextPath}/products" class="btn btn-brand">Mua sắm ngay</a>
    </div>

    <!-- ============ Best Seller (dữ liệu bán chạy thật từ đơn hàng) ============ -->
    <c:if test="${not empty bestSellers}">
        <div class="section-head">
            <h4 class="section-title"><span class="flag"></span>🏆 Bán chạy nhất</h4>
        </div>
        <div class="row g-3">
            <c:forEach var="p" items="${bestSellers}" varStatus="st">
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="product-card">
                        <div class="img-wrap">
                            <div class="badges"><span class="badge-tag badge-hot">#${st.index + 1}</span></div>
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
                            <div class="product-stock">Đã bán ${p.soldCount}</div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:if>

    <!-- ============ Sản phẩm mới ============ -->
    <div class="section-head" id="newest">
        <h4 class="section-title"><span class="flag"></span>🆕 Hàng mới về</h4>
        <a href="${pageContext.request.contextPath}/products">Xem tất cả →</a>
    </div>
    <div class="row g-3">
        <c:forEach var="p" items="${newest}">
            <div class="col-6 col-md-4 col-lg-3">
                <div class="product-card">
                    <div class="img-wrap">
                        <div class="badges">
                            <c:if test="${p.newArrival}"><span class="badge-tag badge-new">MỚI</span></c:if>
                        </div>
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
                            <a class="btn btn-outline-brand btn-sm w-100" href="${pageContext.request.contextPath}/product-detail?id=${p.productId}">Xem sản phẩm</a>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<script>
(function () {
    var slides = document.querySelectorAll('#heroBanner .hero-slide');
    var dots = document.querySelectorAll('#heroBanner .hero-dots button');
    var i = 0, timer;
    function show(n) {
        slides.forEach(function (s, idx) { s.classList.toggle('active', idx === n); });
        dots.forEach(function (d, idx) { d.classList.toggle('active', idx === n); });
        i = n;
    }
    function next() { show((i + 1) % slides.length); }
    function restart() { clearInterval(timer); timer = setInterval(next, 4500); }
    dots.forEach(function (d) { d.addEventListener('click', function () { show(parseInt(d.dataset.i, 10)); restart(); }); });
    restart();
})();
</script>

<jsp:include page="/common/footer.jsp"/>
