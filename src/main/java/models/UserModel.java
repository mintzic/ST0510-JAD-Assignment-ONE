package models;

import java.time.LocalDateTime;
import java.util.*;
import services.Database;
import services.DynamicQueryBuilder;
import services.PasswordHasher;

public class UserModel {
    private int userId;
    private String username;
    private String password;
    private String email;
    private int statusId;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public UserModel() {
    }

    // Getter and setters
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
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

    public static UserModel consoleLogin(String username, String password) {
        try {
            String[] roles = { "Admin", "Staff" };

            String sql = """
                    SELECT r.*, u.* FROM roles r
                    JOIN user_roles_permissions urp ON r.role_id = urp.role_id
                    JOIN users u ON urp.user_id = u.user_id
                    WHERE u.username = ? AND role_name IN (?, ?);
                    """;

            Map<String, Object> user = Database.queryOne(sql, username, roles[0], roles[1]);

            if (user != null && PasswordHasher.verifyPassword(password, (String) user.get("password"))) {
                return ResultMapper(user);
            }

            return null;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static UserModel getUserBySessionName(String sessionName) {
        Integer statusId = StatusModel.create("Active").getStatusId();
        String sql = """
                SELECT u.* FROM sessions s
                JOIN users u ON s.user_id = u.user_id
                WHERE s.session_name = ? AND s.status_id = ?;
                """;

        Map<String, Object> result = Database.queryOne(sql, sessionName, statusId);

        return result != null ? ResultMapper(result) : null;
    }

    public static List<Map<String, Object>> getAll(int userId) {
        Map<String, Object> conditions = new HashMap<>();
        conditions.put("user_id", userId);
        List<Map<String, Object>> result = DynamicQueryBuilder.queryWithRelations("users", conditions);

        return result;
    }

    public static UserModel get(int userId) {
        String sql = """
                SELECT * FROM users
                WHERE user_id = ?;
                """;

        Map<String, Object> result = Database.queryOne(sql, userId);

        return result != null ? ResultMapper(result) : null;
    }

    /**
     * Update user information in the database based on the given parameters. If a
     * parameter is null, the original value will be used. If all parameters are
     * null,
     * the method will return false.
     * 
     * @param userId
     * @param username
     * @param email
     * @param statusId
     * @return boolean
     */
    public static boolean update(int userId, String username, String email, Integer statusId) {
        UserModel user;
        if (username == null && email == null && statusId == null) {
            return false;
        } else {
            user = get(userId);
        }

        String fUsername = (username != null) ? username : user.getUsername();
        String fEmail = (email != null) ? email : user.getEmail();
        Integer fStatusId = (statusId != null) ? statusId : user.getStatusId();

        String sql = """
                UPDATE users SET username = ?, email = ?, status_id = ?
                WHERE user_id = ?;
                """;

        return Database.update(sql, fUsername, fEmail, fStatusId, userId);
    }

    public static boolean delete(int userId) {
        Map<String, Object> conditions = new HashMap<>();
        conditions.put("user_id", userId);
        boolean success = DynamicQueryBuilder.deleteWithRelations("users", conditions);

        return success;
    }

    public static List<Map<String, Object>> paginate(int currentPage, String searchTerm, String statusFilter,
            String sortBy, String sortOrder, int pageSize) {
        StringBuilder sqlBuilder = new StringBuilder();

        sqlBuilder.append("SELECT u.*, s.status_name FROM users u ")
                .append("JOIN status s ON u.status_id = s.status_id ")
                .append("WHERE (u.email LIKE ? OR u.username LIKE ?) ");

        if (!statusFilter.isEmpty()) {
            sqlBuilder.append("AND s.status_name = ? ");
        }

        sqlBuilder.append("ORDER BY u.").append(sortBy).append(" ").append(sortOrder).append(" LIMIT ? OFFSET ?");

        List<Object> params = new ArrayList<>();
        params.add("%" + searchTerm + "%");
        params.add("%" + searchTerm + "%");
        if (!statusFilter.isEmpty()) {
            params.add(statusFilter);
        }
        params.add(pageSize);
        params.add((currentPage - 1) * pageSize);

        return Database.query(sqlBuilder.toString(), params.toArray());
    }

    public static Map<String, Object> paginateCount(String searchTerm, String statusFilter) {
        StringBuilder countSql = new StringBuilder();
        countSql.append("SELECT COUNT(*) as total FROM users u ").append("JOIN status s ON u.status_id = s.status_id ")
                .append("WHERE (u.email LIKE ? OR u.username LIKE ?) ");

        if (!statusFilter.isEmpty()) {
            countSql.append("AND s.status_name = ?");
        }

        List<Object> params = new ArrayList<>();
        params.add("%" + searchTerm + "%");
        params.add("%" + searchTerm + "%");
        if (!statusFilter.isEmpty()) {
            params.add(statusFilter);
        }

        return Database.queryOne(countSql.toString(), params.toArray());
    }

    private static UserModel ResultMapper(Map<String, Object> result) {
        UserModel user = new UserModel();
        user.setUserId((Integer) result.get("user_id"));
        user.setUsername((String) result.get("username"));
        user.setPassword((String) result.get("password"));
        user.setEmail((String) result.get("email"));
        user.setStatusId((Integer) result.get("status_id"));
        user.setCreatedAt((LocalDateTime) result.get("created_at"));
        user.setUpdatedAt((LocalDateTime) result.get("updated_at"));
        return user;
    }
}
