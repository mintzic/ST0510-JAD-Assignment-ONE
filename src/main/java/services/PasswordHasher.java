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
	private final String secretKey;

	public PasswordHasher(String secretKey) {
		this.secretKey = secretKey;
	}

	public String hashPassword(String password) {
		try {
			String salt = generateSalt();

			String hash = hashPasswordWithSalt(password, salt);

			return String.format("%s%s%s", salt, DELIMITER, hash);
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

	public boolean comparePassword(String password, String storedHash) {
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

	private String hashPasswordWithSalt(String password, String salt) {
		try {
			String passwordWithSalt = password + salt;
			SecretKeySpec keySpec = new SecretKeySpec(secretKey.getBytes(StandardCharsets.UTF_8), ALGORITHM);

			Mac mac = Mac.getInstance(ALGORITHM);
			mac.init(keySpec);

			byte[] hashedBytes = mac.doFinal(passwordWithSalt.getBytes(StandardCharsets.UTF_8));

			return Base64.getEncoder().encodeToString(hashedBytes);
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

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

	private String generateSalt() {
		SecureRandom random = new SecureRandom();
		byte[] salt = new byte[SALT_LENGTH];
		random.nextBytes(salt);
		return Base64.getEncoder().encodeToString(salt);
	}
}