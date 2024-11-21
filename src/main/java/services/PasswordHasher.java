package services;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;

public class PasswordHasher {
	private String algorithm = "HmacSHA256";
	private String secretKey;
	private String password;
	private int saltLength;

	public PasswordHasher(String password, int saltLength, String secretKey) {
		this.password = password;
		this.secretKey = secretKey;
		this.saltLength = saltLength;
	}

	public String hashPassword() {
		String passwordWithSalt = password + generateSalt();

		try {
			SecretKeySpec keySpec = new SecretKeySpec(secretKey.getBytes(StandardCharsets.UTF_8), algorithm);
			Mac mac = Mac.getInstance(algorithm);
			mac.init(keySpec);
			byte[] hashedBytes = mac.doFinal(passwordWithSalt.getBytes(StandardCharsets.UTF_8));

			return Base64.getEncoder().encodeToString(hashedBytes);
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

	public String hashPassword(String password) {
		String passwordWithSalt = password + generateSalt();

		try {
			SecretKeySpec keySpec = new SecretKeySpec(secretKey.getBytes(StandardCharsets.UTF_8), algorithm);
			Mac mac = Mac.getInstance(algorithm);
			mac.init(keySpec);
			byte[] hashedBytes = mac.doFinal(passwordWithSalt.getBytes(StandardCharsets.UTF_8));

			return Base64.getEncoder().encodeToString(hashedBytes);
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

	public boolean comparePassword(String oldPassword, String newPassword) {
		try {
			String newPasswordHash = hashPassword(newPassword);
			// Compare the hashes securely
			return constantTimeCompare(oldPassword, newPasswordHash);
		} catch (Exception e) {
			e.printStackTrace();
			return false;
		}
	}

	// Constant-time comparison to prevent timing attacks
	private static boolean constantTimeCompare(String str1, String str2) {
		if (str1.length() != str2.length()) {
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
		byte[] salt = new byte[saltLength];
		random.nextBytes(salt);
		return Base64.getEncoder().encodeToString(salt);
	}
}
