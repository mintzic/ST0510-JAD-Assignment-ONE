package servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.SessionModel;
import models.UserModel;
import services.Database;
import services.PasswordHasher;

import java.io.IOException;
import java.net.URLEncoder;
import java.util.Map;
import java.util.UUID;

/**
 * Servlet implementation class AuthUserLogin
 */
@WebServlet("/AuthUserLogin")
public class AuthUserLogin extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public AuthUserLogin() {
        super();
        // TODO Auto-generated constructor stub
    }

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// TODO Auto-generated method stub
		response.getWriter().append("Served at: ").append(request.getContextPath());
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response) 
			throws ServletException, IOException {
			    try {
			        String username = request.getParameter("username");
			        String password = request.getParameter("password");
			        
			        // Validate input
			        if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
			            sendError(request, response, "Please enter both username and password");
			            return;
			        }

			        // Authenticate user through UserModel
			        String sql = "SELECT * FROM users WHERE username = ?";
					Map<String, Object> user = Database.queryOne(sql, username);
			        
			        if (user != null && PasswordHasher.verifyPassword(password, (String) user.get("password"))) {
			            // Create database session
			            String sessionName = UUID.randomUUID().toString();
			            sql = "INSERT INTO sessions (user_id, session_name, status_id, created_at) "
			                      + "VALUES (?, ?, 1, NOW())";

			            int sessionId = Database.insert(sql, user.get("user_id"), sessionName);

			            if (sessionId > 0) {
			                // Create HTTP session
			                HttpSession session = request.getSession(true);
			                session.setAttribute("user", user);
			                session.setAttribute("userId", user.get("user_id"));
			                session.setAttribute("authenticated", true);
			                session.setAttribute("sessionName", sessionName);
			                session.setMaxInactiveInterval(30 * 60); // 30 minutes
			                response.sendRedirect(request.getContextPath() + "/public/index.jsp");
			                System.out.println("WE ARE " +(int) session.getAttribute("userId"));
			                return;
			            }
			        }
			        sendError(request, response, "Invalid username or password");

			    } catch (Exception e) {
			        e.printStackTrace();
			        sendError(request, response, "An error occurred during login");
			    }
			}
	
	private void sendError(HttpServletRequest request, HttpServletResponse response, String message) 
		    throws ServletException, IOException {
		    response.sendRedirect(request.getContextPath() + "/public/login.jsp?error=" + URLEncoder.encode(message, "UTF-8"));
	}

}
