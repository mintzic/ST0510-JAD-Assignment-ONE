package models;

import java.time.LocalDateTime;
import java.util.UUID;
import services.Database;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class SessionModel {
    private int sessionId;
    private int userId;
    private String sessionName;
    private int statusId;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public SessionModel() {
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

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public static SessionModel getByName(String sessionName) {
        Integer statusId = StatusModel.create("Active").getStatusId();
        String sql = "SELECT s.* FROM sessions s WHERE s.session_name = ? AND s.status_id = ?";
        Map<String, Object> result = Database.queryOne(sql, sessionName, statusId);

        return result != null ? ResultMapper(result) : null;
    }

    public static SessionModel create(int userId, int statusId) {
        String sessionName = UUID.randomUUID().toString();

        String insertSql = "INSERT INTO sessions (user_id, session_name, status_id) VALUES (?, ?, ?)";
        int sessionId = Database.insert(insertSql, userId, sessionName, statusId);

        if (sessionId <= 0) {
            return null;
        }

        String selectSql = "SELECT * FROM sessions WHERE session_id = ?";
        Map<String, Object> result = Database.queryOne(selectSql, sessionId);

        return result != null ? ResultMapper(result) : null;
    }

    public static boolean update(int sessionId, int statusId) {
        String sql = "UPDATE sessions SET status_id = ? WHERE session_id = ?";

        return Database.update(sql, statusId, sessionId);
    }

    public static boolean delete(int sessionId) {
        String sql = "DELETE FROM sessions WHERE session_id = ?";

        return Database.delete(sql, sessionId);
    }

    public static boolean validate(String sessionName) {
        if (sessionName == null) {
            return false;
        }
        Integer statusId = StatusModel.create("Active").getStatusId();
        String sql = "SELECT s.session_id FROM sessions s WHERE s.session_name = ? AND s.status_id = ?";
        Map<String, Object> result = Database.queryOne(sql, sessionName, statusId);

        return result != null;
    }

    public static boolean invalidate(int sessionId) {
        Integer statusId = StatusModel.create("Inactive").getStatusId();
        String sql = "UPDATE sessions SET status_id = ? WHERE session_id = ?";

        return Database.update(sql, statusId, sessionId);
    }

    public static boolean invalidate(String sessionName) {
        Integer statusId = StatusModel.create("Inactive").getStatusId();
        String sql = "UPDATE sessions SET status_id = ? WHERE session_name = ?";

        return Database.update(sql, statusId, sessionName);
    }

    public static int clearExpired() {
        int InactiveStatusId = StatusModel.create("Inactive").getStatusId();
        String sql = "DELETE FROM sessions WHERE status_id = ? AND created_at < NOW() - INTERVAL '24' HOUR";

        return Database.updateWithOutput(sql, InactiveStatusId);
    }

    public static List<Map<String, Object>> paginate(int currentPage, String searchTerm, int pageSize) {
        StringBuilder sqlBuilder = new StringBuilder();
        List<Object> params = new ArrayList<>();

        // Build base query
        sqlBuilder.append("SELECT s.*, u.username, u.email, st.status_name ")
                .append("FROM sessions s ")
                .append("JOIN users u ON s.user_id = u.user_id ")
                .append("JOIN status st ON s.status_id = st.status_id ")
                .append("WHERE (u.email LIKE ? OR u.username LIKE ?) ")
                .append("ORDER BY st.status_name ASC ")
                .append("LIMIT ? OFFSET ?");

        // Add parameters in order
        params.add("%" + searchTerm + "%");
        params.add("%" + searchTerm + "%");
        params.add(pageSize);
        params.add((currentPage - 1) * pageSize);

        return Database.query(sqlBuilder.toString(), params.toArray());
    }

    public static Map<String, Object> paginateCount(String searchTerm) {
        StringBuilder sqlBuilder = new StringBuilder();
        List<Object> params = new ArrayList<>();

        sqlBuilder.append("SELECT COUNT(*) as total FROM sessions s ")
                .append("JOIN users u ON s.user_id = u.user_id ")
                .append("WHERE (u.email LIKE ? OR u.username LIKE ?) ");

        params.add("%" + searchTerm + "%");
        params.add("%" + searchTerm + "%");

        Map<String, Object> result = Database.queryOne(sqlBuilder.toString(), params.toArray());
        return result;
    }

    public static Map<String, Object> stats(String statusName) {
        StringBuilder sqlBuilder = new StringBuilder();
        List<Object> params = new ArrayList<>();
        Integer statusId = StatusModel.create(statusName).getStatusId();

        sqlBuilder.append("SELECT COUNT(*) as total_sessions, ")
                .append("SUM(CASE WHEN status_id = ? THEN 1 ELSE 0 END) as active_sessions, ")
                .append("COUNT(DISTINCT user_id) as unique_users FROM sessions");

        params.add(statusId);

        Map<String, Object> result = Database.queryOne(sqlBuilder.toString(), params.toArray());
        return result;
    }

    private static SessionModel ResultMapper(Map<String, Object> result) {
        SessionModel session = new SessionModel();
        session.setSessionId((Integer) result.get("session_id"));
        session.setUserId((Integer) result.get("user_id"));
        session.setSessionName((String) result.get("session_name"));
        session.setStatusId((Integer) result.get("status_id"));
        session.setCreatedAt((LocalDateTime) result.get("created_at"));
        session.setUpdatedAt((LocalDateTime) result.get("updated_at"));
        return session;
    }
}