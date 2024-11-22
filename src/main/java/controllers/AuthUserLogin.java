package controllers;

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
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// TODO Auto-generated method stub
		try {
			String username = request.getParameter("username");
			String password = request.getParameter("password");

			// Validate input
			if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
				request.setAttribute("error", "Please enter both username and password");
				request.getRequestDispatcher("/public/login.jsp").forward(request, response);
				return;
			}

			// Authenticate user
			UserModel user = UserModel.loginUser(username, password);
			System.out.println("user" + user);
			System.out.println(user.getUsername() + " " + user.getPassword());

			if (user != null) {
				// Create database session
				SessionModel dbSession = new SessionModel(user.getUserId(), null, "active");
				if (dbSession.createSession()) {
					// Create HTTP session
					HttpSession session = request.getSession(true);
					session.setAttribute("user", user);
					session.setAttribute("userId", user.getUserId());
					session.setMaxInactiveInterval(30 * 60); // 30 minutes
					response.sendRedirect(request.getContextPath() + "/public/index.jsp");
					return;
				}
			}

//			request.setAttribute("error", "Invalid username or password");
//			request.getRequestDispatcher("/admin/login.jsp").forward(request, response);

		} catch (Exception e) {
			e.printStackTrace();
			request.setAttribute("error", "An error occurred during login");
//			request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
		}
	}

}
