<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:if test="${not empty param.pageTitle}">${param.pageTitle} - </c:if>ShopViet</title>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body>

<div class="marquee-bar">
    <div class="marquee-track">
        <span>🏷️ Sản phẩm Chính hãng <span class="sep">•</span> Xuất VAT đầy đủ</span>
        <span>🚚 Giao nhanh <span class="sep">•</span> Miễn phí cho đơn từ 300k</span>
        <span>♻️ Thu cũ giá ngon <span class="sep">•</span> Lên đời tiết kiệm</span>
        <span>🏷️ Sản phẩm Chính hãng <span class="sep">•</span> Xuất VAT đầy đủ</span>
        <span>🚚 Giao nhanh <span class="sep">•</span> Miễn phí cho đơn từ 300k</span>
        <span>♻️ Thu cũ giá ngon <span class="sep">•</span> Lên đời tiết kiệm</span>
    </div>
</div>

<nav class="navbar navbar-expand-lg sticky-top">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/">
            <span class="brand-mark">SV</span> ShopViet
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navMenu">
            <ul class="navbar-nav me-auto ms-3">
                <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/">Trang chủ</a></li>

                <li class="nav-item mega-menu-wrap" tabindex="0">
                    <a class="nav-link" href="${pageContext.request.contextPath}/products">Sản phẩm ▾</a>
                    <div class="mega-menu-panel">
                        <div class="mega-menu-col">
                            <h6>Điện thoại</h6>
                            <a href="${pageContext.request.contextPath}/products?keyword=iPhone">iPhone</a>
                            <a href="${pageContext.request.contextPath}/products?keyword=Samsung">Samsung</a>
                            <a href="${pageContext.request.contextPath}/products?keyword=OPPO">OPPO</a>
                            <a href="${pageContext.request.contextPath}/products?keyword=Xiaomi">Xiaomi</a>
                            <a href="${pageContext.request.contextPath}/products?keyword=Nokia">Nokia</a>
                        </div>
                        <div class="mega-menu-col">
                            <h6>Máy tính bảng</h6>
                            <a href="${pageContext.request.contextPath}/products?keyword=iPad">iPad</a>
                            <a href="${pageContext.request.contextPath}/products?keyword=Galaxy+Tab">Galaxy Tab</a>
                            <a href="${pageContext.request.contextPath}/products?categoryId=5">Xem tất cả</a>
                        </div>
                        <div class="mega-menu-col">
                            <h6>Tai nghe</h6>
                            <a href="${pageContext.request.contextPath}/products?keyword=AirPods">AirPods</a>
                            <a href="${pageContext.request.contextPath}/products?keyword=Galaxy+Buds">Galaxy Buds</a>
                            <a href="${pageContext.request.contextPath}/products?categoryId=6">Xem tất cả</a>
                        </div>
                        <div class="mega-menu-col">
                            <h6>Khác</h6>
                            <a href="${pageContext.request.contextPath}/products?categoryId=2">Laptop</a>
                            <a href="${pageContext.request.contextPath}/products?categoryId=3">Phụ kiện</a>
                            <a href="${pageContext.request.contextPath}/products?categoryId=4">Đồng hồ</a>
                        </div>
                    </div>
                </li>
            </ul>
            <ul class="navbar-nav align-items-lg-center">
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <c:if test="${sessionScope.user.role == 'ADMIN'}">
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">⚙️ Trang quản trị</a>
                            </li>
                        </c:if>
                        <c:if test="${sessionScope.user.role == 'STAFF'}">
                            <li class="nav-item">
                                <a class="nav-link" href="${pageContext.request.contextPath}/admin/products">⚙️ Trang quản trị</a>
                            </li>
                        </c:if>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/wishlist">❤️ Yêu thích</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/cart">🛒 Giỏ hàng</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/orders/history">📦 Đơn hàng</a>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#" data-bs-toggle="dropdown">
                                👤 ${sessionScope.user.fullName}
                            </a>
                            <ul class="dropdown-menu dropdown-menu-end">
                                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/logout">Đăng xuất</a></li>
                            </ul>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/login">Đăng nhập</a></li>
                        <li class="nav-item">
                            <a class="btn btn-brand btn-sm ms-2" href="${pageContext.request.contextPath}/register">Đăng ký</a>
                        </li>
                    </c:otherwise>
                </c:choose>
            </ul>
        </div>
    </div>
</nav>

<%-- ===== Toast thông báo (flash message) dùng chung toàn site =====
     Servlet nào muốn hiện toast chỉ cần set 2 session attribute rồi redirect:
       session.setAttribute("flashMessage", "Đã thêm vào giỏ hàng!");
       session.setAttribute("flashType", "success");   // hoặc "error"
     Toast tự hiện 1 lần rồi bị xóa khỏi session ngay bên dưới. --%>
<c:if test="${not empty sessionScope.flashMessage}">
    <div id="flash-toast" class="type-${empty sessionScope.flashType ? 'success' : sessionScope.flashType}">
        <span>${sessionScope.flashMessage}</span>
        <button type="button" class="close-toast" onclick="document.getElementById('flash-toast').classList.remove('show')">✕</button>
    </div>
    <script>
        window.addEventListener('DOMContentLoaded', function () {
            var t = document.getElementById('flash-toast');
            requestAnimationFrame(function(){ t.classList.add('show'); });
            setTimeout(function(){ t.classList.remove('show'); }, 3500);
        });
    </script>
    <c:remove var="flashMessage" scope="session"/>
    <c:remove var="flashType" scope="session"/>
</c:if>
