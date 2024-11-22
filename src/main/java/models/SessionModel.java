package models;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public class SessionModel extends DatabaseModel {
	private int sessionId;
	private int userId;
	private String sessionName;
	private int statusId;
	private Timestamp createdAt;
	private Timestamp updatedAt;
	private static StatusModel statusModel = new StatusModel();
	private static int activeStatusId = statusModel.getByName("active");

	// Additional fields for session listing
	private String username;
	private String email;
	private String statusName;

	private static final int RECORDS_PER_PAGE = 10;

	// Constructors
	public SessionModel() {
	}

	public SessionModel(int userId, String sessionName, String status) {
		this.userId = userId;
		this.sessionName = sessionName;
		this.statusId = activeStatusId;
	}

	// Existing getters and setters...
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

	// Additional getters and setters for session listing
	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getStatusName() {
		return statusName;
	}

	public void setStatusName(String statusName) {
		this.statusName = statusName;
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
		} catch (SQLException | ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean updateStatus(String newStatus) {
		try {
			int newStatusId = statusModel.getByName(newStatus);
			String sql = "UPDATE sessions SET status_id = ?, updated_at = NOW() WHERE session_id = ?";
			return executeUpdate(sql, newStatusId, sessionId);
		} catch (SQLException | ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public static Map<String, Object> getPaginatedSessions(int page, String searchTerm)
			throws SQLException, ClassNotFoundException {
		Map<String, Object> result = new HashMap<>();
		List<SessionModel> sessions = new ArrayList<>();

		int offset = (page - 1) * RECORDS_PER_PAGE;

		String sql = "SELECT s.*, u.username, u.email, st.name as status_name " + "FROM sessions s "
				+ "JOIN users u ON s.user_id = u.user_id " + "JOIN status st ON s.status_id = st.status_id "
				+ "WHERE u.email LIKE ? OR u.username LIKE ? " + "ORDER BY s.created_at DESC " + "LIMIT ? OFFSET ?";

		List<Map<String, Object>> rows = query(sql, "%" + searchTerm + "%", "%" + searchTerm + "%", RECORDS_PER_PAGE,
				offset);

		for (Map<String, Object> row : rows) {
			sessions.add(mapResultToSession(row));
		}

		String countSql = "SELECT COUNT(*) as total FROM sessions s " + "JOIN users u ON s.user_id = u.user_id "
				+ "WHERE u.email LIKE ? OR u.username LIKE ?";

		Map<String, Object> countResult = queryFirst(countSql, "%" + searchTerm + "%", "%" + searchTerm + "%");

		int totalRecords = ((Number) countResult.get("total")).intValue();
		int totalPages = (int) Math.ceil(totalRecords * 1.0 / RECORDS_PER_PAGE);

		result.put("sessions", sessions);
		result.put("totalRecords", totalRecords);
		result.put("totalPages", totalPages);
		result.put("currentPage", page);

		return result;
	}

	public static SessionModel getBySessionName(String sessionName) {
		try {
			String sql = "SELECT s.*, u.username, u.email, st.status_name " + "FROM sessions s "
					+ "JOIN users u ON s.user_id = u.user_id " + "JOIN status st ON s.status_id = st.status_id "
					+ "WHERE s.session_name = ?";

			Map<String, Object> result = queryFirst(sql, sessionName);

			if (result != null) {
				return mapResultToSession(result);
			}
		} catch (SQLException | ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public static SessionModel getActiveSessionByUserId(int userId) {
		try {
			String sql = "SELECT s.*, u.username, u.email, st.status_name " + "FROM sessions s "
					+ "JOIN users u ON s.user_id = u.user_id " + "JOIN status st ON s.status_id = st.status_id "
					+ "WHERE s.user_id = ? AND s.status_id = ? " + "ORDER BY s.created_at DESC LIMIT 1";

			Map<String, Object> result = queryFirst(sql, userId, activeStatusId);

			if (result != null) {
				return mapResultToSession(result);
			}
		} catch (SQLException | ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public boolean invalidateSession() {
		return updateStatus("inactive");
	}

	public boolean isActive() {
		try {
			// If we already have the status ID, check it directly
			if (this.statusId > 0) {
				return this.statusId == activeStatusId;
			}
			
			// Otherwise, query the database
			String sql = "SELECT status_id FROM sessions WHERE session_id = ?";
			Map<String, Object> result = queryFirst(sql, this.sessionId);
	
			if (result != null) {
				return ((Integer) result.get("status_id")) == activeStatusId;
			}
			return false;
		} catch (SQLException | ClassNotFoundException e) {
			e.printStackTrace();
			return false;
		}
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

		// Fix for LocalDateTime to Timestamp conversion
		Object createdAtObj = result.get("created_at");
		if (createdAtObj instanceof LocalDateTime) {
			session.setCreatedAt(Timestamp.valueOf((LocalDateTime) createdAtObj));
		} else if (createdAtObj instanceof Timestamp) {
			session.setCreatedAt((Timestamp) createdAtObj);
		}

		Object updatedAtObj = result.get("updated_at");
		if (updatedAtObj instanceof LocalDateTime) {
			session.setUpdatedAt(Timestamp.valueOf((LocalDateTime) updatedAtObj));
		} else if (updatedAtObj instanceof Timestamp) {
			session.setUpdatedAt((Timestamp) updatedAtObj);
		}

		// Additional fields for listing
		if (result.containsKey("username")) {
			session.setUsername((String) result.get("username"));
		}
		if (result.containsKey("email")) {
			session.setEmail((String) result.get("email"));
		}
		if (result.containsKey("status_name")) {
			session.setStatusName((String) result.get("status_name"));
		}

		return session;
	}

	public static boolean cleanupInactiveSessions(int olderThanHours) {
		try {
			// Update sessions that are older than specified hours to inactive
			String sql = "UPDATE sessions s "
					+ "SET s.status_id = (SELECT status_id FROM status WHERE status_name = 'inactive'), "
					+ "s.updated_at = NOW() " + "WHERE s.created_at < DATE_SUB(NOW(), INTERVAL ? HOUR) "
					+ "AND s.status_id = (SELECT status_id FROM status WHERE status_name = 'active')";

			return executeUpdate(sql, olderThanHours);
		} catch (SQLException | ClassNotFoundException e) {
			e.printStackTrace();
			return false;
		}
	}

	public static Map<String, Object> getSessionStats() throws SQLException, ClassNotFoundException {
		String sql = "SELECT " + "COUNT(*) as total_sessions, " + "(SELECT COUNT(*) FROM sessions s2 "
				+ "JOIN status st2 ON s2.status_id = st2.status_id "
				+ "WHERE st2.status_name = 'active') as active_sessions, " + "COUNT(DISTINCT user_id) as unique_users "
				+ "FROM sessions s";

		Map<String, Object> result = queryFirst(sql);
		if (result == null) {
			result = new HashMap<>();
			result.put("total_sessions", 0);
			result.put("active_sessions", 0);
			result.put("unique_users", 0);
		}
		return result;
	}
}