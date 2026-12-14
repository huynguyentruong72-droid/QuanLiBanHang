package com.cuahang.model;

import java.io.Serializable;

public class User implements Serializable {
    private int userId;
    private String fullName;
    private String email;
    private String password; // hash BCrypt, không bao giờ lưu plain text
    private String phone;
    private String address;
    private String role; // "USER", "STAFF" hoặc "ADMIN"

    public User() {}

    public User(int userId, String fullName, String email, String password,
                String phone, String address, String role) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.password = password;
        this.phone = phone;
        this.address = address;
        this.role = role;
    }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public boolean isAdmin() { return "ADMIN".equalsIgnoreCase(role); }

    /** STAFF được vào trang quản trị nhưng KHÔNG có quyền như ADMIN đầy đủ (xem AdminFilter + các servlet admin). */
    public boolean isStaff() { return "STAFF".equalsIgnoreCase(role); }

    /** ADMIN hoặc STAFF đều được vào /admin/* (AdminFilter dùng hàm này để chặn cổng vào). */
    public boolean canAccessAdmin() { return isAdmin() || isStaff(); }
}
