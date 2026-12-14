<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Quản lý sản phẩm"/></jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp"><jsp:param name="activeMenu" value="products"/></jsp:include>

        <div class="col-md-10 py-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="section-title mb-0">Quản lý sản phẩm</h3>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/admin/products/export" class="btn btn-outline-brand">📊 Xuất Excel</a>
                    <a href="${pageContext.request.contextPath}/admin/products?action=new" class="btn btn-brand">+ Thêm sản phẩm</a>
                </div>
            </div>

            <div class="card">
                <div class="table-responsive">
                    <table class="table align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Ảnh</th><th>Tên sản phẩm</th><th>Danh mục</th>
                                <th>Giá</th><th>Tồn kho</th><th>Nhãn</th><th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="p" items="${products}">
                                <tr>
                                    <td>
                                        <img src="${fn:startsWith(p.imageUrl, 'http') ? p.imageUrl : pageContext.request.contextPath.concat('/').concat(p.imageUrl)}"
                                             width="45" height="45" style="object-fit:cover;border-radius:8px;"
                                             onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/assets/img/no-image.svg';">
                                    </td>
                                    <td><c:out value="${p.productName}"/></td>
                                    <td><c:out value="${p.categoryName}"/></td>
                                    <td><fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/> đ</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${p.stockQuantity == 0}"><span class="text-danger">Hết hàng</span></c:when>
                                            <c:otherwise>${p.stockQuantity}</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-nowrap">
                                        <c:if test="${p.hot}"><span class="badge-tag badge-hot">HOT</span></c:if>
                                        <c:if test="${p.onSale}"><span class="badge-tag badge-sale">SALE</span></c:if>
                                    </td>
                                    <td class="text-nowrap">
                                        <a href="${pageContext.request.contextPath}/admin/products?action=edit&id=${p.productId}"
                                           class="btn btn-sm btn-outline-secondary">Sửa</a>
                                        <c:if test="${sessionScope.user.role == 'ADMIN'}">
                                            <a href="${pageContext.request.contextPath}/admin/products?action=delete&id=${p.productId}"
                                               class="btn btn-sm btn-outline-danger"
                                               onclick="return confirm('Xóa sản phẩm này?');">Xóa</a>
                                        </c:if>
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