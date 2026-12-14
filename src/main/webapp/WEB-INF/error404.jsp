<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - Không tìm thấy trang</title>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/favicon.svg">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="d-flex align-items-center justify-content-center vh-100" style="background:var(--bg);">
    <div class="text-center">
        <div style="font-size:5rem;">🧭</div>
        <h1 class="display-3 fw-bold" style="font-family:'Sora',sans-serif;color:var(--brand);">404</h1>
        <p class="fs-5 text-muted">Trang bạn tìm không tồn tại hoặc đã bị di chuyển.</p>
        <a href="${pageContext.request.contextPath}/" class="btn btn-brand mt-2 px-4">Về trang chủ</a>
    </div>
</body>
</html>
