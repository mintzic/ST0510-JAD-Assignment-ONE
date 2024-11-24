package servlets;
import models.UserModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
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
	            // Get userId (replace with session management later)
	            int userId = 1;
	            
	            // Get form parameters
	            String firstName = request.getParameter("firstName");
	            String lastName = request.getParameter("lastName");
	            String phone = request.getParameter("phone");
	            String address1 = request.getParameter("address1");
	            String address2 = request.getParameter("address2");
	            String postalCode = request.getParameter("postalCode");
	            String city = request.getParameter("city");
	            String country = request.getParameter("country");

	            // Validate required fields
	            if (firstName == null || lastName == null || firstName.trim().isEmpty() || lastName.trim().isEmpty()) {
	                request.setAttribute("error", "First name and last name are required");
	                request.getRequestDispatcher("/member/profile.jsp").forward(request, response);
	                return;
	            }

	            // Update profile
	            boolean updated = UserModel.updateProfile(
	                userId, firstName, lastName, phone,
	                address1, address2, postalCode, city, country
	            );

	            if (updated) {
	                response.sendRedirect(request.getContextPath() + 
	                    "/member/profile.jsp?success=" + URLEncoder.encode("Profile updated successfully!", "UTF-8"));
	            } else {
	                response.sendRedirect(request.getContextPath() + 
	                    "/member/profile.jsp?error=" + URLEncoder.encode("Failed to update profile", "UTF-8"));
	            }
	        } catch (Exception e) {
	            System.out.println("Error in ProfileServlet doPost: " + e.getMessage());
	            e.printStackTrace();
	            request.setAttribute("error", "An error occurred while updating the profile");
	            request.getRequestDispatcher("/member/profile.jsp").forward(request, response);
	        }
	    }

}
