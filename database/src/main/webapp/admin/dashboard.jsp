<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Dashboard"/></jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp"><jsp:param name="activeMenu" value="dashboard"/></jsp:include>

        <div class="col-md-10 py-4">
            <h3 class="section-title mb-4">Dashboard</h3>

            <div class="row g-3 mb-4">
                <div class="col-6 col-lg-3">
                    <div class="stat-card">
                        <div class="ic" style="background:var(--success-bg);color:var(--success);">💰</div>
                        <div>
                            <div class="num"><fmt:formatNumber value="${revenueToday}" type="number" groupingUsed="true"/>đ</div>
                            <div class="label">Doanh thu hôm nay</div>
                        </div>
                    </div>
                </div>
                <div class="col-6 col-lg-3">
                    <div class="stat-card">
                        <div class="ic" style="background:var(--brand-light);color:var(--brand-dark);">🧾</div>
                        <div>
                            <div class="num">${orderCountToday}</div>
                            <div class="label">Đơn hôm nay</div>
                        </div>
                    </div>
                </div>
                <div class="col-6 col-lg-3">
                    <div class="stat-card">
                        <div class="ic" style="background:#EAF0FF;color:var(--primary,#2F5DDA);">👥</div>
                        <div>
                            <div class="num">${customerCount}</div>
                            <div class="label">Khách hàng</div>
                        </div>
                    </div>
                </div>
                <div class="col-6 col-lg-3">
                    <div class="stat-card">
                        <div class="ic" style="background:#FCF2E0;color:#9B6B00;">📦</div>
                        <div>
                            <div class="num">${productCount}</div>
                            <div class="label">Sản phẩm</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row g-3">
                <div class="col-lg-7">
                    <div class="card">
                        <h5 class="mb-1">Doanh thu 7 ngày gần nhất</h5>
                        <p class="text-muted small mb-3">Tổng cộng: <fmt:formatNumber value="${revenueTotal}" type="number" groupingUsed="true"/>đ (không tính đơn đã huỷ)</p>
                        <div style="display:flex; align-items:flex-end; gap:10px; height:180px; padding-top:10px;">
                            <c:forEach var="entry" items="${revenue7d}">
                                <c:set var="pct" value="${revenue7dMax.doubleValue() > 0 ? (entry.value.doubleValue() / revenue7dMax.doubleValue() * 100) : 0}"/>
                                <div style="flex:1; display:flex; flex-direction:column; align-items:center; height:100%; justify-content:flex-end;">
                                    <div title="<fmt:formatNumber value="${entry.value}" type="number" groupingUsed="true"/>đ"
                                         style="width:100%; max-width:36px; background:linear-gradient(180deg, var(--brand), var(--brand-dark)); border-radius:6px 6px 0 0; height:${pct}%; min-height:2px;"></div>
                                    <div class="text-muted" style="font-size:.72rem; margin-top:6px;">
                                        ${fn:substring(entry.key, 8, 10)}/${fn:substring(entry.key, 5, 7)}
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </div>

                <div class="col-lg-5">
                    <div class="card">
                        <h5 class="mb-3">🏆 Top sản phẩm bán chạy</h5>
                        <c:choose>
                            <c:when test="${empty bestSellers}">
                                <p class="text-muted small mb-0">Chưa có đơn hàng nào được đặt để tính bán chạy.</p>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="p" items="${bestSellers}" varStatus="st">
                                    <div class="d-flex align-items-center justify-content-between py-2" style="border-bottom:1px solid var(--border);">
                                        <div class="d-flex align-items-center gap-2">
                                            <span class="badge-tag badge-hot" style="min-width:22px; text-align:center;">${st.index + 1}</span>
                                            <span><c:out value="${p.productName}"/></span>
                                        </div>
                                        <strong>${p.soldCount} đã bán</strong>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>
