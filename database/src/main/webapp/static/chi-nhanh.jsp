<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Tìm chi nhánh gần bạn"/></jsp:include>

<div class="container py-4" style="max-width: 720px;">
    <h2 class="mb-2">📍 Tìm chi nhánh gần bạn</h2>
    <p class="text-muted">Cho phép trình duyệt truy cập vị trí để xem chi nhánh ShopViet nào gần bạn nhất.</p>

    <button id="locateBtn" class="btn btn-brand mb-4">📡 Dùng vị trí của tôi</button>
    <div id="locateStatus" class="text-muted small mb-3"></div>

    <div id="storeList"></div>
</div>

<script>
// Danh sách chi nhánh demo (toạ độ thật ở TP.HCM, chỉ dùng minh hoạ cho đồ án)
var stores = [
    { name: "ShopViet Quận 1",       address: "123 Nguyễn Huệ, Quận 1, TP.HCM",         lat: 10.7745, lng: 106.7032 },
    { name: "ShopViet Quận 3",       address: "45 Võ Văn Tần, Quận 3, TP.HCM",          lat: 10.7794, lng: 106.6885 },
    { name: "ShopViet Bình Thạnh",   address: "88 Xô Viết Nghệ Tĩnh, Bình Thạnh, TP.HCM", lat: 10.8010, lng: 106.7109 },
    { name: "ShopViet Thủ Đức",      address: "12 Võ Văn Ngân, TP. Thủ Đức, TP.HCM",     lat: 10.8494, lng: 106.7717 },
    { name: "ShopViet Tân Bình",     address: "234 Cộng Hoà, Tân Bình, TP.HCM",          lat: 10.8010, lng: 106.6528 }
];

function haversineKm(lat1, lng1, lat2, lng2) {
    function toRad(d) { return d * Math.PI / 180; }
    var R = 6371;
    var dLat = toRad(lat2 - lat1);
    var dLng = toRad(lng2 - lng1);
    var a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
            Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
            Math.sin(dLng / 2) * Math.sin(dLng / 2);
    var c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
}

function renderStores(list) {
    var html = '';
    list.forEach(function (s, idx) {
        var distHtml = (s.dist !== undefined)
            ? '<span class="store-dist">' + s.dist.toFixed(1) + ' km</span>'
            : '';
        html += '<div class="store-item' + (idx === 0 && s.dist !== undefined ? ' nearest' : '') + '">' +
                    '<div>' +
                        '<strong>' + s.name + '</strong>' +
                        (idx === 0 && s.dist !== undefined ? ' <span class="badge-tag badge-hot" style="font-size:.6rem;">GẦN NHẤT</span>' : '') +
                        '<div class="text-muted small">' + s.address + '</div>' +
                    '</div>' +
                    distHtml +
                '</div>';
    });
    document.getElementById('storeList').innerHTML = html;
}

// Hiện danh sách mặc định (chưa có vị trí) khi tải trang
renderStores(stores);

document.getElementById('locateBtn').addEventListener('click', function () {
    var statusEl = document.getElementById('locateStatus');
    if (!navigator.geolocation) {
        statusEl.textContent = 'Trình duyệt của bạn không hỗ trợ định vị.';
        return;
    }
    statusEl.textContent = 'Đang xác định vị trí...';
    navigator.geolocation.getCurrentPosition(function (pos) {
        var userLat = pos.coords.latitude;
        var userLng = pos.coords.longitude;
        var withDist = stores.map(function (s) {
            return Object.assign({}, s, { dist: haversineKm(userLat, userLng, s.lat, s.lng) });
        });
        withDist.sort(function (a, b) { return a.dist - b.dist; });
        statusEl.textContent = 'Đã tìm thấy vị trí của bạn — sắp xếp theo khoảng cách gần nhất.';
        renderStores(withDist);
    }, function (err) {
        statusEl.textContent = 'Không lấy được vị trí (bạn có thể đã từ chối quyền truy cập). Vui lòng cho phép định vị và thử lại.';
    });
});
</script>

<jsp:include page="/common/footer.jsp"/>
