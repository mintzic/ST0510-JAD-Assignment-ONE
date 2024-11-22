package servlets;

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
import services.Database;
import java.io.IOException;
import java.util.Map;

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
			if (sessionName != null) {
				try {
					// Verify session in database
					String sql = "SELECT s.session_id FROM sessions s "
							+ "WHERE s.session_name = ? AND s.status_id = 1";
					Map<String, Object> result = Database.queryOne(sql, sessionName);
					return result != null;
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
			// Invalid session, clear it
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
					try {
						String sql = "SELECT s.*, u.username " + "FROM sessions s "
								+ "JOIN users u ON s.user_id = u.user_id "
								+ "WHERE s.session_name = ? AND s.status_id = 1";

						Map<String, Object> result = Database.queryOne(sql, sessionName);

						if (result != null) {
							// Create new session
							HttpSession session = request.getSession(true);
							session.setAttribute("adminUser", result.get("username"));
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
					} catch (Exception e) {
						e.printStackTrace();
					}
				}
			}
		}
		return false;
	}
}
