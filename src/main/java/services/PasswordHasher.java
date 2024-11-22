package services;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;

public class PasswordHasher {
    private static final String ALGORITHM = "HmacSHA256";
    private static final int SALT_LENGTH = 16;
    private static final String DELIMITER = "$";
    private static final String SECRET_KEY;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    
    // Initialize the secret key from config
    static {
        SECRET_KEY = Config.getInstance().getProperty("PASSWORD_SECRET");
        if (SECRET_KEY == null || SECRET_KEY.trim().isEmpty()) {
            throw new RuntimeException("PASSWORD_SECRET not found in configuration");
        }
    }
    
    // Private constructor to prevent instantiation
    private PasswordHasher() {
        throw new UnsupportedOperationException("Utility class");
    }
    
    /**
     * Hash a password with a generated salt
     * @param password The password to hash
     * @return A string in the format "salt$hash" or null if hashing fails
     */
    public static String hashPassword(String password) {
        try {
            String salt = generateSalt();
            String hash = hashPasswordWithSalt(password, salt);
            return String.format("%s%s%s", salt, DELIMITER, hash);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
    
    /**
     * Compare a password with a stored hash
     * @param password The password to check
     * @param storedHash The stored hash in "salt$hash" format
     * @return true if the password matches, false otherwise
     */
    public static boolean verifyPassword(String password, String storedHash) {
        try {
            String[] parts = storedHash.split("\\" + DELIMITER);
            if (parts.length != 2) {
                return false;
            }
            
            String salt = parts[0];
            String hash = parts[1];
            
            String newHash = hashPasswordWithSalt(password, salt);
            return constantTimeCompare(hash, newHash);
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Hash a password with a specific salt
     */
    private static String hashPasswordWithSalt(String password, String salt) throws Exception {
        String passwordWithSalt = password + salt;
        SecretKeySpec keySpec = new SecretKeySpec(
            SECRET_KEY.getBytes(StandardCharsets.UTF_8),
            ALGORITHM
        );
        
        Mac mac = Mac.getInstance(ALGORITHM);
        mac.init(keySpec);
        
        byte[] hashedBytes = mac.doFinal(
            passwordWithSalt.getBytes(StandardCharsets.UTF_8)
        );
        
        return Base64.getEncoder().encodeToString(hashedBytes);
    }
    
    /**
     * Compare two strings in constant time to prevent timing attacks
     */
    private static boolean constantTimeCompare(String str1, String str2) {
        if (str1 == null || str2 == null || str1.length() != str2.length()) {
            return false;
        }
        
        int result = 0;
        for (int i = 0; i < str1.length(); i++) {
            result |= str1.charAt(i) ^ str2.charAt(i);
        }
        return result == 0;
    }
    
    /**
     * Generate a random salt
     */
    private static String generateSalt() {
        byte[] salt = new byte[SALT_LENGTH];
        SECURE_RANDOM.nextBytes(salt);
        return Base64.getEncoder().encodeToString(salt);
    }
}