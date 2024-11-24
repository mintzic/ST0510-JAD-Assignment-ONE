package models;

import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import services.Database;
import services.DynamicQueryBuilder;

public class AssetModel {
	private int assetId;
	private String assetUrl;
	private String deleteHash;
	private String altText;
	private LocalDateTime createdAt;

	public AssetModel() {
	};

	public int getAssetId() {
		return assetId;
	}

	public void setAssetId(int assetId) {
		this.assetId = assetId;
	}

	public String getAssetUrl() {
		return assetUrl;
	}

	public void setAssetUrl(String assetUrl) {
		this.assetUrl = assetUrl;
	}

	public String getDeleteHash() {
		return deleteHash;
	}

	public void setDeleteHash(String deleteHash) {
		this.deleteHash = deleteHash;
	}

	public String getAltText() {
		return altText;
	}

	public void setAltText(String altText) {
		this.altText = altText;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime createdAt) {
		this.createdAt = createdAt;
	}

	public static AssetModel getById(int assetId) {
		String selectSql = "SELECT * FROM asset WHERE asset_id = ?";
		Map<String, Object> result = Database.queryOne(selectSql, assetId);
		return result != null ? ResultMapper(result) : null;
	}

	public static List<Map<String, Object>> getServiceAssetsList(int serviceId) {
		String selectSql = "SELECT a.* FROM service_asset sa JOIN asset a ON sa.asset_id = a.asset_id WHERE sa.service_id = ?";
		return Database.query(selectSql, serviceId);
	}

	public static AssetModel create(String assetUrl, String deleteHash, String altText) {
		String insertSql = "INSERT INTO asset (asset_url, delete_hash, alt_text) VALUES (?, ?, ?)";
		int assetId = Database.insert(insertSql, assetUrl, deleteHash, altText);

		if (assetId == 0) {
			return null;
		}

		String selectSql = "SELECT * FROM asset WHERE asset_id = ?";
		Map<String, Object> result = Database.queryOne(selectSql, assetId);
		return result != null ? ResultMapper(result) : null;
	}

	public static AssetModel createInTransaction(String assetUrl, String deleteHash, String altText) {
		try {
			String insertSql = "INSERT INTO asset (asset_url, delete_hash, alt_text) VALUES (?, ?, ?)";
			int assetId = Database.insertInTransaction(insertSql, assetUrl, deleteHash, altText);

			if (assetId == 0) {
				return null;
			}

			String selectSql = "SELECT * FROM asset WHERE asset_id = ?";
			Map<String, Object> result = Database.queryOneInTransaction(selectSql, assetId);
			return result != null ? ResultMapper(result) : null;
		} catch (SQLException e) {
			e.printStackTrace();
			return null;
		}
	}

	public static boolean delete(int assetId) {
		Map<String, Object> conditions = new HashMap<>();
		conditions.put("asset_id", assetId);
		return DynamicQueryBuilder.deleteWithRelations("asset", conditions);
	}

	public static boolean deleteByServiceId(int serviceId) {
		Map<String, Object> conditions = new HashMap<>();
		conditions.put("service_id", serviceId);
		return DynamicQueryBuilder.deleteWithRelations("service_asset", conditions);
	}

	public static AssetModel createServiceAsset(int serviceId, int assetId) {
		String insertSql = "INSERT INTO service_asset (service_id, asset_id) VALUES (?, ?)";
		return Database.insert(insertSql, serviceId, assetId) > 0 ? getById(assetId) : null;
	}

	private static AssetModel ResultMapper(Map<String, Object> result) {
		AssetModel asset = new AssetModel();
		asset.setAssetId((int) result.get("asset_id"));
		asset.setAssetUrl((String) result.get("asset_url"));
		asset.setDeleteHash((String) result.get("delete_hash"));
		asset.setAltText((String) result.get("alt_text"));
		asset.setCreatedAt((LocalDateTime) result.get("created_at"));

		return asset;
	}
}
