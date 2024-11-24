package servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import models.BookingModel;

import java.io.IOException;
import java.net.URLEncoder;

@WebServlet("/RemoveFromBooking")
public class RemoveFromBooking extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Check if user is logged in
        Integer userId = (Integer) request.getSession().getAttribute("userId");
        if (userId == null) {
            response.sendRedirect("${pageContext.request.contextPath}/public/login.jsp");
            return;
        }

        // Get the bookingId parameter
        String bookingIdParam = request.getParameter("bookingId");
        if (bookingIdParam == null || bookingIdParam.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing bookingId parameter");
            return;
        }

        int bookingId;
        try {
            bookingId = Integer.parseInt(bookingIdParam);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid bookingId parameter");
            return;
        }

        // Remove the item from the cart
        boolean success = BookingModel.removeFromCart(userId, bookingId);

        if (success) {
        	response.sendRedirect(request.getContextPath() + 
                    "/member/bookingHistory.jsp?success=" + URLEncoder.encode("Successfully deleted the booking", "UTF-8"));
            
        } else {
        	response.sendRedirect(request.getContextPath() + 
                    "/member/bookingHistory.jsp?error=" + URLEncoder.encode("Cancelling the booking failed", "UTF-8"));
        }
    }
}