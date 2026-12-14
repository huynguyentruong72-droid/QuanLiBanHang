package com.cuahang.controller.admin;

import com.cuahang.dao.CategoryDAO;
import com.cuahang.dao.ProductDAO;
import com.cuahang.model.Category;
import com.cuahang.model.Product;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

/**
 * Quản lý sản phẩm (admin). AdminFilter đảm bảo chỉ ADMIN mới vào được /admin/*.
 * GET  /admin/products               -> danh sách
 * GET  /admin/products?action=new    -> form thêm mới
 * GET  /admin/products?action=edit&id=  -> form sửa
 * POST /admin/products (action=save) -> lưu (thêm hoặc sửa, phân biệt bằng có id hay không)
 * GET  /admin/products?action=delete&id= -> xóa
 *
 * Hỗ trợ upload ảnh thật (kéo-thả / chọn file) qua field "imageFile" (multipart).
 * Nếu không chọn file, vẫn có thể nhập link ảnh thủ công qua field "imageUrl" như cũ.
 */
@WebServlet("/admin/products")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024) // giới hạn 5MB/ảnh
public class AdminProductServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "new":
                req.setAttribute("categories", categoryDAO.findAll());
                req.getRequestDispatcher("/admin/product-form.jsp").forward(req, resp);
                break;

            case "edit":
                Product p = productDAO.findById(parseId(req));
                if (p == null) { resp.sendRedirect(req.getContextPath() + "/admin/products"); return; }
                req.setAttribute("product", p);
                req.setAttribute("categories", categoryDAO.findAll());
                req.getRequestDispatcher("/admin/product-form.jsp").forward(req, resp);
                break;

            case "delete":
                productDAO.delete(parseId(req));
                req.getSession().setAttribute("flashMessage", "Đã xóa sản phẩm.");
                req.getSession().setAttribute("flashType", "success");
                resp.sendRedirect(req.getContextPath() + "/admin/products");
                break;

            default:
                List<Product> products = productDAO.findAll();
                req.setAttribute("products", products);
                req.getRequestDispatcher("/admin/products.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("productId");
        String name = req.getParameter("productName");
        String description = req.getParameter("description");
        String priceStr = req.getParameter("price");
        String stockStr = req.getParameter("stockQuantity");
        String imageUrl = req.getParameter("imageUrl");
        String categoryIdStr = req.getParameter("categoryId");
        String oldPriceStr = req.getParameter("oldPrice");
        String brand = req.getParameter("brand");
        String warrantyStr = req.getParameter("warrantyMonths");
        boolean isHot = "on".equals(req.getParameter("isHot"));

        // Validate cơ bản phía server
        if (isBlank(name) || isBlank(priceStr) || isBlank(stockStr) || isBlank(categoryIdStr)) {
            req.setAttribute("error", "Vui lòng điền đầy đủ thông tin bắt buộc.");
            req.setAttribute("categories", categoryDAO.findAll());
            req.getRequestDispatcher("/admin/product-form.jsp").forward(req, resp);
            return;
        }

        // Upload ảnh thật (nếu có chọn file) -> ưu tiên hơn link nhập tay
        String uploadedImagePath = handleImageUpload(req);

        Product p = new Product();
        try {
            if (!isBlank(idStr)) p.setProductId(Integer.parseInt(idStr));
            p.setCategoryId(Integer.parseInt(categoryIdStr));
            p.setProductName(name.trim());
            p.setDescription(description);
            p.setPrice(new BigDecimal(priceStr));
            p.setStockQuantity(Integer.parseInt(stockStr));
            if (uploadedImagePath != null) {
                p.setImageUrl(uploadedImagePath);
            } else {
                p.setImageUrl(isBlank(imageUrl) ? "assets/img/no-image.svg" : imageUrl.trim());
            }
            p.setOldPrice(isBlank(oldPriceStr) ? null : new BigDecimal(oldPriceStr));
            p.setHot(isHot);
            p.setBrand(isBlank(brand) ? null : brand.trim());
            p.setWarrantyMonths(isBlank(warrantyStr) ? null : Integer.parseInt(warrantyStr));
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Giá, số lượng hoặc số tháng bảo hành không hợp lệ.");
            req.setAttribute("categories", categoryDAO.findAll());
            req.getRequestDispatcher("/admin/product-form.jsp").forward(req, resp);
            return;
        }

        if (p.getPrice().signum() < 0 || p.getStockQuantity() < 0
                || (p.getOldPrice() != null && p.getOldPrice().signum() < 0)) {
            req.setAttribute("error", "Giá và tồn kho không được là số âm.");
            req.setAttribute("product", p);
            req.setAttribute("categories", categoryDAO.findAll());
            req.getRequestDispatcher("/admin/product-form.jsp").forward(req, resp);
            return;
        }

        boolean isNew = isBlank(idStr);
        if (isNew) {
            productDAO.insert(p);
        } else {
            productDAO.update(p);
        }

        req.getSession().setAttribute("flashMessage", isNew ? "Đã thêm sản phẩm mới." : "Đã cập nhật sản phẩm.");
        req.getSession().setAttribute("flashType", "success");
        resp.sendRedirect(req.getContextPath() + "/admin/products");
    }

    private int parseId(HttpServletRequest req) {
        try { return Integer.parseInt(req.getParameter("id")); } catch (Exception e) { return -1; }
    }

    private boolean isBlank(String s) { return s == null || s.trim().isEmpty(); }

    /**
     * Lưu file ảnh admin vừa chọn (kéo-thả / chọn file) vào thư mục
     * assets/img/products của ứng dụng ĐANG CHẠY (webapp thật trên Tomcat).
     * Trả về đường dẫn tương đối (VD: "assets/img/products/1699999999_ten-anh.jpg")
     * để lưu vào cột image_url, hoặc null nếu người dùng không chọn file nào
     * (trường hợp đó sẽ dùng link nhập tay ở ô "Link ảnh" như cũ).
     */
    private String handleImageUpload(HttpServletRequest req) throws IOException, ServletException {
        Part filePart;
        try {
            filePart = req.getPart("imageFile");
        } catch (Exception e) {
            return null; // form không phải multipart hoặc không có field này
        }
        if (filePart == null || filePart.getSize() == 0) return null;

        String submittedName = extractFileName(filePart);
        if (isBlank(submittedName)) return null;

        // Chỉ chấp nhận vài định dạng ảnh phổ biến, tránh upload file lạ
        String lower = submittedName.toLowerCase();
        if (!(lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png")
                || lower.endsWith(".webp") || lower.endsWith(".svg") || lower.endsWith(".gif"))) {
            return null;
        }

        String safeName = System.currentTimeMillis() + "_" + submittedName.replaceAll("[^a-zA-Z0-9._-]", "-");
        String realProductsDir = getServletContext().getRealPath("/assets/img/products");
        if (realProductsDir == null) return null; // môi trường không hỗ trợ getRealPath (VD: war chưa giải nén)

        Path targetDir = Paths.get(realProductsDir);
        Files.createDirectories(targetDir);
        Path targetFile = targetDir.resolve(safeName);

        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, targetFile, java.nio.file.StandardCopyOption.REPLACE_EXISTING);
        }

        return "assets/img/products/" + safeName;
    }

    private String extractFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) return null;
        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                String name = token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
                // trình duyệt cũ có thể gửi full path (VD IE) -> chỉ lấy phần tên file
                int slash = Math.max(name.lastIndexOf('/'), name.lastIndexOf('\\'));
                return slash >= 0 ? name.substring(slash + 1) : name;
            }
        }
        return null;
    }
}
