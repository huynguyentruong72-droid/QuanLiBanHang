<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Voucher"/></jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp"><jsp:param name="activeMenu" value="vouchers"/></jsp:include>

        <div class="col-md-10 py-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h3 class="section-title mb-0">🏷️ Mã giảm giá</h3>
                <a href="${pageContext.request.contextPath}/admin/vouchers?action=new" class="btn btn-brand">+ Thêm voucher</a>
            </div>

            <div class="card">
                <c:choose>
                    <c:when test="${empty vouchers}">
                        <p class="text-muted mb-0">Chưa có voucher nào.</p>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table align-middle">
                                <thead>
                                    <tr>
                                        <th>Mã</th><th>Kiểu giảm</th><th>Giá trị</th><th>Đơn tối thiểu</th>
                                        <th>Lượt dùng</th><th>Hết hạn</th><th>Trạng thái</th><th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="v" items="${vouchers}">
                                        <tr>
                                            <td><strong>${v.code}</strong></td>
                                            <td>${v.discountType == 'PERCENT' ? 'Phần trăm' : 'Số tiền'}</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${v.discountType == 'PERCENT'}">${v.discountValue}%</c:when>
                                                    <c:otherwise><fmt:formatNumber value="${v.discountValue}" type="number" groupingUsed="true"/>đ</c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td><fmt:formatNumber value="${v.minOrderAmount}" type="number" groupingUsed="true"/>đ</td>
                                            <td>${v.usedCount}${empty v.maxUses ? '' : ' / '.concat(v.maxUses)}</td>
                                            <td>${empty v.expiryDate ? 'Không giới hạn' : v.expiryDate}</td>
                                            <td>
                                                <span class="badge ${v.active ? 'badge-active' : 'badge-locked'}">
                                                    ${v.active ? 'Hoạt động' : 'Đã tắt'}
                                                </span>
                                            </td>
                                            <td class="text-nowrap">
                                                <a href="${pageContext.request.contextPath}/admin/vouchers?action=edit&id=${v.voucherId}" class="btn btn-sm btn-outline-brand">Sửa</a>
                                                <a href="${pageContext.request.contextPath}/admin/vouchers?action=delete&id=${v.voucherId}"
                                                   class="btn btn-sm btn-danger" onclick="return confirm('Xoá voucher này?');">Xoá</a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
