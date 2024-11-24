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

import java.io.IOException;

/**
 * Servlet implementation class AuthUser
 */
@WebServlet("/AuthUserRegister")
public class AuthUserRegister extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public AuthUserRegister() {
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
			        // Get form parameters
			        String username = request.getParameter("userName");
			        String password = request.getParameter("password");
			        String email = request.getParameter("email");
			        String firstName = request.getParameter("firstName");
			        String lastName = request.getParameter("lastName");

			        // Validate all required inputs
			        if (!validateRegistrationInput(username, password, email, firstName, lastName)) {
			            sendError(request, response, "Please fill in all required fields");
			            return;
			        }

			        // Additional validation for email format
			        if (!isValidEmail(email)) {
			            sendError(request, response, "Please enter a valid email address");
			            return;
			        }

			        // Register new user
			        UserModel user = UserModel.registerUser(username, password, email, firstName, lastName);
			        
			        if (user != null) {
			            // Create database session
			            SessionModel dbSession = new SessionModel(user.getUserId(), UUID.randomUUID().toString(), "active");
			            
			            if (dbSession.createSession()) {
			                // Create HTTP session
			                HttpSession session = request.getSession(true);
			                session.setAttribute("user", user);
			                session.setAttribute("userId", user.getUserId());
			                session.setAttribute("authenticated", true);
			                session.setAttribute("sessionName", dbSession.getSessionName());
			                session.setMaxInactiveInterval(30 * 60); // 30 minutes

			                // Add welcome cookie
			                Cookie welcomeCookie = new Cookie("newUser", "true");
			                welcomeCookie.setMaxAge(24 * 60 * 60); // 1 day
			                welcomeCookie.setPath("/");
			                welcomeCookie.setHttpOnly(true);
			                response.addCookie(welcomeCookie);

			                response.sendRedirect(request.getContextPath() + "/public/index.jsp");
			                return;
			            } else {
			                sendError(request, response, "Failed to create session");
			                return;
			            }
			        }

			        sendError(request, response, "Registration failed. Please try again.");

			    } catch (Exception e) {
			        e.printStackTrace();
			        sendError(request, response, "An error occurred during registration");
			    }
			}

			// Helper method for input validation
			private boolean validateRegistrationInput(String username, String password, String email, 
			                                        String firstName, String lastName) {
			    return username != null && !username.trim().isEmpty() &&
			           password != null && !password.trim().isEmpty() &&
			           email != null && !email.trim().isEmpty() &&
			           firstName != null && !firstName.trim().isEmpty() &&
			           lastName != null && !lastName.trim().isEmpty();
			}

			// Helper method for email validation
			private boolean isValidEmail(String email) {
			    String emailRegex = "^[A-Za-z0-9+_.-]+@(.+)$";
			    return email.matches(emailRegex);
			}

			// Helper method for consistent error handling
			private void sendError(HttpServletRequest request, HttpServletResponse response, String message) 
			throws ServletException, IOException {
			    request.setAttribute("error", message);
			    request.getRequestDispatcher("/public/register.jsp").forward(request, response);
			}
}