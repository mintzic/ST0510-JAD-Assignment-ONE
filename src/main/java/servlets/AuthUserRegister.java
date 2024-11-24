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
            String confirmPassword = request.getParameter("confirmPassword");
            String email = request.getParameter("email");
            String firstName = request.getParameter("firstName");
            String lastName = request.getParameter("lastName");

            // Basic validation
            if (!validateRegistrationInput(username, password, confirmPassword, email, firstName, lastName)) {
                sendError(request, response, "Please fill in all required fields");
                return;
            }

            if (!password.equals(confirmPassword)) {
                sendError(request, response, "Passwords do not match");
                return;
            }

            // Attempt to create user
            UserModel user = UserModel.create(username, password, email, firstName, lastName);
            
            if (user != null) {
                // Create new session
                SessionModel session = SessionModel.create(user.getUserId(), 1); // 1 for Active status
                
                if (session != null) {
                    // Create HTTP session
                    HttpSession httpSession = request.getSession(true);
                    httpSession.setAttribute("userId", user.getUserId());
                    httpSession.setAttribute("username", user.getUsername());
                    httpSession.setAttribute("authenticated", true);
                    httpSession.setAttribute("sessionName", session.getSessionName());
                    httpSession.setMaxInactiveInterval(30 * 60); // 30 minutes

                    response.sendRedirect(request.getContextPath() + "/public/index.jsp");
                    return;
                } else {
                    sendError(request, response, "Failed to create session. Please try logging in.");
                    return;
                }
            }
            
            sendError(request, response, "Registration failed. The username might already be taken.");

        } catch (Exception e) {
            e.printStackTrace();
            String errorMessage = e.getMessage();
            if (errorMessage != null && errorMessage.contains("Username already exists")) {
                sendError(request, response, "Username is already taken. Please choose another one.");
            } else {
                sendError(request, response, "An error occurred during registration. Please try again later.");
            }
        }
    }

    private boolean validateRegistrationInput(String username, String password, 
            String confirmPassword, String email, String firstName, String lastName) {
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            confirmPassword == null || confirmPassword.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            firstName == null || firstName.trim().isEmpty() ||
            lastName == null || lastName.trim().isEmpty()) {
            return false;
        }

        // Username length check
        if (username.length() < 3) {
            return false;
        }

        // Password length check
        if (password.length() < 6) {
            return false;
        }

        // Basic email format check
        if (!email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            return false;
        }

        return true;
    }

    private void sendError(HttpServletRequest request, HttpServletResponse response, String message) 
            throws ServletException, IOException {
        request.setAttribute("error", message);
        request.getRequestDispatcher("/public/register.jsp").forward(request, response);
    }
}