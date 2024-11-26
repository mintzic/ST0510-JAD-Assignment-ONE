package servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.BookingModel;
import models.SessionModel;

import java.io.IOException;
import java.sql.Date;
import java.sql.Time;

/**
 * Servlet implementation class BookingUser
 */
@WebServlet("/BookingUser")
public class BookingUser extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public BookingUser() {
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
	        
            Boolean serviceBooked = BookingModel.bookService(userId, serviceId, plan, date, time, hours, categoryId);
            System.out.println("Booking result: " + serviceBooked);
            
            if(serviceBooked != null && serviceBooked) {
                response.sendRedirect(request.getContextPath() + "/member/bookingSuccess.jsp");
                return;
            } else {
                request.setAttribute("error", "Failed to book service");
                request.getRequestDispatcher("/member/booking.jsp").forward(request, response);
            }
	    } catch (Exception e) {
	        System.out.println("Error in doPost: " + e.getMessage());
	        e.printStackTrace();
	    }
	}

}
