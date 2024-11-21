package models;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.UUID;
import java.util.Map;

public class SessionModel extends DatabaseModel {
	private int sessionId;
	private int userId;
	private String sessionName;
	private int statusId;
	private Timestamp createdAt;
	private Timestamp updatedAt;
	private StatusModel statusModel;

	// Constructors
	public SessionModel() {
		this.statusModel = new StatusModel();
	}

	public SessionModel(int userId, String sessionName, String status) {
		this.statusModel = new StatusModel();
		this.userId = userId;
		this.sessionName = sessionName;
		this.statusId = statusModel.getByName(status);
	}

	// Getters and Setters
	public int getSessionId() {
		return sessionId;
	}

	public void setSessionId(int sessionId) {
		this.sessionId = sessionId;
	}

	public int getUserId() {
		return userId;
	}

	public void setUserId(int userId) {
		this.userId = userId;
	}

	public String getSessionName() {
		return sessionName;
	}

	public void setSessionName(String sessionName) {
		this.sessionName = sessionName;
	}

	public int getStatusId() {
		return statusId;
	}

	public void setStatusId(int statusId) {
		this.statusId = statusId;
	}

	public Timestamp getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(Timestamp createdAt) {
		this.createdAt = createdAt;
	}

	public Timestamp getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(Timestamp updatedAt) {
		this.updatedAt = updatedAt;
	}

	// Database Operations
	public boolean createSession() {
		try {
			String sql = "INSERT INTO sessions (user_id, status_id, session_name, created_at) "
					+ "VALUES (?, ?, ?, NOW())";

			String sessionName = generateSessionId();
			int id = executeInsert(sql, userId, statusId, sessionName);

			if (id > 0) {
				this.sessionId = id;
				this.sessionName = sessionName;
				return true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean updateStatus(String newStatus) {
		try {
			int newStatusId = statusModel.getByName(newStatus);
			String sql = "UPDATE sessions SET status_id = ?, updated_at = NOW() WHERE session_id = ?";
			return executeUpdate(sql, newStatusId, sessionId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean invalidateSession() {
		return updateStatus("inactive");
	}

	public static SessionModel getBySessionName(String sessionName) {
		try {
			String sql = "SELECT * FROM sessions WHERE session_name = ? AND status_id = ?";
			int activeStatusId = new StatusModel().getByName("active");
			Map<String, Object> result = queryFirst(sql, sessionName, activeStatusId);

			if (result != null) {
				return mapResultToSession(result);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public static SessionModel getActiveSessionByUserId(int userId) {
		try {
			String sql = "SELECT * FROM sessions WHERE user_id = ? AND status_id = ? "
					+ "ORDER BY created_at DESC LIMIT 1";

			int activeStatusId = new StatusModel().getByName("active");
			Map<String, Object> result = queryFirst(sql, userId, activeStatusId);

			if (result != null) {
				return mapResultToSession(result);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public boolean isActive() {
		try {
			String sql = "SELECT status_id FROM sessions WHERE session_id = ?";
			Map<String, Object> result = queryFirst(sql, sessionId);

			if (result != null) {
				int activeStatusId = statusModel.getByName("active");
				return ((Integer) result.get("status_id")) == activeStatusId;
			}
			return false;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	private String generateSessionId() {
		return UUID.randomUUID().toString();
	}

	// Helper method to map database result to SessionModel
	private static SessionModel mapResultToSession(Map<String, Object> result) {
		SessionModel session = new SessionModel();
		session.setSessionId((Integer) result.get("session_id"));
		session.setUserId((Integer) result.get("user_id"));
		session.setSessionName((String) result.get("session_name"));
		session.setStatusId((Integer) result.get("status_id"));
		session.setCreatedAt((Timestamp) result.get("created_at"));
		session.setUpdatedAt((Timestamp) result.get("updated_at"));
		return session;
	}
}