package controllers;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.SessionModel;
import models.UserModel;

import java.io.IOException;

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
		// TODO Auto-generated method stub
		try {	
				HttpSession session = request.getSession();
				UserModel user = (UserModel) session.getAttribute("user");
				int userId = (int) session.getAttribute("userId");
				
				String serviceId = request.getParameter("serviceId");
				String plan = request.getParameter("plan");
				String frequency = request.getParameter("frequency");
				String date = request.getParameter("date");
				String time = request.getParameter("time");
				String property = request.getParameter("propertyType");
				String hours = request.getParameter("hours");
				
				System.out.println("userid" + userId);
				
//				// Get service details
//			    ServiceModel service = ServiceModel.getServiceById("");
//			    if (service == null) {
//			        response.sendRedirect("services.jsp");
//			        return;
//			    }
//			    
//			    // Calculate prices
//			    double basePrice = service.getRate() * hours;
//			    double additionalPrice = 0;  // Add any additional pricing logic here
//			    double totalPrice = basePrice + additionalPrice;
//			    
//			    // Create booking model
//			    BookingModel booking = new BookingModel();
//			    booking.setUserId(userId);
//			    booking.setServiceId(serviceId);
//			    booking.setBookingDate(bookingDate);
//			    booking.setBookingTime(bookingTime);
//			    booking.setFrequency(frequency);
//			    booking.setPropertyType(propertyType);
//			    booking.setHours(hours);
//			    booking.setBasePrice(basePrice);
//			    booking.setAdditionalPrice(additionalPrice);
//			    booking.setTotalPrice(totalPrice);
//			    
//			    // Add to cart
//			    if (booking.addToCart()) {
//			        response.sendRedirect("cart.jsp");
//			    } else {
//			        // 
//	//			request.setAttribute("error", "Invalid username or password");
//	//			request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
//			    } 
			}catch (Exception e) {
				// TODO: handle exception
				e.printStackTrace();
		}
			
	}

}
