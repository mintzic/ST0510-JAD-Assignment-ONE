package servlets;
import models.UserModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.HashMap;
import java.util.Map;

/**
 * Servlet implementation class Profile
 */
@WebServlet("/Profile")
public class Profile extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public Profile() {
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
	        Integer userId = (Integer) request.getSession().getAttribute("userId");
	        if (userId == null) {
	            response.sendRedirect(request.getContextPath() + "/public/login.jsp");
	            return;
	        }

	        // Get and process form parameters - convert empty strings to null
	        Map<String, String> params = new HashMap<>();
	        params.put("firstName", processParam(request.getParameter("firstName")));
	        params.put("lastName", processParam(request.getParameter("lastName")));
	        params.put("phone", processParam(request.getParameter("phone")));
	        params.put("address1", processParam(request.getParameter("address1")));
	        params.put("address2", processParam(request.getParameter("address2")));
	        params.put("postalCode", processParam(request.getParameter("postalCode")));
	        params.put("city", processParam(request.getParameter("city")));
	        params.put("country", processParam(request.getParameter("country")));

	        // Validate required fields
	        if (params.get("firstName") == null || params.get("lastName") == null) {
	            sendError(response, "First name and last name are required", request.getContextPath());
	            return;
	        }

	        // Update profile with possibly null values
	        boolean updated = UserModel.updateProfile(
	            userId,
	            params.get("firstName"),
	            params.get("lastName"),
	            params.get("phone"),
	            params.get("address1"),
	            params.get("address2"),
	            params.get("postalCode"),
	            params.get("city"),
	            params.get("country")
	        );

	        if (updated) {
	            sendSuccess(response, "Profile updated successfully!", request.getContextPath());
	        } else {
	            sendError(response, "Failed to update profile", request.getContextPath());
	        }
	    } catch (Exception e) {
	        System.out.println("Error in ProfileServlet doPost: " + e.getMessage());
	        e.printStackTrace();
	        sendError(response, "An error occurred while updating the profile", request.getContextPath());
	    }
	}

	private String processParam(String value) {
	    if (value == null || value.trim().isEmpty()) {
	        return null;
	    }
	    return value.trim();
	}

    private String getTrimmmedParam(HttpServletRequest request, String paramName) {
        String value = request.getParameter(paramName);
        return value != null ? value.trim() : "";
    }

    private void sendError(HttpServletResponse response, String message, String contextPath) 
            throws IOException {
        response.sendRedirect(contextPath + 
            "/member/profile.jsp?error=" + URLEncoder.encode(message, "UTF-8"));
    }

    private void sendSuccess(HttpServletResponse response, String message, String contextPath) 
            throws IOException {
        response.sendRedirect(contextPath + 
            "/member/profile.jsp?success=" + URLEncoder.encode(message, "UTF-8"));
    }
}