package com.cuahang.model;

import java.io.Serializable;
import java.math.BigDecimal;

public class Product implements Serializable {
    private int productId;
    private int categoryId;
    private String categoryName; // dùng khi JOIN để hiển thị, không có cột riêng trong bảng products
    private String productName;
    private String description;
    private BigDecimal price;
    private int stockQuantity;
    private String imageUrl;
    private BigDecimal oldPrice;   // giá trước giảm, null = không giảm giá (cột thật trong DB)
    private boolean hot;           // cờ nổi bật do admin bật/tắt (cột thật trong DB)
    private String brand;          // tên hãng (Apple, Samsung, OPPO, Nokia...) - dùng lọc/hiển thị
    private Integer warrantyMonths; // số tháng bảo hành, có thể null
    private double rating;         // ĐIỂM GIẢ ĐỊNH hiển thị cho đẹp giao diện, KHÔNG lưu DB.
                                    // Tính tạm trong ProductDAO vì hệ thống chưa có bảng đánh giá/review.
                                    // TODO (Phase 2 - xem roadmap): thêm bảng reviews và tính rating thật.

    public Product() {}

    public Product(int productId, int categoryId, String productName, String description,
                    BigDecimal price, int stockQuantity, String imageUrl) {
        this.productId = productId;
        this.categoryId = categoryId;
        this.productName = productName;
        this.description = description;
        this.price = price;
        this.stockQuantity = stockQuantity;
        this.imageUrl = imageUrl;
    }

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }

    public int getCategoryId() { return categoryId; }
    public void setCategoryId(int categoryId) { this.categoryId = categoryId; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public int getStockQuantity() { return stockQuantity; }
    public void setStockQuantity(int stockQuantity) { this.stockQuantity = stockQuantity; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public BigDecimal getOldPrice() { return oldPrice; }
    public void setOldPrice(BigDecimal oldPrice) { this.oldPrice = oldPrice; }

    public boolean isHot() { return hot; }
    public void setHot(boolean hot) { this.hot = hot; }

    public String getBrand() { return brand; }
    public void setBrand(String brand) { this.brand = brand; }

    public Integer getWarrantyMonths() { return warrantyMonths; }
    public void setWarrantyMonths(Integer warrantyMonths) { this.warrantyMonths = warrantyMonths; }

    public double getRating() { return rating; }
    public void setRating(double rating) { this.rating = rating; }

    /** true nếu đang có giá giảm (oldPrice lớn hơn giá hiện tại) -> dùng để hiện badge SALE. */
    public boolean isOnSale() {
        return oldPrice != null && oldPrice.compareTo(price) > 0;
    }

    /** % giảm giá, làm tròn, dùng để hiện "-15%" trên badge SALE. */
    public int getDiscountPercent() {
        if (!isOnSale()) return 0;
        BigDecimal diff = oldPrice.subtract(price);
        return diff.multiply(new BigDecimal(100))
                .divide(oldPrice, 0, java.math.RoundingMode.HALF_UP)
                .intValue();
    }

    /** true nếu sản phẩm được thêm trong 14 ngày gần nhất -> dùng để hiện badge NEW. */
    public boolean isNewArrival() {
        if (createdAt == null) return false;
        return createdAt.toLocalDateTime().isAfter(java.time.LocalDateTime.now().minusDays(14));
    }

    private java.sql.Timestamp createdAt;
    public java.sql.Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(java.sql.Timestamp createdAt) { this.createdAt = createdAt; }

    private int soldCount; // chỉ được nạp khi DAO trả về qua findBestSellers()/findFlashSale()
    public int getSoldCount() { return soldCount; }
    public void setSoldCount(int soldCount) { this.soldCount = soldCount; }

    /** % đã bán so với (đã bán + tồn kho hiện tại), dùng vẽ thanh tiến trình Flash Sale. Giới hạn tối thiểu 4% cho dễ nhìn. */
    public int getSoldPercent() {
        int denom = soldCount + stockQuantity;
        if (denom <= 0) return 0;
        int pct = (int) Math.round(soldCount * 100.0 / denom);
        return Math.max(pct, soldCount > 0 ? 4 : 0);
    }
}
