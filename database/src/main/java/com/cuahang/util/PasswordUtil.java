package com.cuahang.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Không bao giờ lưu mật khẩu dạng plain text.
 * BCrypt tự sinh salt ngẫu nhiên cho mỗi lần hash -> an toàn trước rainbow table.
 */
public class PasswordUtil {

    public static String hash(String plainPassword) {
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt(10));
    }

    public static boolean verify(String plainPassword, String hashedPassword) {
        try {
            return BCrypt.checkpw(plainPassword, hashedPassword);
        } catch (IllegalArgumentException e) {
            // hash trong DB bị lỗi định dạng
            return false;
        }
    }
}
