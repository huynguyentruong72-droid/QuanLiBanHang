<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Hướng dẫn mua hàng"/></jsp:include>

<div class="container py-4" style="max-width: 860px;">
    <h2 class="mb-4">🛒 Hướng dẫn mua hàng</h2>

    <div class="card">
        <div class="card-body">
            <ol class="mb-0" style="line-height: 2.1;">
                <li><strong>Tìm sản phẩm</strong> — dùng thanh tìm kiếm hoặc chọn danh mục ở menu "Sản phẩm" trên thanh điều hướng.</li>
                <li><strong>Xem chi tiết</strong> — bấm vào sản phẩm để xem mô tả, giá, tình trạng kho.</li>
                <li><strong>Thêm vào giỏ hàng</strong> — chọn số lượng rồi bấm "Thêm vào giỏ" hoặc "Mua ngay" ngay trên thẻ sản phẩm.</li>
                <li><strong>Kiểm tra giỏ hàng</strong> — vào biểu tượng 🛒 Giỏ hàng để xem lại, chỉnh số lượng hoặc xoá bớt sản phẩm.</li>
                <li><strong>Thanh toán</strong> — bấm "Đặt hàng", điền địa chỉ giao hàng, xác nhận đơn.</li>
                <li><strong>Theo dõi đơn hàng</strong> — vào mục 📦 Đơn hàng để xem trạng thái xử lý, giao hàng.</li>
            </ol>
        </div>
    </div>

    <div class="alert alert-danger mt-3 mb-0" style="background:var(--brand-light); color:var(--brand-dark); border-color:#F3D9D5;">
        💬 Cần hỗ trợ thêm? Bấm vào nút Zalo/Messenger ở góc dưới bên phải màn hình để được tư vấn nhanh.
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
