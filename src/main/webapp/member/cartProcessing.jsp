<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.BookingModel"%>
<%@ page import="models.ServiceModel"%>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Get form parameters
    int userId = (int) session.getAttribute("userId");
    int serviceId = Integer.parseInt(request.getParameter("serviceId"));
    String plan = request.getParameter("plan");
    String frequency = request.getParameter("frequency");
    String bookingDate = request.getParameter("date");
    String bookingTime = request.getParameter("time");
    String propertyType = request.getParameter("propertyType");
    int hours = Integer.parseInt(request.getParameter("hours"));
    
    // Get service details
    ServiceModel service = ServiceModel.getServiceById(serviceId);
    if (service == null) {
        response.sendRedirect("services.jsp");
        return;
    }
    
    // Calculate prices
    double basePrice = service.getRate() * hours;
    double additionalPrice = 0;  // Add any additional pricing logic here
    double totalPrice = basePrice + additionalPrice;
    
    // Create booking model
    BookingModel booking = new BookingModel();
    booking.setUserId(userId);
    booking.setServiceId(serviceId);
    booking.setBookingDate(bookingDate);
    booking.setBookingTime(bookingTime);
    booking.setFrequency(frequency);
    booking.setPropertyType(propertyType);
    booking.setHours(hours);
    booking.setBasePrice(basePrice);
    booking.setAdditionalPrice(additionalPrice);
    booking.setTotalPrice(totalPrice);
    
    // Add to cart
    if (booking.addToCart()) {
        response.sendRedirect("cart.jsp");
    } else {
        // Handle error - redirect back to booking page with error message
        response.sendRedirect("booking.jsp?serviceId=" + serviceId + "&error=true");
    }
%>