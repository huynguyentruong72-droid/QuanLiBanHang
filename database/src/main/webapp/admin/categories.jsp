<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.cuahang.model.Category" %>
<%@ page import="java.util.List" %>
<jsp:include page="/common/header.jsp"><jsp:param name="pageTitle" value="Quản lý danh mục"/></jsp:include>

<div class="container-fluid">
    <div class="row">
        <jsp:include page="/admin/sidebar.jsp"><jsp:param name="activeMenu" value="categories"/></jsp:include>

        <div class="col-md-10 py-4">
            <h3 class="section-title">Quản lý danh mục</h3>

            <%
                String categoryError = (String) session.getAttribute("categoryError");
                if (categoryError != null && !categoryError.isEmpty()) {
                    session.removeAttribute("categoryError");
            %>
                <div class="alert alert-danger"><%= categoryError %></div>
            <%
                }
                String ctx = request.getContextPath();
                @SuppressWarnings("unchecked")
                List<Category> categories = (List<Category>) request.getAttribute("categories");
            %>

            <div class="row g-4">
                <div class="col-md-5">
                    <div class="card">
                        <div class="card-body">
                            <h6>Thêm danh mục mới</h6>
                            <form method="post" action="<%= ctx %>/admin/categories" class="d-flex gap-2">
                                <input type="text" name="categoryName" class="form-control" placeholder="Tên danh mục" required>
                                <button type="submit" class="btn btn-brand">Thêm</button>
                            </form>
                        </div>
                    </div>
                </div>

                <div class="col-md-7">
                    <div class="card">
                        <div class="table-responsive">
                            <table class="table align-middle mb-0">
                                <thead class="table-light"><tr><th>Tên danh mục</th><th></th></tr></thead>
                                <tbody>
                                    <%
                                        if (categories != null) {
                                            for (Category cat : categories) {
                                                String safeName = cat.getCategoryName() == null ? "" : cat.getCategoryName().replace("\"", "&quot;");
                                    %>
                                        <tr>
                                            <td>
                                                <form method="post" action="<%= ctx %>/admin/categories" class="d-flex gap-2">
                                                    <input type="hidden" name="categoryId" value="<%= cat.getCategoryId() %>">
                                                    <input type="text" name="categoryName" class="form-control form-control-sm" value="<%= safeName %>">
                                                    <button type="submit" class="btn btn-sm btn-outline-secondary">Lưu</button>
                                                </form>
                                            </td>
                                            <td>
                                                <a href="<%= ctx %>/admin/categories?action=delete&id=<%= cat.getCategoryId() %>"
                                                   class="btn btn-sm btn-outline-danger"
                                                   onclick="return confirm('Xóa danh mục này?');">Xóa</a>
                                            </td>
                                        </tr>
                                    <%
                                            }
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/common/footer.jsp"/>