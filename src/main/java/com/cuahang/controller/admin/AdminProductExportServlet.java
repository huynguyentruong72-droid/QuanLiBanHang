package com.cuahang.controller.admin;

import com.cuahang.dao.ProductDAO;
import com.cuahang.model.Product;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.util.List;

/** Xuất toàn bộ danh sách sản phẩm ra file Excel (.xlsx) cho trang quản trị. */
@WebServlet("/admin/products/export")
public class AdminProductExportServlet extends HttpServlet {

    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Product> products = productDAO.findAll();

        try (XSSFWorkbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("San pham");

            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            String[] headers = {"Mã SP", "Tên sản phẩm", "Danh mục", "Hãng", "Giá bán", "Giá cũ",
                    "Tồn kho", "Bảo hành (tháng)", "Nổi bật (HOT)"};
            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            int rowIdx = 1;
            for (Product p : products) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(p.getProductId());
                row.createCell(1).setCellValue(p.getProductName());
                row.createCell(2).setCellValue(p.getCategoryName());
                row.createCell(3).setCellValue(p.getBrand() == null ? "" : p.getBrand());
                row.createCell(4).setCellValue(p.getPrice().doubleValue());
                row.createCell(5).setCellValue(p.getOldPrice() == null ? 0 : p.getOldPrice().doubleValue());
                row.createCell(6).setCellValue(p.getStockQuantity());
                row.createCell(7).setCellValue(p.getWarrantyMonths() == null ? 0 : p.getWarrantyMonths());
                row.createCell(8).setCellValue(p.isHot() ? "Có" : "Không");
            }

            for (int i = 0; i < headers.length; i++) sheet.autoSizeColumn(i);

            resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            resp.setHeader("Content-Disposition", "attachment; filename=danh-sach-san-pham.xlsx");
            try (OutputStream out = resp.getOutputStream()) {
                workbook.write(out);
            }
        }
    }
}
