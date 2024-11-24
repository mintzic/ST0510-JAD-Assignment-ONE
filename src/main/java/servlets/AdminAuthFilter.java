package servlets;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.SessionModel;
import models.UserModel;

/**
 * Servlet Filter implementation class AdminAuthFilter
 */
@WebFilter("/admin/*")
public class AdminAuthFilter extends HttpFilter implements Filter {
	private static final long serialVersionUID = 1L;
	private static final String[] PUBLIC_PATHS = { "/admin/login.jsp", "/admin/assets/", "/admin/images/",
			"/auth-admin" };

	@Override
	public void destroy() {

	}

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest req = (HttpServletRequest) request;
		HttpServletResponse res = (HttpServletResponse) response;
		String path = req.getRequestURI().substring(req.getContextPath().length());

		if (isPublicPath(path)) {
			chain.doFilter(request, response);
			return;
		}

		HttpSession session = req.getSession(false);
		if (isValidSession(session)) {
			chain.doFilter(request, response);
			return;
		}

		if (handleRememberMe(req, res)) {
			chain.doFilter(request, response);
			return;
		}

		res.sendRedirect(req.getContextPath() + "/admin/login.jsp");
	}

	@Override
	public void init(FilterConfig fConfig) throws ServletException {

	}

	/**
	 * Check if the path is public (no auth required)
	 */
	private boolean isPublicPath(String path) {
		for (String publicPath : PUBLIC_PATHS) {
			if (path.startsWith(publicPath)) {
				return true;
			}
		}
		return false;
	}

	/**
	 * Validate session and its attributes
	 */
	private boolean isValidSession(HttpSession session) {
		if (session != null && session.getAttribute("adminAuthenticated") != null
				&& (boolean) session.getAttribute("adminAuthenticated")) {

			String sessionName = (String) session.getAttribute("sessionName");
			if (SessionModel.validate(sessionName)) {
				return true;
			}
			SessionModel.invalidate(sessionName);
			session.invalidate();
		}
		return false;
	}

	/**
	 * Handle remember-me cookie authentication
	 */
	private boolean handleRememberMe(HttpServletRequest request, HttpServletResponse response) {
		Cookie[] cookies = request.getCookies();
		if (cookies != null) {
			for (Cookie cookie : cookies) {
				if ("adminRememberMe".equals(cookie.getName())) {
					String sessionName = cookie.getValue();
					UserModel user = UserModel.getUserBySessionName(sessionName);

					if (user != null) {
						// Create new session
						HttpSession session = request.getSession(true);
						session.setAttribute("adminUser", user.getUsername());
						session.setAttribute("adminAuthenticated", true);
						session.setAttribute("sessionName", sessionName);
						session.setMaxInactiveInterval(30 * 60); // 30 minutes
						return true;
					} else {
						// Invalid remember-me cookie, clear it
						cookie.setMaxAge(0);
						cookie.setPath("/");
						response.addCookie(cookie);
					}
				}
			}
		}
		return false;
	}
}
