<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lỗi hệ thống</title>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="d-flex align-items-center justify-content-center vh-100" style="background:var(--bg);">
    <div class="text-center" style="max-width: 600px;">
        <div style="font-size:5rem;">⚠️</div>
        <h1 class="display-3 fw-bold" style="font-family:'Sora',sans-serif;color:var(--danger);">500</h1>
        <p class="fs-5 text-muted">Đã có lỗi xảy ra phía máy chủ.</p>
        <p class="text-muted small">Kiểm tra lại kết nối MySQL (DBConnection.java) hoặc xem log console Tomcat để biết chi tiết.</p>
        <a href="${pageContext.request.contextPath}/" class="btn btn-brand mt-2 px-4">Về trang chủ</a>
    </div>
</body>
</html>
