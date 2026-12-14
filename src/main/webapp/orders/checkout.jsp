<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Thanh toán"/></jsp:include>

<div class="container py-4" style="max-width: 720px;">
    <h3 class="section-title">Xác nhận đơn hàng</h3>

    <div class="card mb-3">
        <div class="card-body">
            <c:forEach var="item" items="${cartItems}">
                <div class="d-flex justify-content-between border-bottom py-2">
                    <span><c:out value="${item.productName}"/> x ${item.quantity}</span>
                    <span class="fw-semibold"><fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true"/> đ</span>
                </div>
            </c:forEach>
            <c:if test="${not empty voucherError}">
                <div class="alert alert-danger py-2 small mb-2">${voucherError}</div>
            </c:if>
            <c:choose>
                <c:when test="${not empty appliedCode && empty voucherError}">
                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                        <span>🏷️ Mã <strong>${appliedCode}</strong> đã áp dụng</span>
                        <form method="post" action="${pageContext.request.contextPath}/voucher/apply" class="m-0">
                            <input type="hidden" name="action" value="remove">
                            <button type="submit" class="btn btn-sm btn-outline-secondary">Gỡ mã</button>
                        </form>
                    </div>
                    <div class="d-flex justify-content-between py-1 text-success">
                        <span>Giảm giá</span>
                        <span>-<fmt:formatNumber value="${discount}" type="number" groupingUsed="true"/> đ</span>
                    </div>
                </c:when>
                <c:otherwise>
                    <form method="post" action="${pageContext.request.contextPath}/voucher/apply" class="d-flex gap-2 py-2 border-bottom">
                        <input type="text" name="voucherCode" class="form-control form-control-sm" placeholder="Nhập mã giảm giá (VD: SHOPVIET10)" style="text-transform:uppercase;">
                        <button type="submit" class="btn btn-sm btn-outline-brand text-nowrap">Áp dụng</button>
                    </form>
                </c:otherwise>
            </c:choose>
            <div class="d-flex justify-content-between pt-3">
                <span class="fs-5">Tổng cộng</span>
                <span class="fs-5 product-price"><fmt:formatNumber value="${finalTotal}" type="number" groupingUsed="true"/> đ</span>
            </div>
        </div>
    </div>

    <div class="card mb-3">
        <div class="card-body">
            <h5 class="mb-3">📍 Địa chỉ giao hàng</h5>
            <form method="post" action="${pageContext.request.contextPath}/orders/checkout" id="checkoutForm">

                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label class="form-label">Họ tên người nhận *</label>
                        <input type="text" name="hoTen" class="form-control" required
                               value="<c:out value='${sessionScope.user.fullName}'/>">
                    </div>
                    <div class="col-md-6 mb-3">
                        <label class="form-label">Số điện thoại *</label>
                        <input type="tel" name="sdt" class="form-control" required pattern="[0-9]{9,11}"
                               value="<c:out value='${sessionScope.user.phone}'/>" placeholder="09xxxxxxxx">
                    </div>
                </div>

                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label class="form-label">Tỉnh/Thành *</label>
                        <select name="tinhThanh" id="tinhThanh" class="form-select" required>
                            <option value="">-- Chọn tỉnh/thành --</option>
                            <optgroup label="Thành phố trực thuộc Trung ương">
                                <option>Hà Nội</option>
                                <option selected>Hồ Chí Minh</option>
                                <option>Hải Phòng</option>
                                <option>Đà Nẵng</option>
                                <option>Cần Thơ</option>
                                <option>Huế</option>
                            </optgroup>
                            <optgroup label="Các tỉnh">
                                <option>An Giang</option>
                                <option>Bắc Ninh</option>
                                <option>Cà Mau</option>
                                <option>Cao Bằng</option>
                                <option>Đắk Lắk</option>
                                <option>Điện Biên</option>
                                <option>Đồng Nai</option>
                                <option>Đồng Tháp</option>
                                <option>Gia Lai</option>
                                <option>Hà Tĩnh</option>
                                <option>Hưng Yên</option>
                                <option>Khánh Hòa</option>
                                <option>Lai Châu</option>
                                <option>Lạng Sơn</option>
                                <option>Lào Cai</option>
                                <option>Lâm Đồng</option>
                                <option>Nghệ An</option>
                                <option>Ninh Bình</option>
                                <option>Phú Thọ</option>
                                <option>Quảng Ngãi</option>
                                <option>Quảng Ninh</option>
                                <option>Quảng Trị</option>
                                <option>Sơn La</option>
                                <option>Tây Ninh</option>
                                <option>Thái Nguyên</option>
                                <option>Thanh Hóa</option>
                                <option>Tuyên Quang</option>
                                <option>Vĩnh Long</option>
                            </optgroup>
                        </select>
                    </div>
                    <div class="col-md-6 mb-3">
                        <label class="form-label">Phường/Xã *</label>
                        <input type="text" name="phuongXa" class="form-control" required placeholder="VD: Phường Bến Nghé">
                        <small class="text-muted">Từ 1/7/2025, Việt Nam bỏ cấp Quận/Huyện, chỉ còn Tỉnh/Thành → Xã/Phường.</small>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">Địa chỉ chi tiết *</label>
                    <input type="text" name="diaChiChiTiet" class="form-control" required placeholder="Số nhà, tên đường...">
                </div>

                <div class="alert alert-light border small mb-4" id="deliveryEstimate">
                    🚚 Dự kiến giao hàng: chọn tỉnh/thành để xem thời gian giao dự kiến từ kho TP. Hồ Chí Minh.
                </div>

                <h5 class="mb-3">💳 Phương thức thanh toán</h5>
                <div class="row g-2 mb-3">
                    <div class="col-4">
                        <input type="radio" class="btn-check" name="paymentMethod" id="payCod" value="COD" checked onchange="togglePayment()">
                        <label class="btn btn-outline-brand w-100" for="payCod">💵 COD</label>
                    </div>
                    <div class="col-4">
                        <input type="radio" class="btn-check" name="paymentMethod" id="payQr" value="QR" onchange="togglePayment()">
                        <label class="btn btn-outline-brand w-100" for="payQr">🏦 QR</label>
                    </div>
                    <div class="col-4">
                        <input type="radio" class="btn-check" name="paymentMethod" id="payMomo" value="MOMO" onchange="togglePayment()">
                        <label class="btn btn-outline-brand w-100" for="payMomo">🟣 MoMo</label>
                    </div>
                </div>
                <div id="qrBox" style="display:none;" class="text-center mb-3 p-3 border rounded">
                    <img id="qrImg" src="" alt="QR thanh toán" style="width:180px;height:180px;">
                    <p class="text-muted small mt-2 mb-0">Quét mã để thanh toán <strong><fmt:formatNumber value="${finalTotal}" type="number" groupingUsed="true"/>đ</strong> (mã QR minh hoạ cho đồ án, không phải cổng thanh toán thật).</p>
                </div>

                <h5 class="mb-3">🚚 Phương thức vận chuyển</h5>
                <div class="row g-2 mb-3">
                    <div class="col-6">
                        <input type="radio" class="btn-check" name="shippingMethod" id="shipStandard" value="STANDARD" checked>
                        <label class="btn btn-outline-brand w-100" for="shipStandard">📦 Giao tiết kiệm</label>
                    </div>
                    <div class="col-6">
                        <input type="radio" class="btn-check" name="shippingMethod" id="shipExpress" value="EXPRESS">
                        <label class="btn btn-outline-brand w-100" for="shipExpress">⚡ Giao nhanh</label>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">Ghi chú (không bắt buộc)</label>
                    <input type="text" name="note" class="form-control" placeholder="VD: Vui lòng gọi trước khi giao.">
                </div>

                <button type="submit" class="btn btn-brand w-100">Đặt hàng</button>
            </form>
        </div>
    </div>
