<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/common/header.jsp">
    <jsp:param name="pageTitle" value="Form sản phẩm"/>
</jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp">
            <jsp:param name="activeMenu" value="products"/>
        </jsp:include>

        <div class="col-md-10 py-4">
            <h3 class="section-title">
                <c:choose>
                    <c:when test="${empty product}">Thêm sản phẩm mới</c:when>
                    <c:otherwise>Sửa sản phẩm</c:otherwise>
                </c:choose>
            </h3>

            <c:if test="${not empty error}">
                <div class="alert alert-danger">${error}</div>
            </c:if>

            <div class="card" style="max-width: 640px;">
                <div class="card-body">
                    <form method="post" action="<%= request.getContextPath() %>/admin/products" enctype="multipart/form-data">
                        <c:if test="${not empty product}">
                            <input type="hidden" name="productId" value="${product.productId}">
                        </c:if>

                        <div class="mb-3">
                            <label class="form-label">Tên sản phẩm *</label>
                            <input type="text" name="productName" class="form-control" value="${product.productName}" required>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Danh mục *</label>
                                <select name="categoryId" class="form-select" required>
                                    <c:forEach var="cat" items="${categories}">
                                        <option value="${cat.categoryId}"<c:if test="${cat.categoryId == product.categoryId}"> selected</c:if>>
                                            <c:out value="${cat.categoryName}"/>
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Hãng (brand)</label>
                                <input type="text" name="brand" class="form-control" value="${product.brand}" placeholder="Apple, Samsung, OPPO, Nokia...">
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Giá bán (đ) *</label>
                                <input type="number" step="1000" min="0" name="price" class="form-control" value="${product.price}" required>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Giá cũ (đ)</label>
                                <input type="number" step="1000" min="0" name="oldPrice" class="form-control" value="${product.oldPrice}"
                                       placeholder="Để trống nếu không giảm giá">
                                <small class="text-muted">Nhập lớn hơn giá bán để hiện badge SALE.</small>
                            </div>
                            <div class="col-md-4 mb-3">
                                <label class="form-label">Tồn kho *</label>
                                <input type="number" min="0" name="stockQuantity" class="form-control" value="${product.stockQuantity}" required>
                            </div>
                        </div>

                        <div class="mb-3" style="max-width:180px;">
                            <label class="form-label">Bảo hành (tháng)</label>
                            <c:set var="warrantyVal" value="${empty product.warrantyMonths ? 12 : product.warrantyMonths}"/>
                            <input type="number" min="0" name="warrantyMonths" class="form-control" value="${warrantyVal}">
                        </div>

                        <%-- ===== Upload ảnh kiểu kéo-thả (giống Facebook) ===== --%>
                        <div class="mb-3">
                            <label class="form-label">Ảnh sản phẩm</label>
                            <div id="dropZone" class="upload-dropzone">
                                <div id="dropZoneEmpty">
                                    <div style="font-size:2rem;">📷</div>
                                    <p class="mb-1">Kéo ảnh vào đây</p>
                                    <p class="text-muted small mb-2">hoặc</p>
                                    <button type="button" class="btn btn-outline-brand btn-sm" onclick="document.getElementById('imageFileInput').click();">Chọn ảnh</button>
                                </div>
                                <div id="dropZonePreviewWrap" style="display:none;">
                                    <img id="dropZonePreview" src="" alt="preview">
                                    <div class="mt-2 d-flex gap-2 justify-content-center">
                                        <button type="button" class="btn btn-outline-brand btn-sm" onclick="document.getElementById('imageFileInput').click();">Đổi ảnh</button>
                                        <button type="button" class="btn btn-danger btn-sm" onclick="clearImagePreview();">Xóa ảnh</button>
                                    </div>
                                </div>
                            </div>
                            <input type="file" id="imageFileInput" name="imageFile" accept="image/*" style="display:none;">
                            <small class="text-muted d-block mt-2">Hoặc dán link ảnh trực tiếp (bỏ qua nếu đã chọn ảnh ở trên):</small>
                            <input type="text" name="imageUrl" id="imageUrlInput" class="form-control mt-1" value="${product.imageUrl}"
                                   placeholder="https://... hoặc assets/img/products/ten-anh.svg">
                        </div>

                        <div class="form-check form-switch mb-3">
                            <input class="form-check-input" type="checkbox" role="switch" id="isHot" name="isHot"<c:if test="${product.hot}"> checked</c:if>>
                            <label class="form-check-label" for="isHot">Đánh dấu là sản phẩm nổi bật (badge HOT ở trang chủ)</label>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Mô tả</label>
                            <textarea name="description" class="form-control" rows="4"><c:out value="${product.description}"/></textarea>
                        </div>

                        <button type="submit" class="btn btn-brand">Lưu</button>
                        <a href="<%= request.getContextPath() %>/admin/products" class="btn btn-outline-secondary">Hủy</a>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
(function () {
    var dropZone = document.getElementById('dropZone');
    var input = document.getElementById('imageFileInput');
    var empty = document.getElementById('dropZoneEmpty');
    var previewWrap = document.getElementById('dropZonePreviewWrap');
    var previewImg = document.getElementById('dropZonePreview');

    function showFile(file) {
        if (!file) return;
        var reader = new FileReader();
        reader.onload = function (e) {
            previewImg.src = e.target.result;
            empty.style.display = 'none';
            previewWrap.style.display = 'block';
        };
        reader.readAsDataURL(file);
    }

    input.addEventListener('change', function () {
        if (input.files && input.files[0]) showFile(input.files[0]);
    });

    ['dragenter', 'dragover'].forEach(function (evt) {
        dropZone.addEventListener(evt, function (e) {
            e.preventDefault();
            e.stopPropagation();
            dropZone.classList.add('dragover');
        });
    });
    ['dragleave', 'drop'].forEach(function (evt) {
        dropZone.addEventListener(evt, function (e) {
            e.preventDefault();
            e.stopPropagation();
            dropZone.classList.remove('dragover');
        });
    });
    dropZone.addEventListener('drop', function (e) {
        var files = e.dataTransfer.files;
        if (files && files[0]) {
            input.files = files;
            showFile(files[0]);
        }
    });

    window.clearImagePreview = function () {
        input.value = '';
        document.getElementById('imageUrlInput').value = '';
        previewWrap.style.display = 'none';
        empty.style.display = 'block';
    };

    var existingUrl = document.getElementById('imageUrlInput').value.trim();
    if (existingUrl) {
        var contextPath = '<%= request.getContextPath() %>';
        previewImg.src = existingUrl.indexOf('http') === 0 ? existingUrl : (contextPath + '/' + existingUrl);
        previewImg.onerror = function () {
            previewImg.src = contextPath + '/assets/img/no-image.svg';
        };
        empty.style.display = 'none';
        previewWrap.style.display = 'block';
    }
})();
</script>

<jsp:include page="/common/footer.jsp"/>