<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Form voucher"/></jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp"><jsp:param name="activeMenu" value="vouchers"/></jsp:include>

        <div class="col-md-10 py-4">
            <h3 class="section-title mb-3">${empty voucher ? 'Thêm voucher' : 'Sửa voucher'}</h3>

            <div class="card" style="max-width: 640px;">
                <c:if test="${not empty error}">
                    <div class="alert alert-danger">${error}</div>
                </c:if>

                <form method="post" action="${pageContext.request.contextPath}/admin/vouchers">
                    <c:if test="${not empty voucher}">
                        <input type="hidden" name="voucherId" value="${voucher.voucherId}">
                    </c:if>

                    <div class="mb-3">
                        <label class="form-label">Mã voucher *</label>
                        <input type="text" name="code" class="form-control text-uppercase" required
                               value="<c:out value='${voucher.code}'/>" placeholder="VD: SALE20">
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Kiểu giảm giá *</label>
                            <select name="discountType" class="form-select">
                                <option value="PERCENT" ${voucher.discountType == 'PERCENT' || empty voucher ? 'selected' : ''}>Phần trăm (%)</option>
                                <option value="AMOUNT" ${voucher.discountType == 'AMOUNT' ? 'selected' : ''}>Số tiền cố định (đ)</option>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Giá trị giảm *</label>
                            <input type="number" step="0.01" min="0" name="discountValue" class="form-control" required
                                   value="${voucher.discountValue}" placeholder="10 (nếu %) hoặc 50000 (nếu đ)">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Đơn hàng tối thiểu (đ)</label>
                            <input type="number" step="1000" min="0" name="minOrderAmount" class="form-control" value="${voucher.minOrderAmount}">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Giảm tối đa (đ) — chỉ áp dụng nếu kiểu % </label>
                            <input type="number" step="1000" min="0" name="maxDiscountAmount" class="form-control" value="${voucher.maxDiscountAmount}" placeholder="Để trống = không giới hạn">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Số lượt dùng tối đa</label>
                            <input type="number" min="0" name="maxUses" class="form-control" value="${voucher.maxUses}" placeholder="Để trống = không giới hạn">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Ngày hết hạn</label>
                            <input type="date" name="expiryDate" class="form-control" value="${voucher.expiryDate}">
                        </div>
                    </div>

                    <div class="form-check form-switch mb-3">
                        <input class="form-check-input" type="checkbox" role="switch" id="isActive" name="isActive"
                               ${voucher.active || empty voucher ? 'checked' : ''}>
                        <label class="form-check-label" for="isActive">Đang hoạt động (bỏ tick để tạm khoá mã này)</label>
                    </div>

                    <button type="submit" class="btn btn-brand">Lưu</button>
                    <a href="${pageContext.request.contextPath}/admin/vouchers" class="btn btn-outline-secondary">Hủy</a>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