</div>

<script>
function togglePayment() {
    var isCod = document.getElementById('payCod').checked;
    document.getElementById('qrBox').style.display = isCod ? 'none' : 'block';
    if (!isCod) {
        var label = document.getElementById('payMomo').checked ? 'MoMo' : 'QR Ngan hang';
        var data = encodeURIComponent('ShopViet thanh toan ' + label + ' - So tien: ${finalTotal}d');
        document.getElementById('qrImg').src = 'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=' + data;
    }
}

// Dự kiến giao hàng tĩnh từ TP.HCM (không cần API, minh hoạ cho đồ án)
var deliveryMap = {
    "Hồ Chí Minh": "1-2 ngày", "Tây Ninh": "1-2 ngày", "Đồng Nai": "1-2 ngày",
    "Cần Thơ": "1-2 ngày", "Vĩnh Long": "1-2 ngày", "Đồng Tháp": "1-2 ngày",
    "An Giang": "1-2 ngày", "Cà Mau": "2-3 ngày",
    "Đà Nẵng": "2-3 ngày", "Khánh Hòa": "2-3 ngày", "Lâm Đồng": "2-3 ngày",
    "Gia Lai": "2-3 ngày", "Đắk Lắk": "2-3 ngày", "Quảng Ngãi": "2-3 ngày",
    "Quảng Trị": "3-4 ngày", "Huế": "2-3 ngày", "Thanh Hóa": "3-4 ngày",
    "Nghệ An": "3-4 ngày", "Hà Tĩnh": "3-4 ngày"
};
function updateEstimate() {
    var tinh = document.getElementById('tinhThanh').value;
    var box = document.getElementById('deliveryEstimate');
    if (!tinh) { box.textContent = '🚚 Dự kiến giao hàng: chọn tỉnh/thành để xem thời gian giao dự kiến từ kho TP. Hồ Chí Minh.'; return; }
    var days = deliveryMap[tinh] || "3-5 ngày";
    box.innerHTML = '🚚 Dự kiến giao hàng: <strong>TP.HCM → ' + tinh + ': ' + days + '</strong>';
    document.getElementById('estimatedDeliveryHidden') && (document.getElementById('estimatedDeliveryHidden').value = days);
}
document.getElementById('tinhThanh').addEventListener('change', updateEstimate);
</script>
<input type="hidden" name="estimatedDelivery" id="estimatedDeliveryHidden" form="checkoutForm">

<jsp:include page="/common/footer.jsp"/>
