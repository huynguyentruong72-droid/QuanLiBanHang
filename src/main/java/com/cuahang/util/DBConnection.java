package com.cuahang.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    // Giá trị mặc định cho MySQL cài trên máy (localhost:3306, user root).
    // Có thể ghi đè mà không cần sửa code, bằng biến môi trường hoặc -D khi chạy Tomcat:
    //   DB_URL / DB_USER / DB_PASSWORD   (hoặc -Ddb.url=... -Ddb.user=... -Ddb.password=...)
    private static final String URL = config("db.url", "DB_URL",
            "jdbc:mysql://localhost:3306/quanlybanhang"
            + "?useUnicode=true&characterEncoding=UTF-8"
            + "&serverTimezone=Asia/Ho_Chi_Minh"
            + "&useSSL=false&allowPublicKeyRetrieval=true");
    private static final String USER = config("db.user", "DB_USER", "root");
    private static final String PASSWORD = config("db.password", "DB_PASSWORD", "");

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Không tìm thấy MySQL JDBC Driver (mysql-connector-j)", e);
        }
    }

    private static String config(String sysProp, String envVar, String defaultValue) {
        String v = System.getProperty(sysProp);
        if (v == null) v = System.getenv(envVar);
        return v != null ? v : defaultValue;
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
