<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<footer class="site-footer">
    <div class="container">
        <div class="row g-4">
            <div class="col-6 col-md-3">
                <h6><span class="brand-word">Shop</span>Viet</h6>
                <p class="mb-0" style="max-width:220px;">Cửa hàng công nghệ trực tuyến — đồ án môn Lập trình Java nâng cao (Servlet/JSP + MySQL).</p>
            </div>
            <div class="col-6 col-md-3">
                <h6>Danh mục</h6>
                <ul>
                    <li><a href="${pageContext.request.contextPath}/products?categoryId=1">Điện thoại</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?categoryId=2">Laptop</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?categoryId=3">Phụ kiện</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?categoryId=4">Đồng hồ</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?categoryId=5">Máy tính bảng</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?categoryId=6">Tai nghe</a></li>
                </ul>
            </div>
            <div class="col-6 col-md-3">
                <h6>Hỗ trợ</h6>
                <ul>
                    <li><a href="${pageContext.request.contextPath}/tra-cuu-don-hang">Tra cứu đơn hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/chinh-sach-mua-hang">Chính sách mua hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/huong-dan-mua-hang">Hướng dẫn mua hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/tim-chi-nhanh">Tìm chi nhánh gần bạn</a></li>
                </ul>
            </div>
            <div class="col-6 col-md-3">
                <h6>Liên hệ</h6>
                <ul>
                    <li>📍 TP. Hồ Chí Minh</li>
                    <li>📞 Zalo: 0983 621 217</li>
                    <li>✉️ support@shopviet.vn (demo)</li>
                </ul>
            </div>
        </div>
        <div class="bottom-bar">
            &copy; 2026 ShopViet — Đồ án môn Lập trình Java nâng cao. Made with Servlet/JSP + MySQL.
        </div>
    </div>
</footer>

<%-- ===== Nút liên hệ nhanh nổi góc dưới phải (Zalo / Messenger) ===== --%>
<div class="floating-contacts">
    <a class="fc-btn fc-zalo" href="https://zalo.me/0983621217" target="_blank" rel="noopener" title="Chat Zalo: 0983 621 217">
        💬
    </a>
    <a class="fc-btn fc-messenger" href="https://m.me/shopviet.demo" target="_blank" rel="noopener" title="Chat Messenger">
        📩
    </a>
</div>

<%-- ===== Popup đăng ký nhận voucher (hiện sau vài giây, ghi nhớ 1 phiên bằng sessionStorage) ===== --%>
<div class="voucher-modal-backdrop" id="voucherModal">
    <div class="voucher-card">
        <button type="button" class="close-voucher" onclick="closeVoucherModal()">✕</button>
        <div class="voucher-visual">
            <div class="big-pct">-10%</div>
            <p class="mb-0 mt-2">Ưu đãi dành riêng cho thành viên mới đăng ký nhận tin</p>
        </div>
        <div class="voucher-form">
            <h5 class="mb-1">Đăng ký nhận voucher</h5>
            <p class="text-muted small mb-3">Nhập email để nhận ngay mã giảm 10% cho đơn hàng đầu tiên (demo — mã sẽ hiện ngay sau khi gửi).</p>
            <form id="voucherForm" onsubmit="return submitVoucherForm(event)">
                <div class="mb-2">
                    <input type="email" class="form-control" id="voucherEmail" placeholder="Email của bạn" required>
                </div>
                <button type="submit" class="btn btn-brand w-100">Nhận voucher ngay</button>
            </form>
            <div id="voucherResult" style="display:none;" class="alert alert-success mt-3 mb-0">
                🎉 Mã của bạn: <strong>SHOPVIET10</strong> — áp dụng ở bước thanh toán.
            </div>
        </div>
    </div>
</div>

<script>
function closeVoucherModal() {
    document.getElementById('voucherModal').classList.remove('show');
    sessionStorage.setItem('voucherModalSeen', '1');
}
function submitVoucherForm(e) {
    e.preventDefault();
    document.getElementById('voucherForm').style.display = 'none';
    document.getElementById('voucherResult').style.display = 'block';
    sessionStorage.setItem('voucherModalSeen', '1');
    return false;
}
window.addEventListener('DOMContentLoaded', function () {
    if (!sessionStorage.getItem('voucherModalSeen')) {
        setTimeout(function () {
            document.getElementById('voucherModal').classList.add('show');
        }, 4000);
    }
});
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
