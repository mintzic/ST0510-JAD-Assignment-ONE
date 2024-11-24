package services;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

public class ImageUploadService {
	private static final Config config = Config.getInstance();
	private static final String IMGUR_CLIENT_ID = config.getProperty("IMGUR_CLIENT_ID");
	private static final String IMGUR_API_URL = "https://api.imgur.com/3/image";
	private static final HttpClient client = HttpClient.newHttpClient();

	public static UploadResponse uploadImage(byte[] imageData) throws Exception {
		// Encode image data to Base64
		String base64Image = Base64.getEncoder().encodeToString(imageData);
		String postData = "image=" + java.net.URLEncoder.encode(base64Image, StandardCharsets.UTF_8);

		// Build the request
		HttpRequest request = HttpRequest.newBuilder().uri(URI.create(IMGUR_API_URL))
				.header("Authorization", "Client-ID " + IMGUR_CLIENT_ID)
				.header("Content-Type", "application/x-www-form-urlencoded")
				.POST(HttpRequest.BodyPublishers.ofString(postData)).build();

		// Send the request
		HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());

		// Check response status code
		if (response.statusCode() != 200) {
			throw new Exception("Failed to upload image. HTTP Response Code: " + response.statusCode());
		}

		// Parse response manually
		String jsonResponse = response.body();
		String imageUrl = extractValue(jsonResponse, "link");
		String deleteHash = extractValue(jsonResponse, "deletehash");

		if (imageUrl == null || deleteHash == null) {
			throw new Exception("Failed to parse image URL or delete hash from response.");
		}

		return new UploadResponse(imageUrl.replace("\\/", "/"), deleteHash);
	}

	public static boolean deleteImage(String deleteHash) throws Exception {
		if (deleteHash == null || deleteHash.isEmpty()) {
			throw new Exception("Delete hash is required");
		}

		// Build the delete request
		HttpRequest request = HttpRequest.newBuilder().uri(URI.create(IMGUR_API_URL + "/" + deleteHash))
				.header("Authorization", "Client-ID " + IMGUR_CLIENT_ID).DELETE().build();

		// Send the request
		HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());

		// Return true if successful (2xx status code)
		return response.statusCode() >= 200 && response.statusCode() < 300;
	}

	/**
	 * Simple JSON value extractor for specific keys Note: This is a basic
	 * implementation that works for our specific use case
	 */
	private static String extractValue(String jsonResponse, String key) {
		String searchKey = "\"" + key + "\":\"";
		int start = jsonResponse.indexOf(searchKey) + searchKey.length();
		if (start == -1 + searchKey.length()) {
			return null;
		}

		int end = jsonResponse.indexOf("\"", start);
		if (end == -1) {
			return null;
		}

		return jsonResponse.substring(start, end);
	}

	public static class UploadResponse {
		private final String url;
		private final String deleteHash;

		public UploadResponse(String url, String deleteHash) {
			this.url = url;
			this.deleteHash = deleteHash;
		}

		public String getUrl() {
			return url;
		}

		public String getDeleteHash() {
			return deleteHash;
		}
	}
}