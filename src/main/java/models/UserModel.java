package models;

import java.sql.SQLException;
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

    public static boolean updatePassword(int userId, String newPassword) {
        String hashedPassword = PasswordHasher.hashPassword(newPassword);
        String sql = """
                UPDATE users SET password = ?
                WHERE user_id = ?;
                """;

        return Database.update(sql, hashedPassword, userId);
    }

    private static PermissionModel defaultPermissions(String role) {
        switch (role) {
            case "Admin":
                return PermissionModel.create(true, true, true, true);
            case "Staff":
                return PermissionModel.create(false, true, true, false);
            case "Customer":
                return PermissionModel.create(false, true, false, false);
            default:
                return null;
        }
    }

    public static List<Map<String, Object>> getUserRoles(int userId) {
        String sql = """
                SELECT r.* FROM roles r
                JOIN user_roles_permissions urp ON r.role_id = urp.role_id
                WHERE urp.user_id = ?
                """;
        return Database.query(sql, userId);
    }

    public static Boolean updateUserRoles(int userId, List<Integer> selectedRoles) {
        for (Integer roleId : selectedRoles) {
            String sql = "INSERT IGNORE INTO user_roles_permissions (user_id, role_id, permission_id) VALUES (?, ?, ?)";
            int insertId = Database.insert(sql, userId, RoleModel.getById(roleId).getRoleId(),
                    defaultPermissions(RoleModel.getById(roleId).getRoleName()).getPermissionId());

            if (insertId == 0) {
                return false;
            }
        }
        return true;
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

    /**
     * Get profile information including contact and address details
     */
    public static Map<String, Object> getProfileById(int userId) {
        String sql = """
                SELECT
                    u.user_id, u.username, u.email,
                    p.first_name, p.last_name,
                    c.contact_value as phone,
                    a.address_line1, a.address_line2,
                    a.postal_code, a.city, a.country
                FROM users u
                LEFT JOIN profile p ON u.user_id = p.user_id
                LEFT JOIN contact c ON p.profile_id = c.profile_id
                    AND c.contact_type_id = (
                        SELECT content_type_id
                        FROM content_type
                        WHERE content_type_name = 'Phone'
                        LIMIT 1
                    )
                LEFT JOIN address a ON p.profile_id = a.profile_id
                    AND a.is_primary = true
                WHERE u.user_id = ?
                """;

        try {
            Map<String, Object> result = Database.queryOne(sql, userId);
            if (result == null) {
                result = new HashMap<>();
            }

            // Ensure all expected fields exist with default values if null
            String[] fields = {"username", "email", "first_name", "last_name", "phone",
                              "address_line1", "address_line2", "postal_code", "city", "country"};
            for (String field : fields) {
                if (!result.containsKey(field) || result.get(field) == null) {
                    result.put(field, "Not provided");
                }
            }

            return result;
        } catch (Exception e) {
            e.printStackTrace();
            return new HashMap<>();
        }
    }

    /**
     * Get profile ID by user ID
     */
    public static int getProfileId(int userId) {
        String sql = "SELECT profile_id FROM profile WHERE user_id = ?";
        try {
            Map<String, Object> result = Database.queryOne(sql, userId);
            return result != null ? ((Number) result.get("profile_id")).intValue() : -1;
        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    /**
     * Update profile information
     */
    public static boolean updateProfile(int userId, String firstName, String lastName,
            String phone, String address1, String address2, String postalCode,
            String city, String country) {

        try {
            int profileId = getProfileId(userId);
            if (profileId == -1) {
                // Profile doesn't exist, create it
                String createProfileSql = "INSERT INTO profile (user_id, first_name, last_name) VALUES (?, ?, ?)";
                profileId = Database.insert(createProfileSql, userId, firstName, lastName);
                if (profileId == -1)
                    return false;
            } else {
                // Update existing profile
                String updateProfileSql = "UPDATE profile SET first_name = ?, last_name = ? WHERE profile_id = ?";
                if (!Database.update(updateProfileSql, firstName, lastName, profileId)) {
                    return false;
                }
            }

            // Handle phone number
            String phoneCheckSql = """
                    SELECT c.contact_id
                    FROM contact c
                    JOIN content_type ct ON c.contact_type_id = ct.content_type_id
                    WHERE c.profile_id = ? AND ct.content_type_name = 'Phone'
                    """;
            Map<String, Object> phoneContact = Database.queryOne(phoneCheckSql, profileId);

            if (phoneContact != null) {
                if (phone == null) {
                    // Delete phone if new value is null
                    String deletePhoneSql = "DELETE FROM contact WHERE contact_id = ?";
                    Database.delete(deletePhoneSql, phoneContact.get("contact_id"));
                } else {
                    // Update existing phone
                    String updatePhoneSql = "UPDATE contact SET contact_value = ? WHERE contact_id = ?";
                    Database.update(updatePhoneSql, phone, phoneContact.get("contact_id"));
                }
            } else if (phone != null) {
                // Insert new phone only if value is not null
                String getPhoneTypeIdSql = "SELECT content_type_id FROM content_type WHERE content_type_name = 'Phone'";
                Map<String, Object> phoneType = Database.queryOne(getPhoneTypeIdSql);
                if (phoneType != null) {
                    String insertPhoneSql = """
                            INSERT INTO contact (profile_id, contact_type_id, contact_value, is_primary)
                            VALUES (?, ?, ?, true)
                            """;
                    Database.insert(insertPhoneSql, profileId, phoneType.get("content_type_id"), phone);
                }
            }

            // Handle address
            String addressCheckSql = "SELECT address_id FROM address WHERE profile_id = ? AND is_primary = true";
            Map<String, Object> existingAddress = Database.queryOne(addressCheckSql, profileId);

            if (existingAddress != null) {
                // Update existing address
                String updateAddressSql = """
                        UPDATE address SET
                            address_line1 = ?, address_line2 = ?,
                            postal_code = ?, city = ?, country = ?
                        WHERE address_id = ?
                        """;
                Database.update(updateAddressSql, address1, address2, postalCode, city, country,
                        existingAddress.get("address_id"));
            } else {
                // Insert new address
                String insertAddressSql = """
                        INSERT INTO address (
                            profile_id, address_line1, address_line2,
                            postal_code, city, country, is_primary
                        ) VALUES (?, ?, ?, ?, ?, ?, true)
                        """;
                Database.insert(insertAddressSql, profileId, address1, address2, postalCode, city, country);
            }

            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Delete profile and related information
     */
    public static boolean deleteProfile(int userId) {
        try {
            int profileId = getProfileId(userId);
            if (profileId == -1)
                return false;

            // Delete in reverse order of dependencies
            String[] deleteSqls = {
                    "DELETE FROM contact WHERE profile_id = ?",
                    "DELETE FROM address WHERE profile_id = ?",
                    "DELETE FROM profile WHERE profile_id = ?"
            };

            for (String sql : deleteSqls) {
                if (!Database.delete(sql, profileId)) {
                    return false;
                }
            }

            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    
    
    /**
     * Register a new user with complete profile
     * Returns null if registration fails
     */
    public static UserModel create(String username, String password, String email, 
                             String firstName, String lastName) {
	    try {
	        // Begin transaction
	        Database.beginTransaction();
	        
	        try {
	            // Check for duplicate username
	            String checkSql = "SELECT COUNT(*) as count FROM users WHERE username = ?";
	            Map<String, Object> checkResult = Database.queryOneInTransaction(checkSql, username);
	            if (checkResult != null && ((Number) checkResult.get("count")).intValue() > 0) {
	                throw new SQLException("Username already exists");
	            }
	
	            // Hash password
	            String hashedPassword = PasswordHasher.hashPassword(password);
	            
	            // Insert user
	            String insertSql = """
	                INSERT INTO users (username, password, email, status_id, created_at, updated_at)
	                VALUES (?, ?, ?, 1, NOW(), NOW())
	                """;
	            int userId = Database.insertInTransaction(insertSql, username, hashedPassword, email);
	            
	            if (userId <= 0) {
	                throw new SQLException("Failed to create user");
	            }
	            
	            // Assign customer role
	            String roleSql = "INSERT INTO user_roles_permissions (user_id, role_id) VALUES (?, 3)";
	            if (!Database.executeInTransaction(roleSql, userId)) {
	                throw new SQLException("Failed to assign role");
	            }
	            
	            // Create profile
	            String profileSql = """
	                INSERT INTO profile (user_id, first_name, last_name, created_at, updated_at)
	                VALUES (?, ?, ?, NOW(), NOW())
	                """;
	            if (!Database.executeInTransaction(profileSql, userId, firstName, lastName)) {
	                throw new SQLException("Failed to create profile");
	            }
	
	            // Get created user
	            String selectSql = "SELECT * FROM users WHERE user_id = ?";
	            Map<String, Object> result = Database.queryOneInTransaction(selectSql, userId);
	
	            if (result == null) {
	                throw new SQLException("Failed to retrieve created user");
	            }
	
	            // If everything succeeded, commit transaction
	            Database.commitTransaction();
	            return ResultMapper(result);
	        } catch (Exception e) {
	            Database.rollbackTransaction();
	            throw e;
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	        return null;
	    }
	}
}