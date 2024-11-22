package models;

import java.sql.*;
import java.util.*;
import services.PasswordHasher;

public class UserModel extends DatabaseModel {
	private int userId;
	private String username;
	private String email;
	private String password;
	private int statusId;
	private Timestamp createdAt;
	private Timestamp updatedAt;

	private List<RoleModel> roles;
	private StatusModel statusModel;
	private PasswordHasher passwdHash;

	private static final String SECRET_KEY = "your-secret-key";

//	Constructors
	public UserModel() {
	}

	public UserModel(int userId, String username, String email, String password, String status) {
		this.userId = userId;
		this.username = username;
		this.email = email;
		this.statusModel = new StatusModel();
		this.statusId = statusModel.getByName(status);
		this.passwdHash = new PasswordHasher(SECRET_KEY);
	}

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

	public void setStatusId(int status_id) {
		this.statusId = status_id;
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

	public List<RoleModel> getRoles() {
		return roles;
	}

	public void setRoles(List<RoleModel> roles) {
		this.roles = roles;
	}

//	Database Operations
	public boolean create() {
		try {
			if (passwdHash == null) {
				passwdHash = new PasswordHasher(SECRET_KEY);
			}

			String passwordHash = passwdHash.hashPassword(password);
			if (passwordHash == null) {
				return false;
			}

			String storedProceName = "create_user";
			executeStoredProcedure(storedProceName, username, email, passwordHash, statusId, roles);
			return true;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean update() {
		try {
			String sql = "UPDATE users SET username=?, email=?, status_id=?, updated_at=NOW() " + "WHERE user_id=?";

			return executeUpdate(sql, username, email, statusId, userId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean updatePassword(String currentPassword, String newPassword) {
		try {
			// Verify current password first
			if (!verifyPassword(currentPassword)) {
				return false;
			}

			// Create new PasswordHasher for the new password
			PasswordHasher hasher = new PasswordHasher(SECRET_KEY);
			String hashedPassword = hasher.hashPassword(password);

			if (hashedPassword == null) {
				return false;
			}

			String sql = "UPDATE users SET password = ?, updated_at = NOW() WHERE user_id = ?";
			return executeUpdate(sql, hashedPassword, userId);

		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	private boolean verifyPassword(String inputPassword) {
		try {
			String sql = "SELECT password FROM users WHERE user_id = ?";
			Map<String, Object> result = queryFirst(sql, userId);

			if (result == null || !result.containsKey("password")) {
				return false;
			}

			String storedHash = (String) result.get("password");
			System.out.println("StoredHash: " + storedHash);

			// Create new PasswordHasher for verification
			PasswordHasher hasher = new PasswordHasher(SECRET_KEY);
			return hasher.comparePassword(inputPassword, storedHash);

		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	// Authentication
	public static UserModel authenticateAdmin(String username, String password) {
		try {
			System.out.println("Authenticating user: " + username);

			StatusModel statusModel = new StatusModel();
			Integer activeStatusId = statusModel.getByName("active");

			if (activeStatusId == null) {
				System.err.println("Could not get active status ID");
				return null;
			}

			System.out.println("Active status ID: " + activeStatusId);

			String sql = "SELECT * FROM users WHERE username = ? AND status_id = ?";
			Map<String, Object> result = queryFirst(sql, username, activeStatusId);

			if (result != null) {
				System.out.println("Found user: " + result.get("username"));

				UserModel user = new UserModel();
				user.setUserId((Integer) result.get("user_id"));
				user.setUsername((String) result.get("username"));
				user.setPassword((String) result.get("password")); // This should be the hashed password
				user.setEmail((String) result.get("email"));
				user.setStatusId((Integer) result.get("status_id"));

				PasswordHasher hasher = new PasswordHasher(SECRET_KEY);
				if (hasher.comparePassword(password, user.getPassword())) {
					System.out.println("Password verified");
					user.loadRoles();

					if (user.hasRole("Admin")) {
						System.out.println("User has admin role");
						return user;
					} else {
						System.out.println("User does not have admin role");
					}
				} else {
					System.out.println("Password verification failed");
				}
			} else {
				System.out.println("No user found with username: " + username);
			}
		} catch (SQLException e) {
			System.err.println("SQL Error in authenticateAdmin: " + e.getMessage());
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			System.err.println("Class Error in authenticateAdmin: " + e.getMessage());
			e.printStackTrace();
		}
		return null;
	}

	public void loadRoles() throws SQLException, ClassNotFoundException {
		String sql = "SELECT r.* FROM roles r " + "JOIN user_roles_permissions urp ON r.role_id = urp.role_id "
				+ "WHERE urp.user_id = ?";

		List<Map<String, Object>> results = query(sql, userId);
		roles = new ArrayList<>();

		for (Map<String, Object> row : results) {
			RoleModel role = new RoleModel();
			role.setRoleId((Integer) row.get("role_id"));
			role.setRoleName((String) row.get("role_name"));
			role.setDescription((String) row.get("description"));

			roles.add(role);
		}
	}

	public boolean hasRole(String roleName) {
		System.out.println("Total Roles" + roles.size());
		if (roles == null) {
			try {
				loadRoles();
			} catch (SQLException e) {
				e.printStackTrace();
				return false;
			} catch (ClassNotFoundException e) {
				e.printStackTrace();
				return false;
			}
		}
		return roles.stream().anyMatch(role -> role.getRoleName().equals(roleName));
	}

	public boolean isValid() {
		return username != null && !username.trim().isEmpty() && email != null
				&& email.matches("^[A-Za-z0-9+_.-]+@(.+)$") && password != null && !password.trim().isEmpty();
	}
	
	// Public
	public static UserModel registerUser(String username, String password, String email, String firstName, String lastName) {
		try {
			boolean emailExists = checkEmailExists(email);
			if(emailExists) {
				System.out.println("email is alr there");
				return null;
			}
			
			// Hash the password
	        PasswordHasher hasher = new PasswordHasher(SECRET_KEY);
	        String hashedPassword = hasher.hashPassword(password);

	        // Get the 'active' status ID
	        int activeStatusId = new StatusModel().getByName("active");

	        // Insert the user into the database
	        String sql = "INSERT INTO users (username, password, email, status_id) VALUES (?, ?, ?, ?)";
	        System.out.println("sql");
	        int userId = executeInsert(sql, username, hashedPassword, email, activeStatusId);
	        System.out.println("hello"+  userId);
	        String sqlProfileString = "INSERT INTO profile (user_id, first_name, last_name) VALUES (?, ?, ?)";
	        int profileId = executeInsert(sqlProfileString, userId, firstName, lastName );
	        System.out.println("hello profile"+  profileId);
	        
	        if (userId > 0 & profileId > 0) {
	            // Create and return the UserModel object
	            UserModel user = new UserModel();
	            user.setUserId(userId);
	            user.setUsername(username);
	            user.setPassword(hashedPassword);
	            user.setEmail(email);
	            user.setStatusId(activeStatusId);
	            return user;
	        }
	    } catch (SQLException e) {
	        e.printStackTrace();
	    } catch (ClassNotFoundException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
	    return null;
	}
	
	public static boolean checkEmailExists(String email) {
		try {
			System.out.println(email);
			String sql = "SELECT * FROM users WHERE email = ?";
			Map<String, Object> result = queryFirst(sql, email);

			if (result != null) {
				return true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return false;
	}
	
	public static UserModel loginUser(String username, String password) {
		try {
			System.out.println(username + " " + password);
			String sql = "SELECT * FROM users WHERE username = ? AND status_id = ?";
			int activeStatusId = new StatusModel().getByName("Active");
			Map<String, Object> result = queryFirst(sql, username, activeStatusId);
			System.out.println("map result" +  result);

			
			if (result != null) {
				System.out.println("result" + result);
				UserModel user = new UserModel();
				user.setUserId((Integer) result.get("user_id"));
				user.setUsername((String) result.get("username"));
				user.setPassword((String) result.get("password"));
				user.setEmail((String) result.get("email"));
				user.setStatusId((Integer) result.get("status_id"));

				PasswordHasher hasher = new PasswordHasher(SECRET_KEY);
				if (hasher.comparePassword(user.getPassword(), password)) {
					user.loadRoles();
					System.out.println("this is user" + user);
					return user;
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

}
