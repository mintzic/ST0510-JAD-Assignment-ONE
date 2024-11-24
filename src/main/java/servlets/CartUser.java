package servlets;
import models.BookingModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import services.Database;

import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.sql.Types;
import java.util.HashMap;
import java.util.Map;

import org.apache.naming.java.javaURLContextFactory;

/**
 * Servlet implementation class CartUser
 */
@WebServlet("/CartUser")
public class CartUser extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public CartUser() {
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
	    try {
	        // Get userId from session
	        HttpSession session = request.getSession();
	        Integer userId = (Integer) session.getAttribute("userId");
	        int serviceId = Integer.parseInt(request.getParameter("serviceId"));
	        String plan = request.getParameter("service_type");
	        Date date = java.sql.Date.valueOf(request.getParameter("date"));
	        Time time = java.sql.Time.valueOf(request.getParameter("time")+ ":00");
	        int hours = Integer.parseInt(request.getParameter("hours"));
	        int categoryId = Integer.parseInt(request.getParameter("categoryId"));

	        // Validate input
	        if (plan == null || date == null || time == null || 
	            hours == 0 || serviceId == 0 || categoryId == 0) {
	            System.out.println("Validation failed!");
	            request.setAttribute("error", "Please fill in all required fields");
	            request.getRequestDispatcher("/member/booking.jsp").forward(request, response);
	            return;
	        }
	        
            Boolean addedToCart = BookingModel.addToCart(userId, serviceId, plan, date, time, hours, categoryId);
            System.out.println("Add to cart result: " + addedToCart);
            
            if(addedToCart != null && addedToCart) {
                response.sendRedirect(request.getContextPath() + "/member/shoppingCart.jsp");
                return;
            } else {
                request.setAttribute("error", "Failed to add to cart");
                request.getRequestDispatcher("/member/booking.jsp").forward(request, response);
            }
	    } catch (Exception e) {
	        System.out.println("Error in doPost: " + e.getMessage());
	        e.printStackTrace();
	    }
	}

}
